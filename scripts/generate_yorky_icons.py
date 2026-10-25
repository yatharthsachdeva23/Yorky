import math
from pathlib import Path
from PIL import Image, ImageDraw

def create_base_yorky(img_path, canvas_size=(512, 512)):
    yorky_raw = Image.open(img_path).convert("RGBA")
    
    # Create transparent square canvas
    canvas = Image.new("RGBA", canvas_size, (0, 0, 0, 0))
    
    # Scale Yorky to fit nicely (height ~480 to leave room around borders)
    target_h = int(canvas_size[1] * 0.94)
    aspect = yorky_raw.width / yorky_raw.height
    target_w = int(target_h * aspect)
    
    resized_yorky = yorky_raw.resize((target_w, target_h), Image.Resampling.LANCZOS if hasattr(Image, "Resampling") else Image.ANTIALIAS)
    
    # Offset slightly to the left to balance badge on bottom-right
    offset_x = int((canvas_size[0] - target_w) * 0.35)
    offset_y = int((canvas_size[1] - target_h) * 0.5)
    
    canvas.paste(resized_yorky, (offset_x, offset_y), resized_yorky)
    return canvas

def add_sync_badge(base_img):
    img = base_img.copy()
    draw = ImageDraw.Draw(img)
    
    # Badge geometry
    cx, cy = 375, 375
    r = 105
    
    # Draw drop shadow / outer glow
    for dr, alpha in [(8, 40), (5, 80), (3, 140)]:
        draw.ellipse([cx - r - dr, cy - r - dr, cx + r + dr, cy + r + dr], fill=(0, 0, 0, alpha))
        
    # Draw dark circular badge background
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(24, 24, 37, 255), outline=(0, 230, 118, 255), width=8)
    
    # Draw Sync Symbol (two circular arrows)
    # Arc parameters
    arc_r = 55
    arc_box = [cx - arc_r, cy - arc_r, cx + arc_r, cy + arc_r]
    
    # Arc 1: top-right to bottom-right (from 220 to 350 deg)
    draw.arc(arc_box, start=210, end=345, fill=(0, 230, 118, 255), width=12)
    # Arrow 1 at 345 deg (near top right pointing down/right)
    # Calculate arrowhead coordinates
    angle_rad1 = math.radians(345)
    tip1_x = cx + arc_r * math.cos(angle_rad1)
    tip1_y = cy + arc_r * math.sin(angle_rad1)
    # Arrow points roughly tangent to circle: dx = -sin(theta), dy = cos(theta)
    # At 345, cos is +, sin is -
    # Tangent vector (pointing in direction of clockwise flow):
    # dx = -math.sin(angle_rad1), dy = math.cos(angle_rad1)
    tangent_len = 22
    perp_len = 16
    tx1 = -math.sin(angle_rad1)
    ty1 = math.cos(angle_rad1)
    px1 = -ty1
    py1 = tx1
    
    p_tip1 = (tip1_x + tx1 * 8, tip1_y + ty1 * 8)
    p_left1 = (tip1_x - tx1 * tangent_len + px1 * perp_len, tip1_y - ty1 * tangent_len + py1 * perp_len)
    p_right1 = (tip1_x - tx1 * tangent_len - px1 * perp_len, tip1_y - ty1 * tangent_len - py1 * perp_len)
    draw.polygon([p_tip1, p_left1, p_right1], fill=(0, 230, 118, 255))
    
    # Arc 2: bottom-left to top-left (from 30 to 165 deg)
    draw.arc(arc_box, start=30, end=165, fill=(0, 230, 118, 255), width=12)
    # Arrow 2 at 165 deg
    angle_rad2 = math.radians(165)
    tip2_x = cx + arc_r * math.cos(angle_rad2)
    tip2_y = cy + arc_r * math.sin(angle_rad2)
    tx2 = -math.sin(angle_rad2)
    ty2 = math.cos(angle_rad2)
    px2 = -ty2
    py2 = tx2
    
    p_tip2 = (tip2_x + tx2 * 8, tip2_y + ty2 * 8)
    p_left2 = (tip2_x - tx2 * tangent_len + px2 * perp_len, tip2_y - ty2 * tangent_len + py2 * perp_len)
    p_right2 = (tip2_x - tx2 * tangent_len - px2 * perp_len, tip2_y - ty2 * tangent_len - py2 * perp_len)
    draw.polygon([p_tip2, p_left2, p_right2], fill=(0, 230, 118, 255))
    
    return img

def add_new_badge(base_img):
    img = base_img.copy()
    draw = ImageDraw.Draw(img)
    
    cx, cy = 375, 375
    r = 105
    
    # Draw drop shadow
    for dr, alpha in [(8, 40), (5, 80), (3, 140)]:
        draw.ellipse([cx - r - dr, cy - r - dr, cx + r + dr, cy + r + dr], fill=(0, 0, 0, alpha))
        
    # Draw dark circular badge background with bright blue/indigo border
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(24, 24, 37, 255), outline=(96, 165, 250, 255), width=8)
    
    # Draw Plus Symbol (+)
    plus_len = 45
    plus_thick = 14
    # Horizontal bar
    draw.rectangle([cx - plus_len, cy - plus_thick//2, cx + plus_len, cy + plus_thick//2], fill=(96, 165, 250, 255))
    # Vertical bar
    draw.rectangle([cx - plus_thick//2, cy - plus_len, cx + plus_thick//2, cy + plus_len], fill=(96, 165, 250, 255))
    
    return img

if __name__ == "__main__":
    src_img = r"C:\Users\DELL\.gemini\antigravity\brain\d2723832-7768-4750-8aa8-e04b8f263a24\yorky_done_trans.png"
    out_dir = Path(r"c:\Desktop\Antigravity Projects\YouTube Manager\assets")
    out_dir.mkdir(parents=True, exist_ok=True)
    
    base = create_base_yorky(src_img)
    
    # 1. Sync Resume Icon
    sync_img = add_sync_badge(base)
    sync_png = out_dir / "yorky_sync.png"
    sync_ico = out_dir / "yorky_sync.ico"
    sync_img.save(sync_png, format="PNG")
    sync_img.save(sync_ico, format="ICO", sizes=[(16,16), (24,24), (32,32), (48,48), (64,64), (128,128), (256,256)])
    print(f"Generated: {sync_ico}")
    
    # 2. New Chat Icon
    new_img = add_new_badge(base)
    new_png = out_dir / "yorky_new.png"
    new_ico = out_dir / "yorky_new.ico"
    new_img.save(new_png, format="PNG")
    new_img.save(new_ico, format="ICO", sizes=[(16,16), (24,24), (32,32), (48,48), (64,64), (128,128), (256,256)])
    print(f"Generated: {new_ico}")
