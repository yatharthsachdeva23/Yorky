import json

transcript_path = r"C:\Users\DELL\.gemini\antigravity\brain\d2723832-7768-4750-8aa8-e04b8f263a24\.system_generated\logs\transcript.jsonl"

with open(transcript_path, "r", encoding="utf-8", errors="ignore") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            entry = json.loads(line)
            idx = entry.get("step_index")
            if idx in range(18315, 18360):
                content = entry.get("content", "")
                if entry.get("type") == "PLANNER_RESPONSE" and content and len(content.strip()) > 50:
                    print(f"--- Step {idx} ---")
                    print(ascii(content[:2000]))
                    print("\n" + "="*50 + "\n")
        except Exception:
            pass
