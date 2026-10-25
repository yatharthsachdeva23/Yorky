import sqlite3, sys
from pathlib import Path

def merge_databases(local_db_path, incoming_db_path):
    local_p = Path(local_db_path)
    incoming_p = Path(incoming_db_path)
    
    if not incoming_p.exists():
        return 0, 0
    if not local_p.exists():
        # If local doesn't exist, just copy incoming
        import shutil
        shutil.copy2(incoming_p, local_p)
        return -1, -1

    conn = sqlite3.connect(local_p, timeout=30)
    cur = conn.cursor()
    cur.execute(f"ATTACH DATABASE '{incoming_p}' AS incoming")
    
    # 1. Sessions to merge
    cur.execute("SELECT id FROM incoming.sessions WHERE id NOT IN (SELECT id FROM sessions)")
    new_sessions = [r[0] for r in cur.fetchall()]
    
    msg_count = 0
    if new_sessions:
        # Get column names for sessions
        cur.execute("PRAGMA incoming.table_info(sessions)")
        sess_cols = [c[1] for c in cur.fetchall()]
        cols_str = ", ".join(sess_cols)
        
        cur.execute(f"INSERT OR IGNORE INTO sessions ({cols_str}) SELECT {cols_str} FROM incoming.sessions WHERE id NOT IN (SELECT id FROM sessions)")
        
        # Get column names for messages (excluding auto-increment primary key 'id')
        cur.execute("PRAGMA incoming.table_info(messages)")
        msg_cols = [c[1] for c in cur.fetchall() if c[1] != 'id']
        msg_cols_str = ", ".join(msg_cols)
        
        for sid in new_sessions:
            cur.execute(f"""
                INSERT INTO messages ({msg_cols_str})
                SELECT {msg_cols_str} FROM incoming.messages
                WHERE session_id = ?
                ORDER BY id ASC
            """, (sid,))
            msg_count += cur.rowcount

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
    print(f"Merged {sess_c} sessions and {msg_c} messages successfully.")
