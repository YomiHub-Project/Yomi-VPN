#!/usr/bin/env python3
"""Yomi-VPN 0.0.2: every icon size from the Yomi-Logo source, following the
sheet "Yomi-Applied-Astrology_logo_sizes" (Android / Windows Appx / ICO).
Run from the repo root with python3 + Pillow:  python3 scripts/dev/make_icons.py
Source: assets/icon/Yomi-VPN.png (= Yomi-Logo/Yomi-Icon/PNG/Yomi-VPN.png, 2048 px).
"""
import io, struct
from PIL import Image

SRC = 'assets/icon/Yomi-VPN.png'
RES = 'app/android/app/src/main/res'
src = Image.open(SRC).convert('RGBA')
logo = src.crop(src.getchannel('A').getbbox())          # drop the transparent margin
logo = logo.resize((max(logo.size),) * 2, Image.LANCZOS)  # square

def canvas(w, h, fill, bg=(0, 0, 0, 0)):
    """logo centred, its side = fill * min(w, h)"""
    out = Image.new('RGBA', (w, h), bg)
    s = max(1, round(min(w, h) * fill))
    out.alpha_composite(logo.resize((s, s), Image.LANCZOS), ((w - s) // 2, (h - s) // 2))
    return out

def save(img, path):
    img.save(path, optimize=True)

# Android launcher (sheet "Android": 48/72/96/144/192, logo fills 92%)
for d, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    save(canvas(px, px, 0.92), f'{RES}/mipmap-{d}/launcher_icon.png')
    # adaptive foreground: 108 dp canvas, logo inside the 66 dp safe zone
    fg = round(px * 108 / 48)
    save(canvas(fg, fg, 66 / 108), f'{RES}/drawable-{d}/ic_launcher_foreground.png')

# in-app icon (Settings › About shows it at 36 px; 3x density = 108 px)
save(canvas(144, 144, 1.0), 'app/assets/icon/Yomi-VPN.png')
save(canvas(512, 512, 1.0), 'assets/icon/Yomi-VPN_512.png')
save(canvas(432, 432, 66 / 108), 'app/assets/icon/Yomi-VPN_fg.png')

# Windows Appx (sheet "Windows Appx")
A = 'assets/icon/appx'
NAVY = (0x0E, 0x14, 0x28, 255)
save(canvas(44, 44, 42 / 44), f'{A}/Square44x44Logo.png')
save(canvas(50, 50, 48 / 50), f'{A}/StoreLogo.png')
save(canvas(71, 71, 0.76), f'{A}/Square71x71Logo.png')
save(canvas(150, 150, 114 / 150), f'{A}/Square150x150Logo.png')
save(canvas(310, 310, 0.76), f'{A}/Square310x310Logo.png')
save(canvas(310, 150, 0.70, NAVY), f'{A}/Wide310x150Logo.png')
save(canvas(620, 300, 0.70, NAVY), f'{A}/SplashScreen.png')

# ICO (sheet "ICO"): 16-32 px as 32-bit BMP, 40-256 px as PNG, + 96 and 128
def ico(path, sizes):
    entries = []
    for s in sizes:
        im = canvas(s, s, 0.96)
        if s <= 32:
            px = im.transpose(Image.FLIP_TOP_BOTTOM).tobytes('raw', 'BGRA')
            mask_row = ((s + 31) // 32) * 4
            data = struct.pack('<IiiHHIIiiII', 40, s, s * 2, 1, 32, 0, len(px) + mask_row * s, 0, 0, 0, 0)
            data += px + b'\0' * (mask_row * s)
        else:
            b = io.BytesIO(); im.save(b, 'PNG', optimize=True); data = b.getvalue()
        entries.append((s, data))
    head = struct.pack('<HHH', 0, 1, len(entries))
    off = 6 + 16 * len(entries)
    dir_, blob = b'', b''
    for s, data in entries:
        dir_ += struct.pack('<BBBBHHII', s % 256, s % 256, 0, 0, 1, 32, len(data), off + len(blob))
        blob += data
    open(path, 'wb').write(head + dir_ + blob)

SIZES = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]
for path in ['app/windows/runner/resources/app_icon.ico', 'assets/icon/Yomi-VPN.ico', 'app/assets/icon/Yomi-VPN.ico']:
    ico(path, SIZES)
print('icons written')
