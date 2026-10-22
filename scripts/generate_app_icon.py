import os
from PIL import Image

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    source_path = os.path.join(script_dir, "assets", "caremind_logo.png")
    if not os.path.exists(source_path):
        print(f"Error: {source_path} not found!")
        return

    base_img = Image.open(source_path).convert("RGBA")
    print(f"Loaded CareMind official logo: {base_img.size}")

    res_dir = os.path.normpath(os.path.join(script_dir, "..", "apps", "mobile", "android", "app", "src", "main", "res"))
    sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }

    for folder, sz in sizes.items():
        folder_path = os.path.join(res_dir, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        resized = base_img.resize((sz, sz), Image.Resampling.LANCZOS)
        
        # Save standard ic_launcher.png
        p1 = os.path.join(folder_path, "ic_launcher.png")
        resized.save(p1, "PNG")
        
        # Save round ic_launcher_round.png
        p2 = os.path.join(folder_path, "ic_launcher_round.png")
        resized.save(p2, "PNG")
        
        print(f"Saved {sz}x{sz} to {folder}")

    # 512x512 app_icon.png
    drawable_dir = os.path.join(res_dir, "drawable")
    os.makedirs(drawable_dir, exist_ok=True)
    p_store = os.path.join(drawable_dir, "app_icon.png")
    base_img.save(p_store, "PNG")
    print(f"Saved 512x512 to {p_store}")

    # Web icons
    web_dir = os.path.normpath(os.path.join(script_dir, "..", "apps", "mobile", "web"))
    web_icons = os.path.join(web_dir, "icons")
    os.makedirs(web_icons, exist_ok=True)
    
    base_img.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(web_icons, "Icon-192.png"), "PNG")
    base_img.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(web_icons, "Icon-512.png"), "PNG")
    base_img.resize((192, 192), Image.Resampling.LANCZOS).save(os.path.join(web_icons, "Icon-maskable-192.png"), "PNG")
    base_img.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(web_icons, "Icon-maskable-512.png"), "PNG")
    base_img.resize((64, 64), Image.Resampling.LANCZOS).save(os.path.join(web_dir, "favicon.png"), "PNG")
    print("Saved web icons and favicon")

if __name__ == "__main__":
    main()
