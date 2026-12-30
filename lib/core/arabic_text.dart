/// أدوات نص عربي بسيطة: شيل التشكيل، وتنضيف المسافات.
///
/// التشكيل هنا هو كل العلامات اللي بين الحروف: الحركات، التنوين، الشدّة،
/// السكون، علامات المدّ والوقف القرآنية، والألف الخنجرية. الحروف نفسها
/// ما بتتغيّرش، فالنص من غير تشكيل يفضل نفس الكلمات.
String stripDiacritics(String input) {
  final StringBuffer out = StringBuffer();
  for (final int unit in input.runes) {
    // \u0610-\u061A علامات، \u064B-\u065F حركات وتنوين، \u0670 ألف خنجرية،
    // \u06D6-\u06ED علامات وقف ومدّ، \u0640 تطويل.
    final bool mark = (unit >= 0x0610 && unit <= 0x061A) ||
        (unit >= 0x064B && unit <= 0x065F) ||
        unit == 0x0670 ||
        (unit >= 0x06D6 && unit <= 0x06ED) ||
        unit == 0x0640;
    if (!mark) out.writeCharCode(unit);
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
