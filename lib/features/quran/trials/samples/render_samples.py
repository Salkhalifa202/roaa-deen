#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Trial sheets for the calm mushaf page — page 350, 1080x2160.

Every sample is drawn from the app's own data, nothing invented:
  * body text: assets/quran/mushaf_layout.json (QUL layout, page 350 words)
  * tajweed:   assets/quran/tajweed.txt + the rule palette in
               lib/features/quran/tajweed.dart
  * page meta: assets/data/mushaf_pages_meta.json (juz 18, hizb 35, rub 4)
  * fonts:     assets/fonts (AmiriQuran, SurahName = QUL surah-name glyphs,
               Cairo, ReemKufi)
Output: /workspace/out/*.png
"""
import base64, json, math, os, re, subprocess, sys

ROOT = '/workspace/roaa'
OUT = '/workspace/out'
BUILD = '/workspace/build'
PAGE, SURAH = 350, 24
JUZ_AR = 'الثامن عشر'
AR = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')
def ar(n): return str(n).translate(AR)

def b64(p):
    return base64.b64encode(open(os.path.join(ROOT, p), 'rb').read()).decode()

# ------------------------------------------------------------------ data
layout = json.load(open(os.path.join(ROOT, 'assets/quran/mushaf_layout.json')))
page = next(p for p in layout['pages'] if p['p'] == PAGE)
meta = json.load(open(os.path.join(ROOT, 'assets/data/mushaf_pages_meta.json')))['pages'][str(PAGE)]
JUZ, HIZB, RUB = meta['juz'], meta['hizb'], meta['rub']
SURAH_NAME = meta['names'][0]

uthmani, tjm = {}, {}
for line in open(os.path.join(ROOT, 'assets/quran/uthmani.txt'), encoding='utf-8'):
    if line.startswith('#') or not line.strip(): continue
    s, a, t = line.rstrip('\n').split('|', 2); uthmani[(int(s), int(a))] = t
for line in open(os.path.join(ROOT, 'assets/quran/tajweed.txt'), encoding='utf-8'):
    if line.startswith('#') or not line.strip(): continue
    s, a, t = line.rstrip('\n').split('|', 2); tjm[(int(s), int(a))] = t

TAG = re.compile(r'<(/?)([a-zA-Z]+)([^>]*)>')
def parse_tajweed(markup):
    out, cur, skip, i = [], None, 0, 0
    for m in TAG.finditer(markup):
        plain = markup[i:m.start()]
        if plain and skip == 0: out.append((plain, cur))
        i = m.end()
        closing, name, attrs = m.group(1) == '/', m.group(2).lower(), m.group(3) or ''
        if name == 'span':
            skip = max(0, skip - 1) if closing else skip + 1; continue
        if name != 'tajweed': continue
        if closing: cur = None
        else:
            c = re.search(r'class=["\s]*([\w_]+)', attrs); cur = c.group(1) if c else None
    tail = markup[i:]
    if tail and skip == 0: out.append((tail, cur))
    return out

DIAC = re.compile('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u08F0-\u08FF\u0653-\u0655]')
CANON = {'\u0623':'\u0627','\u0625':'\u0627','\u0622':'\u0627','\u0671':'\u0627',
         '\u0626':'\u064A','\u0624':'\u0648','\u0649':'\u064A'}
def base_seq(s): return [(i, CANON.get(c, c)) for i, c in enumerate(s) if not DIAC.match(c)]

ayahs, cur = [], []
for line in page['l']:
    if isinstance(line, dict): continue
    for w in line:
        if isinstance(w, list): cur.append((w[0], w[1])); ayahs.append(cur); cur = []
        else: cur.append((w, None))
if cur: ayahs.append(cur)

taj_words = []          # per ayah -> per word -> [(char, rule)]
for idx, awords in enumerate(ayahs, start=1):
    num = next((n for _, n in awords if n), idx)
    runs = parse_tajweed(tjm.get((SURAH, num), ''))
    tw, buf = [], []
    for chunk, rule in runs:
        for j, part in enumerate(chunk.split(' ')):
            if j: tw.append(buf); buf = []
            if part: buf.extend((c, rule) for c in part)
    if buf: tw.append(buf)
    uw = uthmani[(SURAH, num)].split()
    if num == 1: uw = uw[4:]                    # Tanzil keeps the basmala in 1:1
    out = []
    for li, (lw, _n) in enumerate(awords):
        uchars = tw[li] if li < len(tw) else []
        ok = False
        if li < len(uw) and uchars:
            lseq, useq = base_seq(lw), base_seq(uw[li])
            if len(lseq) == len(useq) and all(a[1] == b[1] for a, b in zip(lseq, useq)) \
               and useq[-1][0] < len(uchars):
                rule_of = {lseq[k][0]: uchars[useq[k][0]][1] for k in range(len(lseq))}
                chars, last = [], None
                for ci, c in enumerate(lw):
                    if ci in rule_of: last = rule_of[ci]
                    chars.append((c, last))
                out.append(chars); ok = True
        if not ok:
            counts = {}
            for _c, r in uchars:
                if r: counts[r] = counts.get(r, 0) + 1
            dom = max(counts, key=counts.get) if counts else None
            out.append([(c, dom) for c in lw])
    taj_words.append(out)

# ------------------------------------------------------------------ palette
NIGHT_RULE = {
    'ham_wasl': '#6E6E6E', 'laam_shamsiyah': '#828282', 'slnt': '#9A9A9A',
    'ghunnah': '#F0B64A', 'idgham_ghunnah': '#63D07C', 'idgham_wo_ghunnah': '#35C3B2',
    'idgham_shafawi': '#4AD8C8', 'idgham_mutajanisayn': '#BE9E8C',
    'idgham_mutaqaribayn': '#CBAD9F', 'ikhafa': '#F08A3C', 'ikhafa_shafawi': '#F58C8C',
    'iqlab': '#CE7BE8', 'qalaqah': '#56AEF7', 'madda_normal': '#E2C46B',
    'madda_permissible': '#E6BA50', 'madda_obligatory': '#DBA83B', 'madda_necessary': '#E86A6A',
}
DAY_RULE = {
    'ham_wasl': '#8D8D8D', 'laam_shamsiyah': '#A6A6A6', 'slnt': '#BDBDBD',
    'ghunnah': '#D08C15', 'idgham_ghunnah': '#2E8B3E', 'idgham_wo_ghunnah': '#00796B',
    'idgham_shafawi': '#00897B', 'idgham_mutajanisayn': '#7A5C52',
    'idgham_mutaqaribayn': '#8D6E63', 'ikhafa': '#C25A12', 'ikhafa_shafawi': '#D9585A',
    'iqlab': '#8E24AA', 'qalaqah': '#1565C0', 'madda_normal': '#A8842A',
    'madda_permissible': '#B8912C', 'madda_obligatory': '#9A6F0A', 'madda_necessary': '#8B0000',
}
LEGEND = [('ghunnah', 'غُنّة'), ('idgham_ghunnah', 'إدغام بغُنّة'),
          ('idgham_wo_ghunnah', 'إدغام بغير غُنّة'), ('idgham_shafawi', 'إدغام شفوي'),
          ('idgham_mutajanisayn', 'إدغام متجانسين'), ('idgham_mutaqaribayn', 'إدغام متقاربين'),
          ('ikhafa', 'إخفاء'), ('ikhafa_shafawi', 'إخفاء شفوي'), ('iqlab', 'إقلاب'),
          ('qalaqah', 'قلقلة'), ('madda_normal', 'مدّ طبيعي'),
          ('madda_permissible', 'مدّ جائز منفصل'), ('madda_obligatory', 'مدّ واجب متصل'),
          ('madda_necessary', 'مدّ لازم')]

THEMES = {
    'day': dict(paper='#FBF7EC', paper2='#F4EDDD', ink='#1B1A17', muted='#6F6A5C',
                gold='#B08D3F', gold_hi='#D8BC77', gold_soft='#8A6C2E',
                em='#0B3A31', em2='#14564A', em3='#072A24',
                bar_ink='#F2EAD6', hair='rgba(176,141,63,0.30)', rule=DAY_RULE),
    'night': dict(paper='#000000', paper2='#000000', ink='#EDE7D7', muted='#8B8578',
                  gold='#D8B863', gold_hi='#F0D89A', gold_soft='#A8894A',
                  em='#0D362E', em2='#175A4C', em3='#061E1A',
                  bar_ink='#F2EAD6', hair='rgba(216,184,99,0.20)', rule=NIGHT_RULE),
}

# ------------------------------------------------------------------ pieces
def rosette(r, gold, em, sw=2.0, petals=8, inner=True, op=1.0):
    p = [f'<circle cx="0" cy="0" r="{r:.2f}" fill="none" stroke="{gold}" stroke-width="{sw}" opacity="{op}"/>']
    p.append(f'<circle cx="0" cy="0" r="{r*0.87:.2f}" fill="none" stroke="{gold}" stroke-width="{sw*0.45}" opacity="{op*0.65}"/>')
    for rot in (0, 45):
        s = r * 0.585
        p.append(f'<rect x="{-s:.2f}" y="{-s:.2f}" width="{2*s:.2f}" height="{2*s:.2f}" fill="none" '
                 f'stroke="{gold}" stroke-width="{sw*0.55}" transform="rotate({rot})" opacity="{op}"/>')
    for k in range(petals):
        a = 2*math.pi*k/petals - math.pi/2
        p.append(f'<circle cx="{r*0.735*math.cos(a):.2f}" cy="{r*0.735*math.sin(a):.2f}" '
                 f'r="{r*0.10:.2f}" fill="{gold}" opacity="{op*0.9}"/>')
    if inner:
        p.append(f'<circle cx="0" cy="0" r="{r*0.29:.2f}" fill="{em}" stroke="{gold}" stroke-width="{sw*0.7}" opacity="{op}"/>')
    return ''.join(p)


def oct_rect(w, h, cut):
    return (f'M {cut} 0 L {w-cut} 0 L {w} {cut} L {w} {h-cut} L {w-cut} {h} '
            f'L {cut} {h} L 0 {h-cut} L 0 {cut} Z')


def cartouche(w, h, T, name_glyph, size, rid):
    """Emerald + gold rectangular cartouche, rosettes on both ends, Thuluth name."""
    g, gh, gs, em, em2 = T['gold'], T['gold_hi'], T['gold_soft'], T['em'], T['em2']
    cut = 26
    inner = oct_rect(w - 24, h - 24, cut - 8)
    corner = rosette(16, g, em, sw=1.2, petals=6, inner=False, op=.85)
    corners = ''.join(f'<g transform="translate({x} {y})">{corner}</g>'
                      for x, y in [(40, 40), (w-40, 40), (40, h-40), (w-40, h-40)])
    ro = rosette(h*0.40, g, em, sw=2.4)
    return f'''<svg class="cartsvg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
 <defs>
  <linearGradient id="cf{rid}" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="{em2}"/><stop offset="0.5" stop-color="{em}"/>
   <stop offset="1" stop-color="{em2}"/>
  </linearGradient>
  <linearGradient id="cg{rid}" x1="0" y1="0" x2="0" y2="1">
   <stop offset="0" stop-color="{gs}"/><stop offset="0.45" stop-color="{gh}"/>
   <stop offset="1" stop-color="{gs}"/>
  </linearGradient>
 </defs>
 <path d="{oct_rect(w, h, cut)}" fill="url(#cf{rid})" stroke="url(#cg{rid})" stroke-width="3"/>
 <g transform="translate(12 12)"><path d="{inner}" fill="none" stroke="{g}" stroke-width="1.1" opacity="0.8"/></g>
 {corners}
 <g transform="translate({h*0.46:.1f} {h/2:.1f})">{ro}</g>
 <g transform="translate({w-h*0.46:.1f} {h/2:.1f})">{ro}</g>
 <text x="{w/2}" y="{h/2:.1f}" text-anchor="middle" dominant-baseline="central"
       font-family="SurahName" font-size="{size}" fill="{gh}">{name_glyph}</text>
</svg>'''


def frame(T, bottom=1960):
    """Edge-to-edge double geometric frame: emerald strap with a gold inlay."""
    g, gs, em, em2, em3 = T['gold'], T['gold_soft'], T['em'], T['em2'], T['em3']
    W, H = 1080, bottom
    u = 40.0          # motif pitch
    bh = 26.0         # motif band height
    top = 7.0
    # one unit of the strap: an eight-point star on the centre line,
    # joined to its neighbours by a hairline
    unit = (f'<g stroke="{g}" stroke-width="1.1" fill="none" opacity="0.9">'
            f'<path d="M 0 {bh/2:.1f} H {u:.1f}"/>'
            f'<g transform="translate({u/2:.1f} {bh/2:.1f})">'
            f'<rect x="-8" y="-8" width="16" height="16"/>'
            f'<rect x="-8" y="-8" width="16" height="16" transform="rotate(45)"/>'
            f'</g>'
            f'<circle cx="{u/2:.1f}" cy="{bh/2:.1f}" r="2.2" fill="{g}" stroke="none"/>'
            f'</g>')
    ring = (f'M 0 0 H {W} V {H} H 0 Z '
            f'M 42 42 H {W-42} V {H-42} H 42 Z')
    knot = rosette(31, g, em, sw=2.0, petals=8, inner=True)
    corners = ''.join(f'<g transform="translate({x} {y})">{knot}</g>'
                      for x, y in [(42, 42), (W-42, 42), (42, H-42), (W-42, H-42)])
    return f'''<svg class="frame" width="1080" height="{H}" viewBox="0 0 1080 {H}">
 <defs>
  <pattern id="strap" width="{u}" height="{bh}" patternUnits="userSpaceOnUse">{unit}</pattern>
  <linearGradient id="fband" x1="0" y1="0" x2="1" y2="1">
   <stop offset="0" stop-color="{em2}"/><stop offset="0.5" stop-color="{em}"/>
   <stop offset="1" stop-color="{em2}"/>
  </linearGradient>
  <clipPath id="ring"><path d="{ring}" clip-rule="evenodd"/></clipPath>
 </defs>
 <g clip-path="url(#ring)">
  <rect x="0" y="0" width="{W}" height="{H}" fill="url(#fband)"/>
  <rect x="0" y="{top}" width="{W}" height="{bh}" fill="url(#strap)"/>
  <rect x="0" y="{H-top-bh}" width="{W}" height="{bh}" fill="url(#strap)"/>
  <g transform="translate({top+bh} 0) rotate(90)">
   <rect x="0" y="0" width="{H-2*(top+bh)}" height="{bh}" fill="url(#strap)"/>
  </g>
  <g transform="translate({W-top} {H-(top+bh)}) rotate(90)">
   <rect x="0" y="0" width="{H-2*(top+bh)}" height="{bh}" fill="url(#strap)"/>
  </g>
 </g>
 <path d="{ring}" fill="none" stroke="{em3}" stroke-width="6" clip-rule="evenodd" opacity="0.55"/>
 <rect x="3" y="3" width="{W-6}" height="{H-6}" fill="none" stroke="{em3}" stroke-width="6"/>
 <rect x="{top}" y="{top}" width="{W-2*top}" height="{H-2*top}" fill="none" stroke="{gs}" stroke-width="1.2" opacity="0.85"/>
 <rect x="{top+bh}" y="{top+bh}" width="{W-2*(top+bh)}" height="{H-2*(top+bh)}" fill="none" stroke="{gs}" stroke-width="1.2" opacity="0.85"/>
 <rect x="42" y="42" width="{W-84}" height="{H-84}" fill="none" stroke="{g}" stroke-width="1" opacity="0.55"/>
 <rect x="48" y="48" width="{W-96}" height="{H-96}" fill="none" stroke="{gs}" stroke-width="0.8" opacity="0.35"/>
 {corners}
</svg>'''


def crown(T):
    """Decorative crest on the top edge: juz + hizb right, surah left."""
    g, gh, em, em2 = T['gold'], T['gold_hi'], T['em'], T['em2']
    w, h = 880, 78
    cut = 22
    ro = rosette(19, g, em, sw=1.6, petals=6)
    svg = f'''<svg class="crownsvg" width="{w}" height="{h+18}" viewBox="0 0 {w} {h+18}">
 <defs><linearGradient id="crg" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{gh}"/><stop offset="0.5" stop-color="{g}"/>
  <stop offset="1" stop-color="{T['gold_soft']}"/></linearGradient></defs>
 <path d="{oct_rect(w, h, cut)}" transform="translate(0 10)" fill="{em2}" stroke="url(#crg)" stroke-width="2.4"/>
 <path d="{oct_rect(w-14, h-14, cut-6)}" transform="translate(7 17)" fill="none" stroke="{g}" stroke-width="0.9" opacity="0.75"/>
 <g transform="translate({cut+20} {h/2+10})">{ro}</g>
 <g transform="translate({w-cut-20} {h/2+10})">{ro}</g>
 <path d="M {w/2} 0 L {w/2+10} 10 L {w/2} 20 L {w/2-10} 10 Z" fill="{g}"/>
 <path d="M {w/2} {h/2-1} L {w/2+9} {h/2+9} L {w/2} {h/2+19} L {w/2-9} {h/2+9} Z" fill="{g}" opacity="0.75"/>
</svg>'''
    return (f'<div class="crownwrap" style="width:{w}px;height:{h+18}px">{svg}'
            f'<span class="cr-right">الجزء {JUZ_AR} · الحزب {ar(HIZB)}</span>'
            f'<span class="cr-left">{SURAH_LABEL}</span></div>')


def page_mark(size, T, num):
    g, gh, em = T['gold'], T['gold_hi'], T['em']
    r = size/2
    return f'''<svg width="{size+56}" height="{size+8}" viewBox="{-r-28} {-r-4} {size+56} {size+8}">
 <g>{rosette(r-2, g, em, sw=1.8)}</g>
 <text x="0" y="{r*0.30:.1f}" text-anchor="middle" font-family="AmiriQuran"
       font-size="{r*0.98:.1f}" fill="{gh}">{ar(num)}</text>
</svg>'''


def info_bar(T, width=1000, height=132):
    g, gh, em, em2 = T['gold'], T['gold_hi'], T['em'], T['em2']
    med = page_mark(74, T, PAGE)
    return f'''<div class="infobar" style="width:{width}px;height:{height}px">
 <div class="ib-side ib-right"><span class="ib-name">{SURAH_LABEL}</span></div>
 <div class="ib-mid">{med}</div>
 <div class="ib-side ib-left"><span class="ib-meta">الجزء {ar(JUZ)} · الحزب {ar(HIZB)} · الربع {ar(RUB)}</span></div>
</div>'''


def tajweed_legend(T):
    rule = T['rule']
    return ''.join(f'<span class="lg"><i style="background:{rule[k]}"></i>{label}</span>'
                   for k, label in LEGEND)


def icon(name, colour):
    s = f'<svg width="30" height="30" viewBox="0 0 32 32" fill="none" stroke="{colour}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">'
    if name == 'menu':
        s += '<path d="M5 9h22M5 16h22M5 23h22"/>'
    elif name == 'theme':
        s += '<circle cx="16" cy="16" r="11"/><path d="M16 5a11 11 0 0 1 0 22z" fill="' + colour + '" stroke="none"/>'
    elif name == 'tajweed':
        s += ('<circle cx="16" cy="16" r="11"/>'
              '<circle cx="16" cy="9.5" r="2.1" fill="#F0B64A" stroke="none"/>'
              '<circle cx="22.5" cy="19" r="2.1" fill="#63D07C" stroke="none"/>'
              '<circle cx="9.5" cy="19" r="2.1" fill="#56AEF7" stroke="none"/>')
    elif name == 'separators':
        s += ('<circle cx="16" cy="16" r="11"/>'
              '<circle cx="16" cy="16" r="4"/>'
              '<path d="M16 2v4M16 26v4M2 16h4M26 16h4"/>')
    elif name == 'play':
        s += '<path d="M12 8l13 8-13 8z" fill="' + colour + '" stroke-linejoin="round"/>'
    elif name == 'pause':
        s += f'<path d="M12 8v16M20 8v16"/>'
    elif name == 'repeat':
        s += ('<path d="M8 12a8 8 0 0 1 13-3l3 3"/><path d="M24 6v6h-6"/>'
              '<path d="M24 20a8 8 0 0 1-13 3l-3-3"/><path d="M8 26v-6h6"/>')
    elif name == 'search':
        s += '<circle cx="14" cy="14" r="8"/><path d="M20 20l7 7"/>'
    return s + '</svg>'


def top_toolbar(T):
    items = [('menu', 'القائمة'), ('theme', 'الوضع والخلفيات'),
             ('tajweed', 'التجويد'), ('separators', 'الفواصل')]
    cells = ''.join(f'<div class="tb">{icon(i, T["bar_ink"])}<span>{l}</span></div>' for i, l in items)
    return f'<div class="toolbar">{cells}</div>'


def player_bar(T):
    g, gh = T['gold'], T['gold_hi']
    return f'''<div class="player">
 <div class="pl-progress"><span></span></div>
 <div class="pl-play">{icon('pause', T['bar_ink'])}</div>
 <div class="pl-info"><span class="pl-name">مشاري العفاسي</span>
   <span class="pl-sub">سورة النور · الآية ٣</span></div>
 <div class="pl-icons">{icon('repeat', T['bar_ink'])}{icon('search', T['bar_ink'])}</div>
</div>'''


def word_html(chars, rule_col, ink):
    if not chars: return ''
    parts, buf, cur = [], '', chars[0][1]
    for c, r in chars:
        if r != cur: parts.append((buf, cur)); buf, cur = '', r
        buf += c
    parts.append((buf, cur))
    out = ''
    for text, r in parts:
        if not text: continue
        if r and r in rule_col:
            out += f'<span style="color:{rule_col[r]}">{text}</span>'
        else:
            out += f'<span>{text}</span>'
    return out


def ayah_no(n, T, bg):
    return (f'<span class="ayahno"><svg width="52" height="52" viewBox="-26 -26 52 52">'
            f'<circle cx="0" cy="0" r="23.4" fill="none" stroke="{T["gold"]}" stroke-width="1.35"/>'
            f'<circle cx="0" cy="0" r="20.4" fill="{bg}" stroke="{T["gold"]}" stroke-width="0.7" opacity="0.9"/>'
            f'<text x="0" y="1" text-anchor="middle" dominant-baseline="central" '
            f'font-family="AmiriQuran" font-size="23" fill="{T["gold"]}">{ar(n)}</text></svg></span>')


def body_rows(T, tajweed):
    ink = T['ink']
    rows = []
    ai = wi = 0
    for line in page['l']:
        if isinstance(line, dict):
            continue
        cells = []
        for w in line:
            text = w[0] if isinstance(w, list) else w
            chars = taj_words[ai][wi] if tajweed else [(c, None) for c in text]
            html = word_html(chars, T['rule'], ink)
            if isinstance(w, list):
                html += ayah_no(w[1], T, T['paper'])
                ai += 1
                wi = 0
            else:
                wi += 1
            cells.append(html)
        rows.append('<div class="line">' + ''.join(f'<span class="w">{c}</span>' for c in cells) + '</div>')
    return ''.join(rows)


SURAH_LABEL = f'سورة {SURAH_NAME}'
BASMALA = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'

CSS = '''
@font-face {font-family:'AmiriQuran';src:url(data:font/ttf;base64,%(amiri)s) format('truetype');}
@font-face {font-family:'SurahName';src:url(data:font/ttf;base64,%(surah)s) format('truetype');}
@font-face {font-family:'Cairo';src:url(data:font/ttf;base64,%(cairo)s) format('truetype');}
@font-face {font-family:'ReemKufi';src:url(data:font/ttf;base64,%(reem)s) format('truetype');}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:1080px;height:2160px;background:%(paper)s;}
.stage{position:relative;width:1080px;height:2160px;background:%(paper)s;overflow:hidden;
  -webkit-font-smoothing:antialiased;}
.wash{position:absolute;inset:0;background:radial-gradient(120%% 90%% at 50%% 42%%, %(paper)s 0%%, %(paper2)s 100%%);}
.frame{position:absolute;left:0;top:0;}
.cartouche{position:absolute;}
.cartsvg,.crownsvg{display:block;}
.crownwrap{position:relative;}
.crownwrap .cr-right{position:absolute;right:104px;top:26px;font-family:Cairo;font-size:23px;color:%(bar_ink)s;}
.crownwrap .cr-left{position:absolute;left:104px;top:26px;font-family:Cairo;font-size:23px;color:%(bar_ink)s;}
.basmala{position:absolute;left:0;width:1080px;text-align:center;font-family:AmiriQuran;
  font-size:%(bs)spx;color:%(gold)s;line-height:1;}
.body{position:absolute;left:%(bleft)spx;width:%(bwidth)spx;}
.line{display:flex;direction:rtl;justify-content:space-between;align-items:center;
  height:%(lh)spx;font-family:AmiriQuran;font-size:%(bf)spx;color:%(ink)s;}
.line .w{display:inline-block;white-space:nowrap;}
.ayahno{display:inline-block;vertical-align:-3px;margin:0 2px;}
.ayahno svg{display:block;}
.infobar{position:absolute;left:%(ibar_left)spx;top:%(ibar_top)spx;border-radius:16px;
  background:linear-gradient(180deg,%(em2)s 0%%,%(em)s 60%%,%(em3)s 100%%);
  border:1.3px solid %(gold)s;display:flex;align-items:center;justify-content:space-between;
  padding:0 26px;direction:rtl;}
.ib-side{width:360px;}
.ib-right{text-align:right;}
.ib-left{text-align:left;}
.ib-name{font-family:Cairo;font-size:27px;color:%(bar_ink)s;}
.ib-meta{font-family:Cairo;font-size:22px;color:%(bar_ink)s;opacity:0.88;}
.ib-mid{display:flex;align-items:center;justify-content:center;}
.legend{position:absolute;left:60px;width:960px;display:flex;flex-wrap:wrap;justify-content:center;
  gap:11px 20px;direction:rtl;padding:14px 18px;border-radius:14px;
  background:rgba(11,58,49,0.055);border:1px solid %(hair)s;}
.lg{display:flex;align-items:center;gap:7px;font-family:Cairo;font-size:20px;color:%(muted)s;}
.lg i{width:12px;height:12px;border-radius:50%%;display:inline-block;}
.toolbar{position:absolute;left:24px;top:14px;width:1032px;height:104px;border-radius:20px;
  background:linear-gradient(180deg,rgba(20,86,74,0.97),rgba(7,42,36,0.97));
  border:1.2px solid %(gold)s;display:flex;align-items:center;justify-content:space-around;
  direction:rtl;box-shadow:0 10px 26px rgba(0,0,0,0.20);}
.tb{display:flex;flex-direction:column;align-items:center;gap:5px;color:%(bar_ink)s;}
.tb span{font-family:Cairo;font-size:18px;opacity:0.9;}
.player{position:absolute;left:24px;top:1966px;width:1032px;height:172px;border-radius:22px;
  background:linear-gradient(180deg,rgba(20,86,74,0.98),rgba(7,42,36,0.98));
  border:1.2px solid %(gold)s;display:flex;align-items:center;gap:20px;padding:0 26px;
  direction:rtl;box-shadow:0 10px 26px rgba(0,0,0,0.22);}
.pl-progress{position:absolute;left:26px;right:26px;top:16px;height:2px;background:rgba(242,234,214,0.18);border-radius:2px;}
.pl-progress span{position:absolute;right:0;top:0;height:2px;width:32%%;background:%(gold)s;border-radius:2px;}
.pl-play{width:66px;height:66px;border-radius:50%%;border:1.4px solid %(gold)s;
  display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,0.18);}
.pl-info{display:flex;flex-direction:column;gap:4px;flex:1;}
.pl-name{font-family:Cairo;font-size:26px;color:%(bar_ink)s;}
.pl-sub{font-family:Cairo;font-size:19px;color:%(bar_ink)s;opacity:0.75;}
.pl-icons{display:flex;gap:26px;align-items:center;}
'''


def build(name, night=False, framed=True, tajweed=False, legend=False, toolbars=False):
    T = THEMES['night' if night else 'day']
    if framed:
        bf, bleft, bw = 42.5, 78, 924
    else:
        bf, bleft, bw = 44, 74, 932
    cart_top = 128 if framed else 152
    cart_w, cart_h = 800, 190
    bas_top = cart_top + cart_h + 16
    body_top = bas_top + 74
    body_bottom = 1738 if legend else 1866
    lh = (body_bottom - body_top) / 14.0
    legend_top = body_bottom + 22
    ibar_top = 1966
    css = CSS % dict(amiri=b64('assets/fonts/AmiriQuran-Regular.ttf'),
                     surah=b64('assets/fonts/SurahName-Regular.ttf'),
                     cairo=b64('assets/fonts/Cairo-Regular.ttf'),
                     reem=b64('assets/fonts/ReemKufi-Regular.ttf'),
                     paper=T['paper'], paper2=T['paper2'], ink=T['ink'], muted=T['muted'],
                     gold=T['gold'], hair=T['hair'], em=T['em'], em2=T['em2'], em3=T['em3'],
                     bar_ink=T['bar_ink'], bs=41, bleft=bleft, bwidth=bw, lh=f'{lh:.2f}', bf=bf,
                     ibar_left=(1080-1000)//2, ibar_top=ibar_top)
    layers = [f'<div class="wash"></div>']
    if framed:
        layers.append(frame(T))
        layers.append(f'<div style="position:absolute;left:100px;top:2px">{crown(T)}</div>')
    else:
        layers.append(f'''<div style="position:absolute;left:0;top:0;width:1080px;height:150px;
          display:flex;align-items:center;justify-content:space-between;padding:0 84px;direction:rtl">
          <span style="font-family:Cairo;font-size:29px;color:{T['muted']}">الجزء {JUZ_AR} · الحزب {ar(HIZB)}</span>
          <span style="font-family:Cairo;font-size:29px;color:{T['muted']}">{SURAH_LABEL}</span></div>
          <div style="position:absolute;left:84px;top:150px;width:912px;height:1px;background:{T['hair']}"></div>''')
    layers.append(f'<div class="cartouche" style="left:{(1080-cart_w)//2}px;top:{cart_top}px">'
                  + cartouche(cart_w, cart_h, T, '\ue018', 126, 1) + '</div>')
    layers.append(f'<div class="basmala" style="top:{bas_top}px">{BASMALA}</div>')
    layers.append(f'<div class="body" style="top:{body_top}px">{body_rows(T, tajweed)}</div>')
    if legend:
        layers.append(f'<div class="legend" style="top:{legend_top}px">{tajweed_legend(T)}</div>')
    if not toolbars:
        layers.append(info_bar(T))
    if toolbars:
        layers.append(top_toolbar(T))
        layers.append(player_bar(T))
    html = (f'<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8">'
            f'<style>{css}</style></head><body><div class="stage">' + ''.join(layers) + '</div></body></html>')
    p = os.path.join(BUILD, name + '.html')
    open(p, 'w', encoding='utf-8').write(html)
    png = os.path.join(OUT, name + '.png')
    subprocess.run(['google-chrome', '--headless=new', '--disable-gpu', '--hide-scrollbars',
                    '--force-device-scale-factor=1', '--window-size=1080,2160',
                    f'--screenshot={png}', 'file://' + p], check=True, capture_output=True)
    print('wrote', png)


if __name__ == '__main__':
    only = sys.argv[1] if len(sys.argv) > 1 else None
    jobs = [
        ('01_page_framed_day', dict(framed=True)),
        ('02_page_clean_day', dict(framed=False)),
        ('03_page_framed_night_tajweed', dict(night=True, framed=True, tajweed=True)),
        ('04_bottom_bar_tajweed_legend', dict(framed=True, tajweed=True, legend=True)),
        ('05_toolbars_on_touch', dict(framed=True, toolbars=True)),
    ]
    for name, kw in jobs:
        if only and only not in name: continue
        build(name, **kw)
