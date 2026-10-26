import sqlite3
import tarfile
import tempfile
import os
import sys

local_db = r"C:\Users\DELL\AppData\Local\hermes\profiles\youtube\state.db"
drive_tar = r"G:\My Drive\yorky_profile_package.tar.gz"

def inspect_db(db_path, label):
    print(f"\n================ {label} ================")
    conn = sqlite3.connect(db_path)
    cur = conn.cursor()
    
    # 1. Sessions ordered by last_activity_at
    print("--- Top 5 Sessions by Activity ---")
    cur.execute("SELECT id, title, datetime(last_activity_at, 'unixepoch', 'localtime'), last_activity_at FROM sessions ORDER BY last_activity_at DESC LIMIT 5")
    for row in cur.fetchall():
        cur.execute("SELECT count(*) FROM messages WHERE session_id = ?", (row[0],))
        cnt = cur.fetchone()[0]
        title = (row[1] or "")[:40]
        print(f"Session: {row[0]} | Title: '{title}' | Last: {row[2]} | Msgs: {cnt}")

    # 2. Latest 15 messages in the entire database
    print("\n--- Latest 15 Messages Across All Sessions ---")
    cur.execute("SELECT id, session_id, role, datetime(timestamp, 'unixepoch', 'localtime'), substr(content, 1, 150) FROM messages ORDER BY id DESC LIMIT 15")
    for row in cur.fetchall():
        txt = repr(row[4])[:120]
        print(f"Msg ID: {row[0]} | Sess: {row[1][:18]}... | Role: {row[2]} | Time: {row[3]} | Content: {txt}")

    conn.close()

inspect_db(local_db, "LOCAL DATABASE")

if os.path.exists(drive_tar):
    with tempfile.TemporaryDirectory() as td:
        with tarfile.open(drive_tar, "r:gz") as tar:
            tar.extract("state.db", td)
        extracted_db = os.path.join(td, "state.db")
        inspect_db(extracted_db, "GOOGLE DRIVE TARBALL DATABASE")
