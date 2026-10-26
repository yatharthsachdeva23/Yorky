import sqlite3
import tarfile
import tempfile
import os

drive_tar = r"G:\My Drive\yorky_profile_package.tar.gz"

with tempfile.TemporaryDirectory() as td:
    with tarfile.open(drive_tar, "r:gz") as tar:
        tar.extract("state.db", td)
    db_path = os.path.join(td, "state.db")
    conn = sqlite3.connect(db_path)
    cur = conn.cursor()
    
    print("=== SESSIONS IN TARBALL ===")
    cur.execute("SELECT id, title, source, datetime(started_at, 'unixepoch', 'localtime'), datetime(last_activity_at, 'unixepoch', 'localtime') FROM sessions ORDER BY last_activity_at DESC LIMIT 10")
    for row in cur.fetchall():
        print(row)
        
    print("\n=== SESSIONS WITH ACTIVITY TODAY ===")
    cur.execute("SELECT session_id, count(*), max(datetime(timestamp, 'unixepoch', 'localtime')) FROM messages WHERE datetime(timestamp, 'unixepoch', 'localtime') >= '2026-10-25' GROUP BY session_id")
    for row in cur.fetchall():
        print(row)
        
    print("\n=== LATEST 20 MESSAGES OF TODAY ===")
    cur.execute("""
        SELECT id, session_id, role, datetime(timestamp, 'unixepoch', 'localtime'), substr(content, 1, 80)
        FROM messages 
        WHERE datetime(timestamp, 'unixepoch', 'localtime') >= '2026-10-25'
        ORDER BY id DESC LIMIT 20
    """)
    for row in cur.fetchall():
        txt = repr(row[4])
        print(f"{row[0]} | {row[1]} | {row[2]} | {row[3]} | {txt}")
        
    conn.close()
