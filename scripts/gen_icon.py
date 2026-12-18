#!/usr/bin/env python3
"""从 docs/icon-source.png 生成各密度启动图标。

设计：深蓝黑底「机架分层」——三条刀片服务器立体堆叠，最下层橙色，
      象征 PVE 的虚拟化分层，不使用上游商标图形。
用法：python3 scripts/gen_icon.py
"""
import os
from PIL import Image, ImageDraw

SRC = "docs/icon-source.png"
RES = "android/app/src/main/res"
MASTER = 1024
RADIUS = 0.22          # 圆角半径占比，与主流桌面 squircle 接近
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def rounded(img, radius_ratio=RADIUS, circle=False):
    size = img.size[0]
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    inset = int(size * 0.02)          # 2% 内缩，避免边缘抗锯齿发灰
    box = [inset, inset, size - inset, size - inset]
    if circle:
        d.ellipse(box, fill=255)
    else:
        d.rounded_rectangle(box, radius=int(size * radius_ratio), fill=255)
    out = img.copy()
    out.putalpha(mask)
    return out


master = Image.open(SRC).convert("RGBA")
master = master.resize((MASTER, MASTER), Image.LANCZOS)
square = rounded(master)
circ = rounded(master, circle=True)

for dens, k in DENSITIES.items():
    d = os.path.join(RES, f"mipmap-{dens}")
    os.makedirs(d, exist_ok=True)
    side = int(48 * k)
    square.resize((side, side), Image.LANCZOS).save(f"{d}/ic_launcher.png")
    circ.resize((side, side), Image.LANCZOS).save(f"{d}/ic_launcher_round.png")
    print(f"{dens}: {side}px")

square.resize((512, 512), Image.LANCZOS).save("docs/icon.png")
print("预览：docs/icon.png")
