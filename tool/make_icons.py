"""生成 enPractice 图标：米黄底 + 暖棕 'A' + 光标。
Windows: app_icon.ico（多尺寸）
Android: mipmap-*/ic_launcher.png 与 ic_launcher_round.png
"""
import os
from PIL import Image, ImageDraw, ImageFont

BG = (244, 238, 224, 255)      # 米黄
SURF = (255, 252, 243, 255)    # 近白
TAN = (179, 137, 79, 255)      # 暖棕
TAN_DARK = (150, 111, 59, 255)
GREEN = (108, 154, 108, 255)
RED = (192, 95, 79, 255)

FONT = r"C:\Windows\Fonts\arialbd.ttf"

def rounded(path, size, radius_ratio=0.22):
    im = Image.new("RGBA", (size, size), (0,0,0,0))
    d = ImageDraw.Draw(im)
    r = int(size * radius_ratio)
    d.rounded_rectangle([0,0,size-1,size-1], radius=r, fill=BG)
    # 内圈近白卡片
    pad = int(size*0.05)
    d.rounded_rectangle([pad,pad,size-1-pad,size-1-pad], radius=int(size*0.16),
                        fill=SURF, outline=(228,217,194,255), width=max(1,int(size*0.012)))
    # 字母 A
    try:
        font = ImageFont.truetype(FONT, int(size*0.52))
    except Exception:
        font = ImageFont.load_default()
    a = "A"
    box = d.textbbox((0,0), a, font=font)
    w, h = box[2]-box[0], box[3]-box[1]
    tx = (size-w)/2 - box[0]
    ty = (size-h)/2 - box[1] - int(size*0.05)
    d.text((tx, ty), a, font=font, fill=TAN)
    # 光标（竖线，模拟打字）
    caret_x = tx + w + int(size*0.02)
    caret_top = ty + int(size*0.10)
    caret_bottom = ty + h
    d.rectangle([caret_x, caret_top, caret_x+max(2,int(size*0.05)), caret_bottom], fill=TAN_DARK)
    return im

def main():
    root = r"E:\enlx\enpractice"
    # Windows ico
    sizes = [16, 24, 32, 48, 64, 128, 256]
    ims = [rounded(root, s) for s in sizes]
    ico_dir = os.path.join(root, "build", "windows", "runner", "resources")
    os.makedirs(ico_dir, exist_ok=True)
    ims[-1].save(os.path.join(ico_dir, "app_icon.ico"),
                 format="ICO", sizes=[(s,s) for s in sizes])

    # Android mipmaps
    mipmap_sizes = {"mdpi":48, "hdpi":72, "xhdpi":96, "xxhdpi":144, "xxxhdpi":192}
    base = os.path.join(root, "android", "app", "src", "main", "res")
    for folder, s in mipmap_sizes.items():
        d = os.path.join(base, "mipmap-" + folder)
        os.makedirs(d, exist_ok=True)
        icon = rounded(root, s).convert("RGB")
        icon.save(os.path.join(d, "ic_launcher.png"))
        icon.save(os.path.join(d, "ic_launcher_round.png"))
    print("icons done")

if __name__ == "__main__":
    main()
