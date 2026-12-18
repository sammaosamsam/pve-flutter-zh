#!/usr/bin/env python3
# 生成中性化的应用图标（不含上游标识）：
#   深青底 + 白色「中」字形符号（几何绘制，不依赖字体）
# 输出：各密度 ic_launcher / ic_launcher_round / ic_launcher_foreground
from PIL import Image, ImageDraw
import os

RES = "android/app/src/main/res"
BG_TOP = (18, 60, 78)
BG_BOTTOM = (8, 25, 32)
FG = (245, 251, 253, 255)
ACCENT = (70, 224, 200, 255)

MASTER = 2048          # 主画布
DP = MASTER / 108.0    # 1dp 的像素数（自适应图标 108x108dp）


def glyph_mask(size, box_w_dp, box_h_dp, bar_over_dp, stroke_dp):
    """画「中」：圆角方框 + 贯通竖笔"""
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    cx = cy = size / 2
    w = box_w_dp * DP
    h = box_h_dp * DP
    s = stroke_dp * DP
    r = h * 0.22
    outer = [cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2]
    inner = [outer[0] + s, outer[1] + s, outer[2] - s, outer[3] - s]
    d.rounded_rectangle(outer, radius=r, fill=255)
    d.rounded_rectangle(inner, radius=max(r - s, 2), fill=0)
    bar_h = h + 2 * bar_over_dp * DP
    d.rounded_rectangle(
        [cx - s / 2, cy - bar_h / 2, cx + s / 2, cy + bar_h / 2],
        radius=s / 2, fill=255)
    return m


def gradient(size):
    img = Image.new("RGB", (1, size))
    px = img.load()
    for y in range(size):
        t = y / (size - 1)
        px[0, y] = tuple(int(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3))
    return img.resize((size, size), Image.BILINEAR)


def build_foreground(size):
    """透明底、仅字形；字形控制在安全区（直径 66dp）内"""
    m = glyph_mask(size, 26.0, 19.0, 3.4, 3.0)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    solid = Image.new("RGBA", (size, size), FG)
    out.paste(solid, (0, 0), m)
    return out


def build_legacy(size, circular=False):
    pad = int(size * 0.10)
    base = gradient(size).convert("RGBA")
    m = glyph_mask(size, 26.0, 19.0, 3.4, 3.0)
    # 角标上的字形略小，留白更舒服
    scale = 0.80
    small = m.resize((int(size * scale), int(size * scale)), Image.LANCZOS)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    off = (size - small.size[0]) // 2
    layer.paste(Image.new("RGBA", small.size, FG), (off, off), small)
    base.alpha_composite(layer)
    mask = Image.new("L", (size, size), 0)
    dm = ImageDraw.Draw(mask)
    if circular:
        dm.ellipse([pad, pad, size - pad, size - pad], fill=255)
    else:
        dm.rounded_rectangle([pad, pad, size - pad, size - pad],
                             radius=int(size * 0.20), fill=255)
    base.putalpha(mask)
    return base


DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

for dens, k in DENSITIES.items():
    d = os.path.join(RES, f"mipmap-{dens}")
    os.makedirs(d, exist_ok=True)
    side = int(48 * k)
    build_legacy(MASTER).resize((side, side), Image.LANCZOS).save(f"{d}/ic_launcher.png")
    build_legacy(MASTER, circular=True).resize((side, side), Image.LANCZOS).save(f"{d}/ic_launcher_round.png")
    fg_side = int(108 * k)
    build_foreground(MASTER).resize((fg_side, fg_side), Image.LANCZOS).save(f"{d}/ic_launcher_foreground.png")
    print(f"{dens}: legacy {side}px, foreground {fg_side}px")

# 预览图（1024，供仓库文档使用）
build_legacy(MASTER).resize((512, 512), Image.LANCZOS).save("app_icon_preview.png")
print("预览已生成 app_icon_preview.png")
