import sqlite3, sys
from pathlib import Path

def merge_databases(local_db_path, incoming_db_path):
    local_p = Path(local_db_path)
    incoming_p = Path(incoming_db_path)
    
    if not incoming_p.exists():
        return 0, 0
    if not local_p.exists():
        import shutil
        shutil.copy2(incoming_p, local_p)
        return -1, -1

    conn = sqlite3.connect(local_p, timeout=30)
    cur = conn.cursor()
    cur.execute(f"ATTACH DATABASE '{incoming_p}' AS incoming")
    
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
