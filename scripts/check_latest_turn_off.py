import sqlite3

conn = sqlite3.connect(r"C:\Users\DELL\AppData\Local\hermes\profiles\youtube\state.db")
cur = conn.cursor()
cur.execute("""
    SELECT id, title, source, 
           datetime(started_at, 'unixepoch', 'localtime'), 
           datetime(last_activity_at, 'unixepoch', 'localtime'), 
           (SELECT count(*) FROM messages WHERE session_id = sessions.id)
    FROM sessions 
    ORDER BY last_activity_at DESC 
    LIMIT 6
""")
print("=== TOP 6 SESSIONS BY LAST ACTIVITY ===")
for r in cur.fetchall():
    print(r)

print("\n=== LATEST 10 MESSAGES IN STATE.DB ===")
cur.execute("""
    SELECT id, session_id, role, datetime(timestamp, 'unixepoch', 'localtime'), substr(content, 1, 100)
    FROM messages
    ORDER BY id DESC
    LIMIT 10
""")
for r in cur.fetchall():
    print(f"ID {r[0]} | Sess: {r[1]} | Role: {r[2]} | Time: {r[3]} | Content: {repr(r[4])}")

conn.close()
