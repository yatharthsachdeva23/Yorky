import sqlite3
import datetime
from pathlib import Path

db_path = r"C:\Users\DELL\AppData\Local\hermes\profiles\youtube\state.db"
conn = sqlite3.connect(db_path)
cur = conn.cursor()

print("=== SESSIONS (RECENT) ===")
cur.execute("""
    SELECT id, title, source, 
           datetime(started_at, 'unixepoch', 'localtime'), 
           datetime(last_activity_at, 'unixepoch', 'localtime'),
           message_count
    FROM sessions 
    ORDER BY last_activity_at DESC 
    LIMIT 6
""")
for r in cur.fetchall():
    print(r)

print("\n=== LATEST 25 MESSAGES FROM MAIN SESSION ===")
cur.execute("""
    SELECT id, session_id, role, datetime(timestamp, 'unixepoch', 'localtime'), content
    FROM messages 
    WHERE session_id = '20261025_232747_8689da'
    ORDER BY id DESC 
    LIMIT 25
""")
rows = cur.fetchall()
for r in reversed(rows):
    txt = ascii(r[4][:250])
    print(f"[{r[3]}] ({r[2]}): {txt}")

conn.close()

print("\n=== RECENTLY MODIFIED FILES IN WORKSPACE ===")
now = datetime.datetime.now()
workspace = Path(r"c:\Desktop\Antigravity Projects\YouTube Manager")
for p in sorted(workspace.rglob("*"), key=lambda x: x.stat().st_mtime if x.exists() else 0, reverse=True)[:25]:
    if ".git" in p.parts or "__pycache__" in p.parts:
        continue
    try:
        mtime = datetime.datetime.fromtimestamp(p.stat().st_mtime)
        print(f"{mtime.strftime('%Y-%m-%d %H:%M:%S')} | {p.relative_to(workspace)}")
    except Exception:
        pass
