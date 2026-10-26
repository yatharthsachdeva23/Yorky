import sqlite3
import tarfile
import tempfile
import os

local_db = r"C:\Users\DELL\AppData\Local\hermes\profiles\youtube\state.db"
drive_tar = r"G:\My Drive\yorky_profile_package.tar.gz"

def search_sessions(db_path, label):
    print(f"\n=== SESSIONS IN {label} ===")
    conn = sqlite3.connect(db_path)
    cur = conn.cursor()
    cur.execute("""
        SELECT id, title, source, 
               datetime(started_at, 'unixepoch', 'localtime'), 
               datetime(last_activity_at, 'unixepoch', 'localtime'),
               (SELECT count(*) FROM messages WHERE session_id = sessions.id) as msg_cnt
        FROM sessions 
        WHERE datetime(last_activity_at, 'unixepoch', 'localtime') >= '2026-10-24'
        ORDER BY last_activity_at DESC
    """)
    rows = cur.fetchall()
    print(f"Total sessions from 2026-10-24+: {len(rows)}")
    for r in rows:
        print(f"ID: {r[0]} | Title: '{r[1]}' | Source: {r[2]} | Started: {r[3]} | LastActive: {r[4]} | Msgs: {r[5]}")
        
    # Search for "dastaan" in messages
    cur.execute("SELECT id, session_id, role, datetime(timestamp, 'unixepoch', 'localtime'), substr(content, 1, 100) FROM messages WHERE content LIKE '%dastaan%' COLLATE NOCASE ORDER BY id DESC LIMIT 10")
    d_rows = cur.fetchall()
    print(f"\nRecent 'dastaan' messages in {label}: {len(d_rows)}")
    for dr in d_rows:
        txt = repr(dr[4])
        print(f"  Msg {dr[0]} in {dr[1]} ({dr[2]} at {dr[3]}): {txt}")
    conn.close()

search_sessions(local_db, "LOCAL DB")

if os.path.exists(drive_tar):
    with tempfile.TemporaryDirectory() as td:
        with tarfile.open(drive_tar, "r:gz") as tar:
            tar.extract("state.db", td)
        extracted_db = os.path.join(td, "state.db")
        search_sessions(extracted_db, "DRIVE TARBALL")
