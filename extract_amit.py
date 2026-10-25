import sys, re, json, subprocess

# Read the log file
with open("/c/Users/DELL/AppData/Local/hermes/profiles/youtube/cache/terminal-output/out-1792667863-10600-34d0.log", "r", encoding="utf8") as f:
    text = f.read()

# Find ytInitialData
start = text.find('"ytInitialData"')
if start > 0:
    # Find the opening brace
    depth = 0
    in_str = False
    escape = False
    start_idx = text.find('{', start)
    
    for i in range(start_idx, min(start_idx + 50000, len(text))):
        c = text[i]
        if escape:
            escape = False
            continue
        if c == '\\' and i > start_idx and text[i-1] != '\\':
            escape = True
            continue
        if c == '"' and not escape:
            in_str = not in_str
            continue
        if c == '{' and not in_str:
            depth += 1
        if c == '}' and not in_str:
            depth -= 1
            if depth == 0:
                json_end = i + 1
                break
    
    json_str = text[start_idx:json_end]
    try:
        data = json.loads(json_str)
        
        result = {}
        
        # Look for browse endpoint / channel ID
        browse_id = data.get('browseEndpoint', {}).get('browseId', 'N/A')
        result['channel_id'] = browse_id
        
        # Look for twoColumnBrowseResultsRenderer
        tc = data.get('twoColumnBrowseResultsRenderer')
        if tc:
            # Channel metadata
            cm = tc.get('channelMetadataRenderer', {})
            if cm:
                result['channel_name'] = cm.get('title', 'N/A')
                result['description'] = cm.get('description', {}).get('content', 'N/A')[:200]
                # Thumbnail
                thumbnails = cm.get('avatar', {}).get('thumbnails', [])
                if thumbnails:
                    result['avatar_url'] = thumbnails[0].get('url', 'N/A')
            
            # Browse info
            brow = tc.get('browseInfo', {})
            if brow:
                result['view_count'] = brow.get('viewCount', {}).get('shortViewCount', 'N/A')
        
        # Look for header info  
        h = data.get('header', {})
        if h:
            # Playback context
            pc = h.get('playbackContext', {})
            if pc:
                result['server_time'] = pc.get('timingInfo', {}).get('serverTime', 'N/A')
        
        # Look for metadata
        md = data.get('metadata', {})
        if md:
            result['metadata_keys'] = list(md.keys())
        
        # Look for contents
        cont = data.get('contents', {})
        if cont:
            # Try to find video entries
            grid = cont.get('gridRenderer', {})
            if grid:
                # Look for video count
                vi = grid.get('videoCount', {}).get('runs', [{}])[0]
                if vi:
                    result['total_videos'] = vi.get('text', 'N/A')
            
            # Browse tabs
            tabs = cont.get('tabs', [])
            for tab in tabs:
                tab_title = tab.get('tabRenderer', {}).get('title', {}).get('runs', [{}])[0].get('text', '')
                print(f"Tab: {tab_title}")
        
        # Print what we found
        print("=== EXTRACTED CHANNEL DATA ===")
        for k, v in result.items():
            print(f"{k}: {v}")
            
    except json.JSONDecodeError as e:
        print(f"JSON parse error: {e}")
        # Try to find smaller parseable chunks
        print(f"JSON string length: {len(json_str)}")
        # Find first 500 chars
        print(f"First 500: {json_str[:500]}")
else:
    print("ytInitialData not found in text")
    # Try to find any JSON object
    json_starts = [(m.start(), text[m.start():m.end()]) for m in re.finditer(r'\{.*', text)]
    print(f"Found {len(json_starts)} potential JSON starts")
    for start, fragment in json_starts[:5]:
        print(f"  Start {start}: {fragment[:100]}")