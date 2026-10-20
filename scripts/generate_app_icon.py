import os
import math
from PIL import Image, ImageDraw

def create_caremind_icon(size):
    # Create super-sampled image for antialiasing
    scale = 4
    s = size * scale
    img = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Background Rounded Rectangle (Squircle)
    radius = int(s * 0.22) # Squircle radius
    pad = int(s * 0.04)
    x0, y0, x1, y1 = pad, pad, s - pad, s - pad

    # Create gradient background
    grad = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    c_start = (13, 148, 136) # #0D9488 Vibrant Teal
    c_end = (20, 184, 166)   # #14B8A6 Light Teal
    for y in range(s):
        ratio = y / s
        r = int(c_start[0] + (c_end[0] - c_start[0]) * ratio)
        g = int(c_start[1] + (c_end[1] - c_start[1]) * ratio)
        b = int(c_start[2] + (c_end[2] - c_start[2]) * ratio)
        ImageDraw.Draw(grad).line([(0, y), (s, y)], fill=(r, g, b, 255))

    # Mask for rounded corners
    mask = Image.new('L', (s, s), 0)
    ImageDraw.Draw(mask).rounded_rectangle([x0, y0, x1, y1], radius=radius, fill=255)

    # Apply mask
    bg = Image.composite(grad, Image.new('RGBA', (s, s), (0, 0, 0, 0)), mask)

    # 2. Draw Health & Safety Shield in the center
    fg = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)

    cx, cy = s / 2, s / 2
    shield_w = s * 0.52
    shield_h = s * 0.60
    top = cy - shield_h * 0.48
    bottom = cy + shield_h * 0.52
    left = cx - shield_w / 2
    right = cx + shield_w / 2

    # Shield polygon outline points
    # Top curved curve, vertical sides, and bottom converging point
    shield_pts = []
    # Top edge with slight curve upwards
    steps = 20
    for i in range(steps + 1):
        t = i / steps
        x = left + t * shield_w
        # slight arch
        y = top + math.sin(t * math.pi) * (s * 0.03)
        shield_pts.append((x, y))
    
    # Down right side
    mid_y = cy + shield_h * 0.05
    shield_pts.append((right, mid_y))

    # Curved taper to bottom point
    taper_steps = 20
    for i in range(1, taper_steps):
        t = i / taper_steps
        x = right - (right - cx) * (t ** 1.3)
        y = mid_y + (bottom - mid_y) * t
        shield_pts.append((x, y))
    
    shield_pts.append((cx, bottom))

    for i in range(1, taper_steps):
        t = i / taper_steps
        x = cx - (cx - left) * ((1 - t) ** 1.3)
        y = bottom - (bottom - mid_y) * (1 - t)
        shield_pts.append((x, y))
    
    shield_pts.append((left, mid_y))

    # Draw white filled shield
    fg_draw.polygon(shield_pts, fill=(255, 255, 255, 255))

    # 3. Inside the shield: Cutout medical cross + heart symbol in teal
    # Cross dimensions
    cross_w = shield_w * 0.44
    bar_thick = cross_w * 0.32
    cross_h = shield_h * 0.42
    cross_cy = cy + s * 0.01

    # Vertical bar
    v_box = [cx - bar_thick / 2, cross_cy - cross_h / 2, cx + bar_thick / 2, cross_cy + cross_h / 2]
    # Horizontal bar
    h_box = [cx - cross_w / 2, cross_cy - bar_thick / 2, cx + cross_w / 2, cross_cy + bar_thick / 2]

    # Fill cross in primary teal color
    cross_color = (13, 148, 136, 255)
    fg_draw.rounded_rectangle(v_box, radius=int(bar_thick * 0.25), fill=cross_color)
    fg_draw.rounded_rectangle(h_box, radius=int(bar_thick * 0.25), fill=cross_color)

    # Composite shield onto background
    final_img = Image.alpha_composite(bg, fg)

    # Downsample with high-quality Lanczos filter
    return final_img.resize((size, size), Image.Resampling.LANCZOS)

def main():
    res_dir = r"d:\Project\caremind\Caremind_app\apps\mobile\android\app\src\main\res"
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }

    for folder, sz in sizes.items():
        target_path = os.path.join(res_dir, folder, "ic_launcher.png")
        icon = create_caremind_icon(sz)
        icon.save(target_path, "PNG")
        print(f"Saved {sz}x{sz} icon to {target_path}")

    # Also save standard play store 512x512 icon
    store_icon_path = r"d:\Project\caremind\Caremind_app\apps\mobile\android\app\src\main\res\drawable\app_icon.png"
    os.makedirs(os.path.dirname(store_icon_path), exist_ok=True)
    create_caremind_icon(512).save(store_icon_path, "PNG")
    print(f"Saved 512x512 icon to {store_icon_path}")

if __name__ == "__main__":
    main()
