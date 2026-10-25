import sqlite3
import sys
from pathlib import Path

def get_latest_session(db_path):
    p = Path(db_path)
    if not p.exists():
        return None, None
    try:
        conn = sqlite3.connect(p, timeout=5)
        cur = conn.cursor()
        cur.execute("SELECT id, coalesce(title, id) FROM sessions ORDER BY last_activity_at DESC LIMIT 1")
        row = cur.fetchone()
        conn.close()
        if row:
            return row[0], row[1]
    except Exception:
        pass
    return None, None

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: get_latest_session.py <state_db_path> [--id-only]")
        sys.exit(1)
    
    db_path = sys.argv[1]
    id_only = "--id-only" in sys.argv
    sess_id, sess_title = get_latest_session(db_path)
    if sess_id:
        if id_only:
            print(sess_id)
        else:
            print(f"{sess_id}|{sess_title}")
