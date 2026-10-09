---
tags: [skill, google-images, thumbnail, cdp, download]
created: 2026-09-22
updated: 2026-09-22
status: active
---

# 📥 Google Images Thumbnail → High-Res Download Workflow

> **Skill**: `google-images-thumbnail-download`
> **Purpose**: Extract exact high-res image URL from Google Images preview panel via CDP, avoiding gstatic.com thumbnails and source-site guesswork.

---

## Problem
Clicking a Google Images thumbnail shows a `gstatic.com` compressed preview first. The real high-res external URL loads asynchronously in the side panel (1-3 seconds). Downloading the gstatic URL gives wrong/low-quality image.

## Solution
Extract the real URL from the preview panel after it swaps, using CDP.

## Prerequisites
- Chrome with CDP on port 9222 (Profile 8)
- `start_chrome_cdp.bat` run and CDP ready

## Workflow Steps

### 1. Open Google Images
```bash
browser_navigate(url="https://www.google.com/search?q=YOUR_QUERY&tbm=isch")
```

### 2. Ensure Images Tab Active
```bash
# If on "All" tab, click Images
browser_click(ref="e33")  # ref from snapshot for "Images" tab
sleep 2
```

### 3. Click Target Thumbnail (by index)
```bash
# N = 0 for 1st, 1 for 2nd, 2 for 3rd, etc.
browser_cdp(
  method="Runtime.evaluate",
  params={"expression": "document.querySelectorAll('[role=\"listitem\"]')[N]?.click()"},
  target_id="<google-search-tab-id>"
)
```

### 4. CRITICAL: Wait for Preview Swap
```bash
sleep 5
# Must be ≥3 seconds for gstatic→external swap
```

### 5. Extract Real High-Res URL via CDP
```bash
browser_cdp(
  method="Runtime.evaluate",
  params={"expression": "(() => {\n  const imgs = Array.from(document.querySelectorAll('img')).filter(img =>\n    img.src &&\n    img.src.startsWith('http') &&\n    !img.src.includes('gstatic.com') &&\n    !img.src.includes('google.com') &&\n    img.naturalWidth > 600\n  );\n  if (imgs.length > 0) {\n    return {url: imgs[0].src, width: imgs[0].naturalWidth, height: imgs[0].naturalHeight};\n  }\n  return null;\n})();"},
  target_id="<google-search-tab-id>"
)
```
**Returns:** `{"url": "https://external-site.com/image.jpg", "width": 2800, "height": 1869}`

### 6. Download via curl
```bash
cd "C:\Desktop\Antigravity Projects\YouTube Manager\data\your_folder"
curl -L -o "descriptive_name.jpg" "EXTRACTED_URL"
```

### 7. Verify
```bash
ls -la filename.jpg
# Check file size > 500KB for high-res
```

---

## Anti-Patterns (NEVER DO)

| Wrong | Why |
|-------|-----|
| Download gstatic.com URL | Compressed thumbnail, wrong image |
| Sleep < 3s after click | Preview hasn't swapped yet |
| Visit source site & guess | 10-20 images, no visual match possible |
| Click "Visit" button | Extra step, still need to identify correct image |
| Use browser_click refs for grid | Refs stale after scroll/navigation |

---

## Success Criteria
- Downloaded file > 1MB (usually 2-30MB for high-res)
- Dimensions match CDP return (width > 1000px)
- File is the EXACT image shown in Google preview panel for that thumbnail

---

## Example: 3rd Raj Soin Hall Image (Sept 22, 2026)
- **Query**: `Raj Soin Hall DTU`
- **Index**: 2 (3rd image, 0-indexed)
- **Extracted**: `https://creatorsarchitects.com/projects/dtu-raj-soin-hall/Soin_LAL0695.jpg`
- **Dimensions**: 2800×1869
- **File**: 2.8 MB
- **Path**: `data/raj_soin_hall_google_top4/3rd_image_real_preview.jpg`

---

## CDP Target ID
Get via `Target.getTargets` → find page with title "Raj Soin Hall DTU - Google Search" and `attached: true`

---

## Related Skills
- [[🤖 Subagent Delegation Protocol]]
- [[⚙️ Active Skills Architecture]]
- [[⚡ Google Flow Master Guide]] (for thumbnail usage in Flow)