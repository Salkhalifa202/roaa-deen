#!/usr/bin/env python3
"""يبني صفحة مصحف كاملة من أصول طبعة ١٤٤١ المرخّصة.

الصفحة = ورق كريمي + إطار طبعة ١٤٤١ نفسه + طبقة حروف V4 (١٥٣٠×٢١٨٨) + شريط السورة.

الهندسة من `quran-assets/assets/page-frames/hafs-kfqc-1441/meta.json`:
  viewBox 0 0 65.0839 100 (نسبة ٠٫٦٥٠٨)، خانة النص 4.1258 4.3424 56.8324 91.3151
  → على ١٠٨٠×١٦٦٠: يسار ٦٩، فوق ٧٣، عرض ٩٤٢، ارتفاع ١٥١٤ (مقيسة من الـSVG نفسه).

الاستخدام:  python3 tools/compose_page.py 350 out.png
"""
import sys
from PIL import Image

PAGE_W, PAGE_H = 1080, 1660
SLOT = (69, 73, 942, 1514)          # x, y, w, h
PAPER = (247, 239, 216, 255)


def compose(page: int, letters_path: str, frame_path: str, band_path: str, out: str) -> None:
    letters = Image.open(letters_path).convert('RGBA')
    frame = Image.open(frame_path).convert('RGBA')
    band = Image.open(band_path).convert('RGBA')

    x, y, w, h = SLOT
    letters = letters.resize((w, round(letters.height * w / letters.width)), Image.LANCZOS)

    canvas = Image.new('RGBA', (PAGE_W, PAGE_H), PAPER)
    canvas.alpha_composite(letters, (x, y))

    bw = round(w * 0.98)
    bh = round(band.height * bw / band.width)
    canvas.alpha_composite(band.resize((bw, bh), Image.LANCZOS), ((PAGE_W - bw) // 2, y + 6))

    canvas.alpha_composite(frame, (0, 0))
    canvas.convert('RGB').save(out)
    print(f'page {page} → {out} ({PAGE_W}×{PAGE_H}, letters {letters.size})')


if __name__ == '__main__':
    page = int(sys.argv[1]) if len(sys.argv) > 1 else 350
    out = sys.argv[2] if len(sys.argv) > 2 else f'/tmp/page_{page}.png'
    compose(
        page,
        f'assets/quran-pages-kf/p{page:03d}.png',
        'assets/quran/frame/frame_1441_1080x1660.png',
        'assets/quran/surah_bands/band_emerald.png',
        out,
    )
