import sqlite3, sys
from pathlib import Path

def merge_databases(local_db_path, incoming_db_path):
    local_p = Path(local_db_path)
    incoming_p = Path(incoming_db_path)
    
    if not incoming_p.exists() or incoming_p.stat().st_size < 1024:
        return 0, 0
    if not local_p.exists():
        import shutil
        shutil.copy2(incoming_p, local_p)
        return -1, -1

    conn = sqlite3.connect(local_p, timeout=30)
    cur = conn.cursor()
    incoming_posix = incoming_p.resolve().as_posix()
    try:
        cur.execute(f"ATTACH DATABASE '{incoming_posix}' AS incoming")
    except sqlite3.DatabaseError as e:
        print(f" [Yorky Sync] Warning: incoming database cannot be opened ({e}), skipping merge.")
        conn.close()
        return 0, 0
    
    # Get column names for messages (excluding auto-increment primary key 'id')
    cur.execute("PRAGMA incoming.table_info(messages)")
    msg_cols = [c[1] for c in cur.fetchall() if c[1] != 'id']
    msg_cols_str = ", ".join(msg_cols)

    # 1. Brand New Sessions to merge
    cur.execute("SELECT id FROM incoming.sessions WHERE id NOT IN (SELECT id FROM sessions)")
    new_sessions = [r[0] for r in cur.fetchall()]
    
    msg_count = 0
    if new_sessions:
        cur.execute("PRAGMA incoming.table_info(sessions)")
        sess_cols = [c[1] for c in cur.fetchall()]
        cols_str = ", ".join(sess_cols)
        
        cur.execute(f"INSERT OR IGNORE INTO sessions ({cols_str}) SELECT {cols_str} FROM incoming.sessions WHERE id NOT IN (SELECT id FROM sessions)")
        
        for sid in new_sessions:
            cur.execute(f"""
                INSERT INTO messages ({msg_cols_str})
                SELECT {msg_cols_str} FROM incoming.messages
                WHERE session_id = ?
                ORDER BY id ASC
            """, (sid,))
            msg_count += cur.rowcount

    # 1b. Intra-session merge for existing sessions continued on another device
    # Fast filter: only examine sessions whose message counts or activity timestamps indicate potential updates
    cur.execute("""
        SELECT inc.id 
        FROM incoming.sessions inc
        JOIN sessions loc ON inc.id = loc.id
        WHERE inc.message_count != loc.message_count 
           OR coalesce(inc.last_activity_at, inc.ended_at, 0) > coalesce(loc.last_activity_at, loc.ended_at, 0)
           OR loc.last_activity_at IS NULL
           OR loc.message_count IS NULL
    """)
    candidate_sessions = [r[0] for r in cur.fetchall()]
    for sid in candidate_sessions:
        cur.execute(f"""
            INSERT INTO messages ({msg_cols_str})
            SELECT {msg_cols_str} FROM incoming.messages im
            WHERE im.session_id = ?
              AND NOT EXISTS (
                  SELECT 1 FROM messages m
                  WHERE m.session_id = im.session_id
                    AND m.timestamp = im.timestamp
                    AND m.role = im.role
              )
            ORDER BY im.id ASC
        """, (sid,))
        if cur.rowcount > 0:
            msg_count += cur.rowcount
            
        cur.execute("""
            UPDATE sessions
            SET last_activity_at = COALESCE(
                    (SELECT max(timestamp) FROM messages WHERE session_id = sessions.id),
                    (SELECT last_activity_at FROM incoming.sessions WHERE id = sessions.id),
                    sessions.last_activity_at,
                    sessions.ended_at,
                    sessions.started_at
                ),
                message_count = (SELECT count(*) FROM messages WHERE session_id = sessions.id)
            WHERE id = ?
        """, (sid,))

    # Backfill any remaining sessions with NULL last_activity_at
    cur.execute("""
        UPDATE sessions
        SET last_activity_at = COALESCE(
            last_activity_at,
            (SELECT max(timestamp) FROM messages WHERE session_id = sessions.id),
            ended_at,
            started_at
        )
        WHERE last_activity_at IS NULL
    """)

    # 2. Also merge system_prompts if present
    try:
        cur.execute("INSERT OR IGNORE INTO system_prompts SELECT * FROM incoming.system_prompts")
    except Exception:
        pass

    # 3. Merge session_model_usage to preserve token/cost analytics
    try:
        cur.execute("PRAGMA incoming.table_info(session_model_usage)")
        usage_cols = [c[1] for c in cur.fetchall()]
        if usage_cols:
            u_cols_str = ", ".join(usage_cols)
            cur.execute(f"""
                INSERT OR IGNORE INTO session_model_usage ({u_cols_str})
                SELECT {u_cols_str} FROM incoming.session_model_usage
                WHERE session_id NOT IN (SELECT session_id FROM session_model_usage)
            """)
    except Exception:
        pass

    # 4. Merge state_meta to preserve session policy receipts (prevents storage_unavailable on resume)
    try:
        cur.execute("INSERT OR REPLACE INTO state_meta SELECT * FROM incoming.state_meta")

        # Cross-platform normalization for local policies in state_meta:
        # Ensures profile_id, cwd, and valid policy keys conform to current host authority
        import json
        valid_policy_fields = {
            'source', 'platform', 'cwd', 'model', 'toolsets',
            'config_json', 'request_json', 'terminal_json',
            'credential_ref', 'config_secret_ref', 'editor_mcp_json', 'kanban_json',
            'safe_mode', 'ignore_user_config', 'skills_prompt', 'coding_posture',
            'client_env_json', 'client_env_remote', 'client_env_rules_json',
            'edit_approval_policy'
        }
        local_profile_id = str(local_p.parent)
        workspace_cwd = str(Path.cwd().resolve())

        cur.execute("SELECT key, value FROM state_meta WHERE key LIKE 'gateway.local_policy.v1:%'")
        for key, val_str in cur.fetchall():
            sid = key.split(':', 1)[1]
            try:
                receipt = json.loads(val_str)
            except Exception:
                continue
            changed = False
            if receipt.get('profile_id') != local_profile_id:
                receipt['profile_id'] = local_profile_id
                changed = True
            if 'legacy_session_id' not in receipt:
                receipt['legacy_session_id'] = sid
                changed = True

            # Normalize route and session_key to match current profile namespace (always agent:main:local:dm:...)
            expected_route = f"agent:main:local:dm:{sid}"
            if receipt.get('route') != expected_route:
                receipt['route'] = expected_route
                changed = True

            entry = receipt.get('entry')
            if isinstance(entry, dict):
                if entry.get('session_key') != expected_route:
                    entry['session_key'] = expected_route
                    changed = True
                if 'origin' in entry and isinstance(entry['origin'], dict):
                    if entry['origin'].get('profile') is not None:
                        entry['origin']['profile'] = None
                        changed = True

            cur.execute("UPDATE sessions SET session_key = ? WHERE id = ? AND (session_key != ? OR session_key IS NULL)", (expected_route, sid, expected_route))
            pol = receipt.get('policy')
            if isinstance(pol, dict):
                for k in list(pol.keys()):
                    if k not in valid_policy_fields:
                        del pol[k]
                        changed = True
                cwd = pol.get('cwd', '')
                if not Path(cwd).is_absolute():
                    pol['cwd'] = workspace_cwd
                    changed = True
                # Normalize config_secret_ref home/profile paths
                sec_ref = pol.get('config_secret_ref')
                prefix = 'profile-config-v1:'
                if isinstance(sec_ref, str) and sec_ref.startswith(prefix):
                    try:
                        sec_source = json.loads(sec_ref[len(prefix):])
                        if sec_source.get('home') != local_profile_id or sec_source.get('profile') != local_profile_id:
                            sec_source['home'] = local_profile_id
                            sec_source['profile'] = local_profile_id
                            pol['config_secret_ref'] = prefix + json.dumps(sec_source, sort_keys=True)
                            changed = True
                    except Exception:
                        pass
                term_str = pol.get('terminal_json')
                if term_str:
                    try:
                        term = json.loads(term_str)
                        if term.get('TERMINAL_CWD') != pol['cwd']:
                            term['TERMINAL_CWD'] = pol['cwd']
                            pol['terminal_json'] = json.dumps(term)
                            changed = True
                    except Exception:
                        pass
            if changed:
                cur.execute("UPDATE state_meta SET value = ? WHERE key = ?", (json.dumps(receipt), key))

            # Ensure matching legacy lineage record exists to satisfy legacy_lineage_root
            legacy_expected = {k: receipt[k] for k in ('session_id', 'profile_id', 'principal_id', 'legacy_session_id') if k in receipt}
            if len(legacy_expected) == 4:
                cur.execute("INSERT OR REPLACE INTO state_meta (key, value) VALUES (?, ?)", ('gateway.local_legacy.v1:' + sid, json.dumps(legacy_expected)))
    except Exception:
        pass

    conn.commit()

    # 4. Checkpoint WAL so changes flush completely to state.db before packaging
    try:
        cur.execute("PRAGMA wal_checkpoint(PASSIVE)")
    except Exception:
        pass

    cur.execute("DETACH DATABASE incoming")
    conn.close()
    return len(new_sessions), msg_count

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: merge_sessions.py <local_db> <incoming_db>")
        sys.exit(1)
    sess_c, msg_c = merge_databases(sys.argv[1], sys.argv[2])
    print(f"Merged {sess_c} new sessions and {msg_c} messages successfully.")
