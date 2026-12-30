#!/usr/bin/env python3
"""قصّ جزء من صورة شاشة وتكبيره للمراجعة العينية.

    python3 scripts/crop_for_review.py shot.png out.png --top 0.2 --bottom 0.35 --scale 3

النِّسب من ارتفاع/عرض الصورة الأصلية، والتكبير بيعيد التجميع بجودة عالية
عشان التشكيل والحروف تتشاف حقيقية مش بالتقدير.
"""
import argparse
from PIL import Image


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("src")
    parser.add_argument("out")
    parser.add_argument("--top", type=float, default=0.0)
    parser.add_argument("--bottom", type=float, default=1.0)
    parser.add_argument("--left", type=float, default=0.0)
    parser.add_argument("--right", type=float, default=1.0)
    parser.add_argument("--scale", type=int, default=3)
    args = parser.parse_args()

    image = Image.open(args.src).convert("RGB")
    width, height = image.size
    box = (
        int(args.left * width),
        int(args.top * height),
        int(args.right * width),
        int(args.bottom * height),
    )
    crop = image.crop(box)
    crop = crop.resize(
        (crop.width * args.scale, crop.height * args.scale),
        Image.LANCZOS,
    )
    crop.save(args.out)
    print(f"{args.out} {crop.width}x{crop.height}")


if __name__ == "__main__":
    main()
