import sqlite3
import tarfile
import tempfile
import os

local_db = r"C:\Users\DELL\AppData\Local\hermes\profiles\youtube\state.db"

conn = sqlite3.connect(local_db)
cur = conn.cursor()

# Search for any message with dastaan in local db
cur.execute("""
    SELECT m.id, m.session_id, s.title, m.role, datetime(m.timestamp, 'unixepoch', 'localtime'), m.content
    FROM messages m
    LEFT JOIN sessions s ON m.session_id = s.id
    WHERE m.content LIKE '%dastaan%' COLLATE NOCASE
    ORDER BY m.timestamp DESC
    LIMIT 10
""")

print("--- MOST RECENT DASTAAN MESSAGES IN DB ---")
for r in cur.fetchall():
    print(f"Msg ID {r[0]} | Sess: {r[1]} | Sess Title: '{r[2]}' | Role: {r[3]} | Time: {r[4]}")
    print("Content preview:", repr(r[5][:200]))
    print("-" * 50)

conn.close()
