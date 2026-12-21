import math
import os
import random
from pathlib import Path

import cv2
import numpy as np
import qrcode
from PIL import Image, ImageDraw, ImageFilter, ImageFont

URL = "https://between-us-mt.pages.dev"
ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "deploy" / "qr"
COUPLE_ART = ROOT / "assets" / "characters" / "rendered" / "together_hug.png"


def in_finder(r: int, c: int, n: int) -> bool:
    return (
        (r < 7 and c < 7)
        or (r < 7 and c >= n - 7)
        or (r >= n - 7 and c < 7)
    )


def in_center_cutout(r: int, c: int, n: int, radius_ratio: float = 0.135) -> bool:
    center = (n - 1) / 2.0
    dist = math.hypot(r - center, c - center)
    return dist <= n * radius_ratio


def lerp_color(c1, c2, t: float):
    t = max(0.0, min(1.0, t))
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(len(c1)))


def make_diagonal_gradient(size: int, c_start, c_mid, c_end) -> Image.Image:
    y, x = np.mgrid[0:size, 0:size]
    t = (x + y) / float(max(1, 2 * (size - 1)))
    arr = np.zeros((size, size, 3), dtype=np.uint8)
    for ch in range(3):
        lo = c_start[ch] + (c_mid[ch] - c_start[ch]) * np.clip(t * 2.0, 0.0, 1.0)
        hi = c_mid[ch] + (c_end[ch] - c_mid[ch]) * np.clip((t - 0.5) * 2.0, 0.0, 1.0)
        arr[:, :, ch] = np.where(t <= 0.5, lo, hi).astype(np.uint8)
    return Image.fromarray(arr, mode="RGB")


def heart_points(cx: float, cy: float, scale: float, samples: int = 140):
    pts = []
    for i in range(samples):
        t = (2.0 * math.pi * i) / samples
        x = 16.0 * (math.sin(t) ** 3)
        y = -(
            13.0 * math.cos(t)
            - 5.0 * math.cos(2.0 * t)
            - 2.0 * math.cos(3.0 * t)
            - math.cos(4.0 * t)
        )
        pts.append((cx + x * scale, cy + y * scale))
    return pts


def sparkle_points(cx: float, cy: float, outer_r: float, inner_r: float):
    pts = []
    for i in range(8):
        angle = (math.pi / 4.0) * i - math.pi / 2.0
        r = outer_r if i % 2 == 0 else inner_r
        pts.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    return pts


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = (
        [
            r"C:\Windows\Fonts\segoeuib.ttf",
            r"C:\Windows\Fonts\arialbd.ttf",
        ]
        if bold
        else [
            r"C:\Windows\Fonts\segoeui.ttf",
            r"C:\Windows\Fonts\arial.ttf",
        ]
    )
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size=size)
    return ImageFont.load_default()


def build_qr_matrix():
    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_H,
        box_size=1,
        border=0,
    )
    qr.add_data(URL)
    qr.make(fit=True)
    return qr.get_matrix()


def generate_qr_png(matrix, out_path: Path, final_size: int = 1200, radius_ratio: float = 0.135):
    n = len(matrix)
    quiet = 4
    total_modules = n + quiet * 2
    canvas_size = 2400  # 2x supersampling
    cell = canvas_size / total_modules
    origin = quiet * cell

    base = Image.new("RGB", (canvas_size, canvas_size), (255, 255, 255))

    # Diagonal gradient mask for data modules
    mask = Image.new("L", (canvas_size, canvas_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    inset = -cell * 0.01
    radius = cell * 0.26

    for r in range(n):
        for c in range(n):
            if not matrix[r][c]:
                continue
            if in_finder(r, c, n) or in_center_cutout(r, c, n, radius_ratio):
                continue
            x0 = origin + c * cell + inset
            y0 = origin + r * cell + inset
            x1 = origin + (c + 1) * cell - inset
            y1 = origin + (r + 1) * cell - inset
            mask_draw.rounded_rectangle([x0, y0, x1, y1], radius=radius, fill=255)
            # Connect horizontally and vertically with adjacent dark modules for rock-solid scanning
            if c + 1 < n and matrix[r][c + 1] and not in_finder(r, c + 1, n) and not in_center_cutout(r, c + 1, n, radius_ratio):
                mask_draw.rectangle([origin + (c + 0.5) * cell, origin + r * cell, origin + (c + 1.5) * cell, origin + (r + 1) * cell], fill=255)
            if r + 1 < n and matrix[r + 1][c] and not in_finder(r + 1, c, n) and not in_center_cutout(r + 1, c, n, radius_ratio):
                mask_draw.rectangle([origin + c * cell, origin + (r + 0.5) * cell, origin + (c + 1) * cell, origin + (r + 1.5) * cell], fill=255)

    # Starry Twilight Navy -> Deep Indigo -> Deep Velvet Plum (high contrast on white)
    grad = make_diagonal_gradient(
        canvas_size,
        (8, 27, 84),     # #081B54
        (46, 30, 107),   # #2E1E6B
        (94, 29, 75),    # #5E1D4B
    )
    base.paste(grad, (0, 0), mask)

    draw = ImageDraw.Draw(base)

    # Bespoke rounded finder patterns preserving exact 7x7 / 5x5 / 3x3 geometry
    finder_origins = [(0, 0), (0, n - 7), (n - 7, 0)]
    for fr, fc in finder_origins:
        ox = origin + fc * cell
        oy = origin + fr * cell
        draw.rounded_rectangle(
            [ox, oy, ox + 7 * cell, oy + 7 * cell],
            radius=cell * 1.15,
            fill=(9, 30, 90),  # #091E5A
        )
        draw.rounded_rectangle(
            [ox + cell, oy + cell, ox + 6 * cell, oy + 6 * cell],
            radius=cell * 0.78,
            fill=(255, 255, 255),
        )
        draw.rounded_rectangle(
            [ox + 2 * cell, oy + 2 * cell, ox + 5 * cell, oy + 5 * cell],
            radius=cell * 0.58,
            fill=(90, 36, 100),  # #5A2464
        )

    # Center romantic emblem: white circular pad + delicate lavender-rose ring + gradient heart + gold sparkle
    cx = canvas_size / 2.0
    cy = canvas_size / 2.0
    pad_r = n * cell * (radius_ratio + 0.012)

    draw.ellipse([cx - pad_r, cy - pad_r, cx + pad_r, cy + pad_r], fill=(255, 255, 255))

    ring_r = pad_r * 0.87
    ring_w = max(6, int(cell * 0.14))
    draw.ellipse(
        [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
        outline=(214, 182, 240),  # soft lavender-rose ring
        width=ring_w,
    )

    # Gradient heart
    heart_scale = pad_r * 0.0365
    h_pts = heart_points(cx, cy + pad_r * 0.04, heart_scale)
    h_mask = Image.new("L", (canvas_size, canvas_size), 0)
    ImageDraw.Draw(h_mask).polygon(h_pts, fill=255)
    h_grad = make_diagonal_gradient(
        canvas_size,
        (167, 148, 240),  # #A794F0 lavender
        (232, 160, 184),  # #E8A0B8 velvet rose
        (207, 92, 140),   # #CF5C8C deep rose
    )
    base.paste(h_grad, (0, 0), h_mask)

    # Tiny golden 4-point sparkle near upper-right of the heart
    sp_pts = sparkle_points(
        cx + pad_r * 0.44,
        cy - pad_r * 0.36,
        outer_r=pad_r * 0.18,
        inner_r=pad_r * 0.055,
    )
    draw.polygon(sp_pts, fill=(255, 213, 132))  # #FFD584

    # Second tiny accent sparkle at bottom-left
    sp2_pts = sparkle_points(
        cx - pad_r * 0.46,
        cy + pad_r * 0.28,
        outer_r=pad_r * 0.095,
        inner_r=pad_r * 0.03,
    )
    draw.polygon(sp2_pts, fill=(215, 203, 251))  # #D7CBFB

    final = base.resize((final_size, final_size), Image.Resampling.LANCZOS)
    final.save(out_path, format="PNG", optimize=True)


def generate_qr_svg(matrix, out_path: Path, radius_ratio: float = 0.135):
    n = len(matrix)
    quiet = 4
    total = n + quiet * 2
    cell = 20.0
    size = total * cell
    origin = quiet * cell
    inset = -0.2
    dot_size = cell - inset * 2
    dot_rx = cell * 0.26

    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size:.0f} {size:.0f}" width="1024" height="1024">',
        "  <defs>",
        '    <linearGradient id="qrGrad" x1="0%" y1="0%" x2="100%" y2="100%">',
        '      <stop offset="0%" stop-color="#081B54"/>',
        '      <stop offset="50%" stop-color="#2E1E6B"/>',
        '      <stop offset="100%" stop-color="#5E1D4B"/>',
        "    </linearGradient>",
        '    <linearGradient id="heartGrad" x1="0%" y1="0%" x2="100%" y2="100%">',
        '      <stop offset="0%" stop-color="#B9A8F6"/>',
        '      <stop offset="55%" stop-color="#E8A0B8"/>',
        '      <stop offset="100%" stop-color="#CF5C8C"/>',
        "    </linearGradient>",
        '    <linearGradient id="ringGrad" x1="0%" y1="0%" x2="100%" y2="100%">',
        '      <stop offset="0%" stop-color="#C9B6F6"/>',
        '      <stop offset="100%" stop-color="#E8A0B8"/>',
        "    </linearGradient>",
        "  </defs>",
        f'  <rect width="{size:.0f}" height="{size:.0f}" rx="48" fill="#FFFFFF"/>',
        '  <g fill="url(#qrGrad)">',
    ]

    for r in range(n):
        for c in range(n):
            if not matrix[r][c]:
                continue
            if in_finder(r, c, n) or in_center_cutout(r, c, n, radius_ratio):
                continue
            x = origin + c * cell + inset
            y = origin + r * cell + inset
            parts.append(
                f'    <rect x="{x:.1f}" y="{y:.1f}" width="{dot_size:.1f}" height="{dot_size:.1f}" rx="{dot_rx:.1f}"/>'
            )
            if c + 1 < n and matrix[r][c + 1] and not in_finder(r, c + 1, n) and not in_center_cutout(r, c + 1, n, radius_ratio):
                parts.append(
                    f'    <rect x="{origin + (c + 0.5) * cell:.1f}" y="{origin + r * cell:.1f}" width="{cell:.1f}" height="{cell:.1f}"/>'
                )
            if r + 1 < n and matrix[r + 1][c] and not in_finder(r + 1, c, n) and not in_center_cutout(r + 1, c, n, radius_ratio):
                parts.append(
                    f'    <rect x="{origin + c * cell:.1f}" y="{origin + (r + 0.5) * cell:.1f}" width="{cell:.1f}" height="{cell:.1f}"/>'
                )
    parts.append("  </g>")

    # Finder eyes
    for fr, fc in [(0, 0), (0, n - 7), (n - 7, 0)]:
        ox = origin + fc * cell
        oy = origin + fr * cell
        parts.append(
            f'  <rect x="{ox:.1f}" y="{oy:.1f}" width="{7*cell:.1f}" height="{7*cell:.1f}" rx="{cell*1.15:.1f}" fill="#091E5A"/>'
        )
        parts.append(
            f'  <rect x="{ox+cell:.1f}" y="{oy+cell:.1f}" width="{5*cell:.1f}" height="{5*cell:.1f}" rx="{cell*0.78:.1f}" fill="#FFFFFF"/>'
        )
        parts.append(
            f'  <rect x="{ox+2*cell:.1f}" y="{oy+2*cell:.1f}" width="{3*cell:.1f}" height="{3*cell:.1f}" rx="{cell*0.58:.1f}" fill="#5A2464"/>'
        )

    # Center emblem
    cx = size / 2.0
    cy = size / 2.0
    pad_r = n * cell * (radius_ratio + 0.012)
    ring_r = pad_r * 0.87
    parts.append(f'  <circle cx="{cx:.1f}" cy="{cy:.1f}" r="{pad_r:.1f}" fill="#FFFFFF"/>')
    parts.append(
        f'  <circle cx="{cx:.1f}" cy="{cy:.1f}" r="{ring_r:.1f}" fill="none" stroke="url(#ringGrad)" stroke-width="{cell*0.16:.1f}"/>'
    )

    h_pts = heart_points(cx, cy + pad_r * 0.04, pad_r * 0.0365, samples=96)
    h_d = "M " + " L ".join(f"{x:.1f},{y:.1f}" for x, y in h_pts) + " Z"
    parts.append(f'  <path d="{h_d}" fill="url(#heartGrad)"/>')

    sp_pts = sparkle_points(cx + pad_r * 0.44, cy - pad_r * 0.36, pad_r * 0.18, pad_r * 0.055)
    sp_d = "M " + " L ".join(f"{x:.1f},{y:.1f}" for x, y in sp_pts) + " Z"
    parts.append(f'  <path d="{sp_d}" fill="#FFD584"/>')

    sp2_pts = sparkle_points(cx - pad_r * 0.46, cy + pad_r * 0.28, pad_r * 0.095, pad_r * 0.03)
    sp2_d = "M " + " L ".join(f"{x:.1f},{y:.1f}" for x, y in sp2_pts) + " Z"
    parts.append(f'  <path d="{sp2_d}" fill="#D7CBFB"/>')

    parts.append("</svg>")
    out_path.write_text("\n".join(parts) + "\n", encoding="utf-8")


def generate_qr_card(qr_png_path: Path, out_path: Path):
    w, h = 1080, 1440
    # Starry Twilight vertical gradient
    arr = np.zeros((h, w, 3), dtype=np.uint8)
    top = (6, 19, 56)      # #061338
    mid = (12, 35, 100)    # #0C2364
    bot = (38, 19, 69)     # #261345
    y = np.linspace(0.0, 1.0, h)[:, None]
    for ch in range(3):
        lo = top[ch] + (mid[ch] - top[ch]) * np.clip(y * 2.0, 0.0, 1.0)
        hi = mid[ch] + (bot[ch] - mid[ch]) * np.clip((y - 0.5) * 2.0, 0.0, 1.0)
        arr[:, :, ch] = np.where(y <= 0.5, lo, hi).astype(np.uint8)
    card = Image.fromarray(arr, mode="RGB").convert("RGBA")

    # Soft radial glows
    glow_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow_layer)
    gd.ellipse([80, -40, 700, 560], fill=(167, 148, 240, 78))
    gd.ellipse([440, 920, 1140, 1520], fill=(232, 160, 184, 68))
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(110))
    card = Image.alpha_composite(card, glow_layer)

    # Stars & tiny golden sparkles
    star_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(star_layer)
    rng = random.Random(2026)
    palette = [(255, 255, 255), (215, 203, 251), (245, 198, 214), (255, 213, 132)]
    for _ in range(95):
        sx = rng.randint(24, w - 24)
        sy = rng.randint(24, h - 24)
        sr = rng.uniform(1.1, 3.0)
        col = rng.choice(palette) + (rng.randint(110, 225),)
        sd.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=col)
    for (sx, sy, sr) in [(170, 165, 11), (910, 220, 13), (140, 1190, 9), (930, 1120, 11)]:
        sd.polygon(sparkle_points(sx, sy, sr, sr * 0.3), fill=(255, 213, 132, 220))
    card = Image.alpha_composite(card, star_layer)

    # Couple circular halo showcase
    halo_size = 232
    hx = (w - halo_size) // 2
    hy = 78
    halo_glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hgd = ImageDraw.Draw(halo_glow)
    hgd.ellipse([hx - 18, hy - 18, hx + halo_size + 18, hy + halo_size + 18], fill=(167, 148, 240, 110))
    halo_glow = halo_glow.filter(ImageFilter.GaussianBlur(28))
    card = Image.alpha_composite(card, halo_glow)

    draw = ImageDraw.Draw(card)
    draw.ellipse(
        [hx, hy, hx + halo_size, hy + halo_size],
        fill=(32, 30, 78, 220),
        outline=(232, 160, 184, 180),
        width=4,
    )

    if COUPLE_ART.exists():
        art = Image.open(COUPLE_ART).convert("RGBA")
        # Crop softly around the couple's upper torso & faces
        aw, ah = art.size
        crop_box = (int(aw * 0.08), int(ah * 0.04), int(aw * 0.92), int(ah * 0.88))
        art_crop = art.crop(crop_box).resize((halo_size - 8, halo_size - 8), Image.Resampling.LANCZOS)
        circ_mask = Image.new("L", (halo_size - 8, halo_size - 8), 0)
        ImageDraw.Draw(circ_mask).ellipse([0, 0, halo_size - 9, halo_size - 9], fill=255)
        card.paste(art_crop, (hx + 4, hy + 4), circ_mask)

    # Typography (English only since Pillow raqm is unavailable on this machine)
    title_font = load_font(68, bold=True)
    sub_font = load_font(30, bold=False)
    url_font = load_font(29, bold=True)
    hint_font = load_font(25, bold=False)

    title_text = "Between Us"
    tw = draw.textbbox((0, 0), title_text, font=title_font)[2]
    draw.text(((w - tw) / 2, 336), title_text, font=title_font, fill=(245, 243, 255, 255))

    sub_text = "Our private space, always one scan away"
    sw = draw.textbbox((0, 0), sub_text, font=sub_font)[2]
    draw.text(((w - sw) / 2, 424), sub_text, font=sub_font, fill=(213, 209, 236, 235))

    # Crisp white rounded QR container with subtle outer shadow glow
    qr_box_size = 740
    qx = (w - qr_box_size) // 2
    qy = 500

    qr_shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    qsd = ImageDraw.Draw(qr_shadow)
    qsd.rounded_rectangle(
        [qx - 8, qy + 6, qx + qr_box_size + 8, qy + qr_box_size + 22],
        radius=52,
        fill=(6, 10, 32, 165),
    )
    qr_shadow = qr_shadow.filter(ImageFilter.GaussianBlur(28))
    card = Image.alpha_composite(card, qr_shadow)

    draw = ImageDraw.Draw(card)
    draw.rounded_rectangle(
        [qx, qy, qx + qr_box_size, qy + qr_box_size],
        radius=44,
        fill=(255, 255, 255, 255),
    )

    qr_img = Image.open(qr_png_path).convert("RGBA")
    inner_qr_size = 690
    qr_resized = qr_img.resize((inner_qr_size, inner_qr_size), Image.Resampling.LANCZOS)
    pad = (qr_box_size - inner_qr_size) // 2
    card.paste(qr_resized, (qx + pad, qy + pad), qr_resized)

    # Footer frosted pill with URL
    pill_w, pill_h = 468, 66
    px = (w - pill_w) // 2
    py = 1282
    draw.rounded_rectangle(
        [px, py, px + pill_w, py + pill_h],
        radius=33,
        fill=(19, 33, 78, 195),
        outline=(215, 203, 251, 110),
        width=2,
    )
    url_text = "between-us-mt.pages.dev"
    uw = draw.textbbox((0, 0), url_text, font=url_font)[2]
    draw.text(((w - uw) / 2, py + 15), url_text, font=url_font, fill=(245, 243, 255, 255))

    hint_text = "Scan with your phone camera to open"
    hw = draw.textbbox((0, 0), hint_text, font=hint_font)[2]
    draw.text(((w - hw) / 2, 1368), hint_text, font=hint_font, fill=(213, 209, 236, 205))

    card.convert("RGB").save(out_path, format="PNG", optimize=True)


def verify_decode(path: Path) -> str:
    img = cv2.imread(str(path))
    detector = cv2.QRCodeDetector()
    data, _, _ = detector.detectAndDecode(img)
    return data


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    matrix = build_qr_matrix()

    qr_png = OUT_DIR / "between-us-qr.png"
    qr_svg = OUT_DIR / "between-us-qr.svg"
    qr_card = OUT_DIR / "between-us-qr-card.png"

    for ratio in (0.135, 0.125, 0.115):
        generate_qr_png(matrix, qr_png, final_size=1200, radius_ratio=ratio)
        generate_qr_svg(matrix, qr_svg, radius_ratio=ratio)
        generate_qr_card(qr_png, qr_card)

        d_qr = verify_decode(qr_png)
        d_card = verify_decode(qr_card)
        print(f"ratio={ratio:.3f} | qr.png='{d_qr}' | qr-card.png='{d_card}'")
        if d_qr == URL and d_card == URL:
            print("SUCCESS: Both PNGs decoded cleanly to", URL)
            return

    raise RuntimeError("Failed to verify QR decode on generated PNGs.")


if __name__ == "__main__":
    main()
