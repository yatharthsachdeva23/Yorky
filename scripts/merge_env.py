#!/usr/bin/env python3
"""
merge_env.py: Safely merge incoming .env updates while preserving machine-local keys.
Preserved keys: TELEGRAM_BOT_TOKEN, YORKY_DEVICE, YORKY_HOST
"""
import sys
import os

PRESERVE_KEYS = {
    'TELEGRAM_BOT_TOKEN',
    'YORKY_DEVICE',
    'YORKY_HOST'
}

def load_env_dict(path):
    d = {}
    lines = []
    if not os.path.exists(path):
        return d, lines
    with open(path, 'r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            lines.append(line)
            stripped = line.strip()
            if stripped and not stripped.startswith('#') and '=' in stripped:
                k, v = stripped.split('=', 1)
                d[k.strip()] = v.strip()
    return d, lines

def merge_env(incoming_path, local_path):
    if not os.path.exists(incoming_path):
        return

    local_dict, _ = load_env_dict(local_path)
    incoming_dict, incoming_lines = load_env_dict(incoming_path)

    # Keys to keep from local machine
    preserved_values = {}
    for k in PRESERVE_KEYS:
        if k in local_dict and local_dict[k]:
            preserved_values[k] = local_dict[k]

    new_lines = []
    seen_keys = set()

    for line in incoming_lines:
        stripped = line.strip()
        if stripped and not stripped.startswith('#') and '=' in stripped:
            k, v = stripped.split('=', 1)
            k = k.strip()
            seen_keys.add(k)
            if k in preserved_values:
                new_lines.append(f"{k}={preserved_values[k]}\n")
            else:
                new_lines.append(line)
        else:
            new_lines.append(line)

    # Also keep any local preserved keys that might not exist in incoming
    for k, v in preserved_values.items():
        if k not in seen_keys:
            new_lines.append(f"\n# Machine-local preserved key\n{k}={v}\n")

    os.makedirs(os.path.dirname(os.path.abspath(local_path)), exist_ok=True)
    with open(local_path, 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
    print(f"[merge_env] Successfully merged .env, preserved local keys: {list(preserved_values.keys())}")

if __name__ == '__main__':
    if len(sys.argv) < 3:
        print("Usage: merge_env.py <incoming_env> <local_env>")
        sys.exit(1)
    merge_env(sys.argv[1], sys.argv[2])
