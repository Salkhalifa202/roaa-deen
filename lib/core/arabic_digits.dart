/// تحويل الأرقام اللاتينية إلى عربية-هندية: 1907 → ١٩٠٧.
///
/// كل الأرقام اللي بيشوفها المستخدم في التطبيق بتتكتب بالأرقام دي، عشان
/// الشاشة تبقى عربية بالكامل من غير ما تتخلط بأرقام لاتينية.
String arabicDigits(String input) {
  const String latin = '0123456789';
  const List<String> arabic = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final String ch in input.split('')) {
    final int i = latin.indexOf(ch);
    out.write(i >= 0 ? arabic[i] : ch);
  }
  return out.toString();
}

/// نفس الشيء لرقم صحيح.
String arabicNumber(int value) => arabicDigits('$value');

/// العكس: «١٤٤٨» → «1448» (للاختبارات ولأي قراءة رقمية من نص معروض).
String arabicToInt(String input) {
  const String latin = '0123456789';
  const List<String> arabic = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final String ch in input.split('')) {
    final int i = arabic.indexOf(ch);
    out.write(i >= 0 ? latin[i] : ch);
  }
  return out.toString();
}
