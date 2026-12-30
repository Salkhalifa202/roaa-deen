"""جدول الكلمات: كل خانة على صفحة المصحف ← نوعها ومكانها.

الخانة إما كلمة قرآن، أو مدالية رقم آية، أو زخرفة. القاعدة اللي اتأكدت على
٦٠٣ من ٦٠٤ صفحة:

    عدد خانات الصفحة = (كلمات الآيات − ٤ لكل بسملة في أول سورة) + ١ لكل آية

والزيادة واحدة لكل آية هي مدالية رقمها. فبنسير على الخانات بالترتيب: كلمات
الآية، وبعدهم خانة واحدة مدالية. أي خانة زيادة في أول صفحة بتبقى زخرفة.
"""
import json

# نصوص تنزيل بتحط البسملة في أول آية من كل سورة (ماعدا الفاتحة والتوبة).
BASMALAH_WORDS = 4

# كلمات نص تنزيل بتتقسم بمسافة، والطبعة بتكتبها وصلة واحدة (جلايف واحد).
# (سورة، آية): عدد الكلمات اللي بتنزل لكلمة واحدة على الصفحة.
JOINED_IN_PRINT = {
    (37, 130): 1,   # «إِلْ يَاسِينَ» في تنزيل = «إِلْيَاسِين» في الطبعة
}


def text_words(uthmani_path):
    txt = {}
    with open(uthmani_path, encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n')
            if not line or line.startswith('#'):
                continue
            parts = line.split('|')
            if len(parts) < 3:
                continue
            txt[(int(parts[0]), int(parts[1]))] = '|'.join(parts[2:])
    return txt


def ayah_word_list(txt, surah, ayah):
    words = txt.get((surah, ayah), '').split()
    if ayah == 1 and surah not in (1, 9) and len(words) >= BASMALAH_WORDS:
        words = words[BASMALAH_WORDS:]
    join = JOINED_IN_PRINT.get((surah, ayah))
    if join:
        words = words[:len(words) - join]
    return words


def page_slots(lines):
    """كل خانات الآيات على الصفحة بالترتيب، ومعاها نوعها."""
    out = []
    for line in lines:
        if line['line_type'] != 'ayah':
            continue
        toks = line['content'].split(' ')
        out.append((line, toks))
    return out


def map_page(page, txt, ayahs_on_page):
    """بيرجّع قائمة (نوع، سورة، آية، رقم الكلمة أو None، السطر، ترتيب الخانة)."""
    slots = page_slots(page['lines'])
    flat = []
    for line, toks in slots:
        for i, tok in enumerate(toks):
            flat.append((line, i, tok))
    expected = []
    for (surah, ayah) in ayahs_on_page:
        for wi, _w in enumerate(ayah_word_list(txt, surah, ayah)):
            expected.append(('word', surah, ayah, wi + 1))
        expected.append(('ayah_marker', surah, ayah, None))
    rows = []
    if len(flat) != len(expected):
        return None, (len(flat), len(expected))
    for (line, i, tok), (kind, surah, ayah, wi) in zip(flat, expected):
        rows.append({
            'kind': kind,
            'surah': surah,
            'ayah': ayah,
            'word': wi,
            'line': line['line_number'],
            'index': i,
            'glyph': tok,
        })
    return rows, None
