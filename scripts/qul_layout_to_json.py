#!/usr/bin/env python3
"""بناء ملف تخطيط المصحف من تخطيط QUL + نص المصحف.

المدخلات:
  --layout  قاعدة QUL (جدول pages: صفحة/سطر/نوع/توسيط/أول وآخر رقم كلمة)
  --text    نص المصحف بصيغة تنزيل (assets/quran/uthmani.txt: sura|aya|text)
  --out     ملف الخروج (assets/quran/mushaf_layout.json)
  --nav     اختياري: assets/quran/navigation.json للتحقق من بدايات الصفحات
  --check   فقط تحقق، بلا كتابة ملف

الفكرة: التخطيط بيشير لأرقام كلمات متسلسلة بترتيب المصحف. النص عندنا من
تنزيل (بايت ببايت، ما يتغيّرش). بنعدّ كلمات كل آية بالترتيب، فكل رقم كلمة
بيتقابل مع كلمة من نص تنزيل. بعدها بنقابل بدايات الصفحات الناتجة مع فهرس
التنقّل — لو كل الصفحات اتفقت، التقابل سليم.

ما بيتغيّرش حرف من النص: بنقرا ونرتّب ونعدّ، مش بنصلّح ولا نطبّع.
"""

import argparse
import json
import re
import sqlite3
import sys


def load_tanzil(path):
    """[(surah, ayah, [words])] من ملف تنزيل."""
    verses = []
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            parts = line.split("|")
            if len(parts) < 3:
                continue
            surah, ayah = int(parts[0]), int(parts[1])
            text = "|".join(parts[2:])
            words = [word for word in text.split(" ") if word]
            verses.append((surah, ayah, words))
    verses.sort(key=lambda item: (item[0], item[1]))
    return verses


def flat_words(verses):
    """قايمة مسطّحة: [(surah, ayah, position, word)] بترتيب المصحف."""
    out = []
    for surah, ayah, words in verses:
        for index, word in enumerate(words, start=1):
            out.append((surah, ayah, index, word))
    return out


def load_qul_words(path):
    """كلمات QUL بمفاتيح `id`: {id: (surah, ayah, text)}."""
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
    words = {}
    for entry in data.values():
        try:
            word_id = int(entry["id"])
            surah = int(entry["surah"])
            ayah = int(entry["ayah"])
        except (KeyError, TypeError, ValueError):
            continue
        words[word_id] = (surah, ayah, (entry.get("text") or "").strip())
    return words


def build_from_ids(rows, words):
    """بناء الصفحات من أرقام كلمات QUL مباشرة (أدق من العدّ التراكمي)."""
    pages = {}
    page_first_verse = {}
    missing = 0
    for page, line, line_type, centered, first, last, surah_no in rows:
        if page is None or line is None:
            continue
        entry = pages.setdefault(int(page), {"page": int(page), "lines": []})
        if line_type in ("surah_name", "basmallah"):
            # نوع السطر ورقم السورة بيتحفظوا: الترويسة والبسملة لازم يترسموا
            # في مكانهم جوه الصفحة، مش على أول صفحة من السورة.
            entry["lines"].append({
                "centered": True,
                "type": line_type,
                "surah": int(surah_no) if surah_no not in (None, "") else None,
                "words": [],
            })
            continue
        try:
            start, end = int(first), int(last)
        except (TypeError, ValueError):
            continue
        line_words = []
        carried_ayah = None
        for word_id in range(start, end + 1):
            item = words.get(word_id)
            if item is None:
                missing += 1
                continue
            surah, ayah, raw_text = item
            text = clean_word(raw_text)
            next_item = words.get(word_id + 1)
            is_end = next_item is None or next_item[0] != surah or next_item[1] != ayah
            if int(page) not in page_first_verse:
                page_first_verse[int(page)] = (surah, ayah)
            if not text:
                # كلمة كانت علامة نهاية آية (۝) وبقت فاضية: رقم الآية بيتنقل
                # للكلمة اللي قبلها، ولو السطر لسه فاضي بيتأجّل للسطر اللي قبله
                # في نفس الصفحة — وإلا الآية تضيع من التخطيط.
                if is_end:
                    if line_words:
                        line_words[-1]["a"] = ayah
                    else:
                        carried_ayah = ayah
                missing += 1
                continue
            word = {"t": text}
            if is_end:
                word["a"] = ayah
            line_words.append(word)
        if carried_ayah is not None and entry["lines"]:
            previous = entry["lines"][-1]["words"]
            if previous:
                previous[-1]["a"] = carried_ayah
            carried_ayah = None
        if line_words:
            entry["lines"].append({"centered": int(centered or 0) == 1, "words": line_words})
    compact = []
    for key in sorted(pages):
        page = pages[key]
        lines = []
        for line in page["lines"]:
            words = []
            for word in line["words"]:
                if "a" in word:
                    words.append([word["t"], word["a"]])
                else:
                    words.append(word["t"])
            if line.get("type"):
                compact_line = {"c": 1, "t": line["type"], "w": words}
                if line.get("surah"):
                    compact_line["s"] = line["surah"]
                lines.append(compact_line)
            else:
                lines.append({"c": 1, "w": words} if line.get("centered") else words)
        compact.append({"p": key, "l": lines})
    payload = {
        "source": "QUL mushaf layout (CC BY 4.0) + Digital Khatt V2 word-by-word script (CC BY 4.0)",
        "licence": "CC BY 4.0 (qul.tarteel.ai)",
        "lines_per_page": 15,
        "page_count": len(pages),
        "pages": compact,
    }
    return payload, page_first_verse, missing


# علامة نهاية الآية في نص QUL: ۝ متبوعة بأرقام عربية-هندية. بنشيلها لأن
# القارئ بيرسم فاصلة الآية بنفسه، ولو سيبناها تطلع مرتين.
_AYAH_MARK = re.compile("[\u06dd][\u0660-\u0669]*")


def clean_word(text):
    return _AYAH_MARK.sub("", text).strip()


def load_lines(path):
    connection = sqlite3.connect(path)
    rows = connection.execute(
        "select page_number, line_number, line_type, is_centered,"
        " first_word_id, last_word_id, surah_number from pages"
        " order by page_number, line_number"
    ).fetchall()
    connection.close()
    return rows


def build(rows, words):
    pages = {}
    page_first_verse = {}
    out_of_range = 0
    for page, line, line_type, centered, first, last, surah_no in rows:
        if page is None or line is None:
            continue
        entry = pages.setdefault(int(page), {"page": int(page), "lines": []})
        if line_type in ("surah_name", "basmallah"):
            entry["lines"].append({
                "centered": True,
                "type": line_type,
                "surah": int(surah_no) if surah_no not in (None, "") else None,
                "words": [],
            })
            continue
        try:
            start, end = int(first), int(last)
        except (TypeError, ValueError):
            continue
        line_words = []
        for index in range(start, end + 1):
            if index < 1 or index > len(words):
                out_of_range += 1
                continue
            surah, ayah, _position, text = words[index - 1]
            text = clean_word(text)
            is_end = index >= len(words) or words[index][0] != surah or words[index][1] != ayah
            word = {"t": text}
            if is_end:
                word["a"] = ayah
            line_words.append(word)
            if int(page) not in page_first_verse:
                page_first_verse[int(page)] = (surah, ayah)
        if line_words:
            entry["lines"].append(
                {"centered": int(centered or 0) == 1, "words": line_words}
            )
    payload = {
        "source": "QUL mushaf layout (CC BY 4.0) + Tanzil Uthmani text",
        "licence": "CC BY 4.0 (qul.tarteel.ai); Quran text: Tanzil (CC BY 3.0)",
        "lines_per_page": 15,
        "page_count": len(pages),
        "pages": [pages[key] for key in sorted(pages)],
    }
    return payload, page_first_verse, out_of_range


def check(payload, page_first_verse, nav_path):
    with open(nav_path, encoding="utf-8") as handle:
        nav = json.load(handle)
    starts = nav.get("page_starts", {})
    keys = sorted(starts, key=lambda key: int(key))
    sample = [keys[0], keys[1], keys[-1]]
    if len(keys) > 6:
        sample += [keys[len(keys) // 3], keys[2 * len(keys) // 3]]
    failures = 0
    for key in sample:
        expected = (starts[key]["surah"], starts[key]["ayah"])
        got = page_first_verse.get(int(key))
        status = "OK" if got == expected else "MISMATCH"
        if status != "OK":
            failures += 1
        print(f"page {key}: expected {expected[0]}:{expected[1]} got {got} {status}")
    return failures


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--layout", required=True)
    parser.add_argument("--text")
    parser.add_argument("--words")
    parser.add_argument("--out")
    parser.add_argument("--nav")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    rows = load_lines(args.layout)
    if args.words:
        qul_words = load_qul_words(args.words)
        payload, first_verse, out_of_range = build_from_ids(rows, qul_words)
        print(f"qul words: {len(qul_words)}")
    else:
        verses = load_tanzil(args.text)
        words = flat_words(verses)
        payload, first_verse, out_of_range = build(rows, words)
        print(f"verses: {len(verses)}")
        print(f"words: {len(words)}")
    print(f"pages: {len(payload['pages'])}")
    print(f"lines: {sum(len(page['l']) for page in payload['pages'])}")
    print(f"word ids out of range: {out_of_range}")

    failures = 0
    if args.nav:
        failures = check(payload, first_verse, args.nav)

    if args.out and not args.check:
        with open(args.out, "w", encoding="utf-8") as handle:
            json.dump(payload, handle, ensure_ascii=False, separators=(",", ":"))
        print(f"written: {args.out}")

    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
