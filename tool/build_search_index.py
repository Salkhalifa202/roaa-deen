"""يبني فهرس بحث مشتق من النص القرآني — من غير ما يلمس النص المخزّن.

النص في assets/quran/uthmani.txt بيفضل زي ما نزل من مشروع تنزيل بالبايت
(الرخصة بتسمح بالنسخ الحرفي بس). أي تطبيع للبحث بيتم هنا، والناتج ملف مشتق
منفصل: assets/quran/search_index.json — مش جزء من النص ومش بيعدّله،
ومش بيتحفظ في git (بيتبني في CI قبل البناء).

التشغيل:  python3 tool/build_search_index.py
"""
import json
import os
import re
import unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'assets', 'quran', 'uthmani.txt')
OUT = os.path.join(ROOT, 'assets', 'quran', 'search_index.json')

# علامات التشكيل والرموز الوقفية: تُزال من نسخة البحث فقط
MARKS = re.compile(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF]')
TATWEEL = '\u0640'


def normalise(text: str) -> str:
    text = unicodedata.normalize('NFKC', text)
    text = text.replace(TATWEEL, '')
    text = MARKS.sub('', text)
    text = text.replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا')
    text = text.replace('ى', 'ي').replace('ة', 'ه')
    return re.sub(r'\s+', ' ', text).strip()


def main() -> None:
    index = []
    with open(SRC, encoding='utf-8') as handle:
        for line in handle:
            if not line or line.startswith('#'):
                continue
            parts = line.split('|', 2)
            if len(parts) != 3:
                continue
            surah, ayah, text = parts
            index.append({
                's': int(surah),
                'a': int(ayah),
                'n': normalise(text),
            })
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8') as handle:
        json.dump({'derived_from': 'assets/quran/uthmani.txt',
                   'note': 'نسخة بحث مطبّعة — النص المخزّن لم يُعدّل',
                   'ayat': index}, handle, ensure_ascii=False)
    print(f'wrote {OUT} with {len(index)} ayat')


if __name__ == '__main__':
    main()
