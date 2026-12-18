#!/usr/bin/env python3
"""Generates platform launcher icons and launch images from the CIC brand assets.

Run from the project root with Pillow installed:
    python3 tool/generate_brand_icons.py
Source artwork: assets/images/cic_icon.png (full icon), cic_emblem.png (white badge),
docs/branding/*.svg (vector sources).
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ICON = Image.open(ROOT / 'assets/images/cic_icon.png').convert('RGBA')
EMBLEM = Image.open(ROOT / 'assets/images/cic_emblem.png').convert('RGBA')
FOREGROUND_SRC = ROOT / 'docs/branding/foreground.png'
if not FOREGROUND_SRC.exists():
    # rasterize fallback from emblem with padding
    FOREGROUND = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    fg = EMBLEM.resize((760, 760), Image.LANCZOS)
    FOREGROUND.alpha_composite(fg, (132, 132))
else:
    FOREGROUND = Image.open(FOREGROUND_SRC).convert('RGBA')

BG = (10, 14, 21, 255)  # #0A0E15

def save_resized(src: Image.Image, dst: Path, size: int, rgb: bool = False):
    dst.parent.mkdir(parents=True, exist_ok=True)
    img = src.resize((size, size), Image.LANCZOS)
    if rgb:
        bg = Image.new('RGB', img.size, BG[:3])
        bg.paste(img, mask=img.split()[-1])
        img = bg
    img.save(dst, optimize=True)

# Android legacy icons
android_res = ROOT / 'android/app/src/main/res'
for density, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save_resized(ICON, android_res / f'mipmap-{density}' / 'ic_launcher.png', px)
# Android adaptive foreground (108dp canvas)
for density, px in {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432}.items():
    save_resized(FOREGROUND, android_res / f'mipmap-{density}' / 'ic_launcher_foreground.png', px)
# Native launch logo (emblem only)
save_resized(EMBLEM, android_res / 'drawable-nodpi' / 'launch_logo.png', 384)

# iOS AppIcon set
ios_icons = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for png in sorted(ios_icons.glob('Icon-App-*.png')):
    # filenames like Icon-App-1024x1024@1x.png / Icon-App-83.5x83.5@2x.png
    stem = png.stem.replace('Icon-App-', '')
    size_part, _, scale_part = stem.partition('@')
    logical = float(size_part.split('x')[0])
    scale = int(scale_part.replace('x', '') or '1')
    px = int(round(logical * scale))
    save_resized(ICON, png, px, rgb=True)

# iOS LaunchImage (dark background + emblem + My CIC text)
def make_launch_image(scale: int) -> Image.Image:
    w, h = 168 * scale, 208 * scale
    img = Image.new('RGB', (w, h), BG[:3])
    emblem_px = int(142 * scale)
    emblem = EMBLEM.resize((emblem_px, emblem_px), Image.LANCZOS)
    img.paste(emblem, ((w - emblem_px) // 2, int(10 * scale)), emblem)
    draw = ImageDraw.Draw(img)
    font_path = '/usr/share/fonts/julietaula-montserrat-fonts/Montserrat-Bold.otf'
    try:
        font = ImageFont.truetype(font_path, int(30 * scale))
    except Exception:
        font = ImageFont.load_default()
    text = 'My CIC'
    box = draw.textbbox((0, 0), text, font=font)
    tw = box[2] - box[0]
    draw.text(((w - tw) / 2, int(156 * scale)), text, font=font, fill=(255, 255, 255))
    return img

launch_dir = ROOT / 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
for name, scale in [('LaunchImage.png', 1), ('LaunchImage@2x.png', 2), ('LaunchImage@3x.png', 3)]:
    make_launch_image(scale).save(launch_dir / name, optimize=True)

# macOS iconset
macos_icons = ROOT / 'macos/Runner/Assets.xcassets/AppIcon.appiconset'
for png in sorted(macos_icons.glob('app_icon_*.png')):
    px = int(png.stem.replace('app_icon_', ''))
    save_resized(ICON, png, px, rgb=True)
# Add missing macOS sizes if the set uses them
for px in (16, 32, 64, 128, 256, 512, 1024):
    target = macos_icons / f'app_icon_{px}.png'
    if not target.exists():
        save_resized(ICON, target, px, rgb=True)

# Windows .ico (Pillow builds all requested sizes from the 256 master)
ico_path = ROOT / 'windows/runner/resources/app_icon.ico'
ico_master = Image.new('RGB', (256, 256), BG[:3])
scaled = ICON.resize((256, 256), Image.LANCZOS)
ico_master.paste(scaled, mask=scaled.split()[-1])
ico_master.save(ico_path, format='ICO', sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])

print('Generated Android/iOS/macOS/Windows icons and launch images.')
