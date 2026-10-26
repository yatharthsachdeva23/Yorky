import json

transcript_path = r"C:\Users\DELL\.gemini\antigravity\brain\d2723832-7768-4750-8aa8-e04b8f263a24\.system_generated\logs\transcript.jsonl"

print("Searching transcript...")
hits = []
with open(transcript_path, "r", encoding="utf-8", errors="ignore") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            entry = json.loads(line)
            content = entry.get("content", "")
            if isinstance(content, str):
                if any(k in content.lower() for k in ["8 channels", "suggested channels", "target universe", "candidate channels", "pipeline channels"]):
                    hits.append((entry.get("step_index"), entry.get("created_at"), content[:300]))
        except Exception:
            pass

print(f"Found {len(hits)} hits:")
for h in hits[-10:]:
    print(f"Step {h[0]} ({h[1]}): {repr(h[2])}")
