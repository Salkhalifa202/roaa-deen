import 'package:deen/core/arabic_digits.dart';
import 'package:deen/core/strings.dart';
import 'package:deen/features/quran/memorisation_screen.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const List<Ayah> _ayahs = <Ayah>[
  Ayah(number: 1, text: 'الآية الأولى'),
  Ayah(number: 2, text: 'الآية الثانية'),
  Ayah(number: 3, text: 'الآية الثالثة'),
];

Widget _app(Widget child) => MaterialApp(
      theme: AppTheme.light(),
      home: child,
    );

void main() {
  testWidgets('وضع الحفظ: العدّاد بينقص والآية بتتغيّر', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        const MemorisationScreen(
          surahIndex: 0,
          surahName: 'تجربة',
          ayahs: _ayahs,
        ),
      ),
    );

    expect(find.text('الآية الأولى'), findsOneWidget);
    // التكرار الافتراضي ٣.
    expect(find.text('${arabicNumber(0)} من ${arabicNumber(3)}'), findsOneWidget);

    await tester.tap(find.text(S.memDoneButton));
    await tester.pump();
    expect(find.text('${arabicNumber(1)} من ${arabicNumber(3)}'), findsOneWidget);

    await tester.tap(find.text(S.memDoneButton));
    await tester.pump();
    expect(find.text('${arabicNumber(2)} من ${arabicNumber(3)}'), findsOneWidget);

    // الضغطة التالتة تخلّص عدد الآية وتنقل للي بعدها.
    await tester.tap(find.text(S.memDoneButton));
    await tester.pump();
    expect(find.text('الآية الثانية'), findsOneWidget);
    expect(find.text('${arabicNumber(0)} من ${arabicNumber(3)}'), findsOneWidget);
  });

  testWidgets('وضع الحفظ: إخفاء النص وكشفه', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        const MemorisationScreen(
          surahIndex: 0,
          surahName: 'تجربة',
          ayahs: _ayahs,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.visibility_off_rounded));
    await tester.pump();
    expect(find.text('الآية الأولى'), findsNothing);
    expect(find.text(S.memTapToReveal), findsOneWidget);

    await tester.tap(find.text(S.memTapToReveal));
    await tester.pump();
    expect(find.text('الآية الأولى'), findsOneWidget);
  });
}
