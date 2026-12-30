/// الثلث الأخير من الليل.
///
/// الليل هنا من **المغرب للفجر**، والثلث الأخير بيبدأ عند الفجر ناقص ثلث
/// طول الليل. الطريقة دي هي الشائعة في تطبيقات المواقيت؛ ولو صاحب التطبيق
/// عايزها من العشاء للفجر، التغيير في الدالة دي بس — وكل حاجة بتقرا منها
/// (الشاشة والمنبّه) بتتغيّر معاها.
DateTime lastThirdStart({required DateTime maghrib, required DateTime fajr}) {
  final Duration night = fajr.difference(maghrib);
  if (night <= Duration.zero) return fajr;
  final int third = (night.inMilliseconds / 3).round();
  return fajr.subtract(Duration(milliseconds: third));
}
