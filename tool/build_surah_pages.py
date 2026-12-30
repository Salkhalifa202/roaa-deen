#!/usr/bin/env python3
"""يشتقّ صفحة بداية كل سورة من ملف تخطيط المصحف، ويكتب خريطة Dart.

المصدر الوحيد هو assets/quran/mushaf_layout.json: سطر نوعه «surah_name»
بيحمل رقم السورة (s) ورقم صفحته (p). مش رقم من الذاكرة ولا من مجموعة
بيانات خارجية، والاختبار test/surah_index_test.dart بيعيد الاشتقاق
ويقارن، فأي خريطة مكتوبة بالإيد بتفشل.

    python3 tool/build_surah_pages.py
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
LAYOUT = ROOT / 'assets' / 'quran' / 'mushaf_layout.json'
TARGET = ROOT / 'lib' / 'features' / 'quran' / 'surah_index.dart'
START = '// --- بداية الخريطة المولّدة ---'
END = '// --- نهاية الخريطة المولّدة ---'


def pages():
    data = json.loads(LAYOUT.read_text(encoding='utf-8'))
    found = {}
    for page in data['pages']:
        for line in page['l']:
            if isinstance(line, dict) and line.get('t') == 'surah_name':
                number = line.get('s')
                if number and number not in found:
                    found[number] = page['p']
    missing = [n for n in range(1, 115) if n not in found]
    if missing:
        raise SystemExit(f'سور بلا صفحة في التخطيط: {missing}')
    return found


def block(found):
    lines = [START, 'const Map<int, int> surahStartPages = <int, int>{']
    row = []
    for n in range(1, 115):
        row.append(f'{n}: {found[n]}')
        if len(row) == 8:
            lines.append('  ' + ', '.join(row) + ',')
            row = []
    if row:
        lines.append('  ' + ', '.join(row) + ',')
    lines.append('};')
    lines.append(END)
    return '\n'.join(lines)


def main():
    found = pages()
    text = TARGET.read_text(encoding='utf-8')
    head, rest = text.split(START, 1)
    _, tail = rest.split(END, 1)
    TARGET.write_text(head + block(found) + tail, encoding='utf-8')
    print(f'wrote {TARGET.relative_to(ROOT)} with {len(found)} surahs')


if __name__ == '__main__':
    main()
