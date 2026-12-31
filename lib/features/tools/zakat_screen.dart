import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';

/// حاسبة الزكاة: المال والذهب.
///
/// النصاب في المال = ٨٥ جرام ذهب بسعر اليوم اللي بيدخله المستخدم، لأن
/// التطبيق مش بيجيب أسعار لحظية ومش بيدّعي إنه بيعرفها. الزكاة ٢٫٥٪.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final TextEditingController _cash = TextEditingController();
  final TextEditingController _goldPrice = TextEditingController();
  final TextEditingController _goldGrams = TextEditingController();

  @override
  void dispose() {
    _cash.dispose();
    _goldPrice.dispose();
    _goldGrams.dispose();
    super.dispose();
  }

  double _value(TextEditingController c) {
    final String raw = c.text.trim();
    if (raw.isEmpty) return 0;
    return double.tryParse(raw.replaceAll('٫', '.')) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final double cash = _value(_cash);
    final double price = _value(_goldPrice);
    final double grams = _value(_goldGrams);
    final double nisab = 85 * price;
    final double goldValue = grams * price;
    final double total = cash + goldValue;
    final bool reached = nisab > 0 && total >= nisab;
    final double due = reached ? total * 0.025 : 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        Text(
          S.zakatSubtitle,
          style: textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _field(_cash, S.zakatCash, '٠'),
                const SizedBox(height: 12),
                _field(_goldPrice, S.zakatGoldPrice, '٠'),
                const SizedBox(height: 12),
                _field(_goldGrams, S.zakatGoldGrams, '٠'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // فاصل ذهبي بين مدخلات الزكاة والناتج.
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: RoyalRule(height: 12),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  S.zakatResult,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${S.zakatNisab}: ${_money(nisab)}',
                  style: textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
                Text(
                  '${S.zakatTotal}: ${_money(total)}',
                  style: textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
                const SizedBox(height: 8),
                Text(
                  reached
                      ? '${S.zakatDue}: ${_money(due)}'
                      : S.zakatBelowNisab,
                  style: textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          S.zakatNote,
          style: textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String label, String hint) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }

  String _money(double v) {
    final String s = v == v.roundToDouble()
        ? v.round().toString()
        : v.toStringAsFixed(2);
    return '${arabicDigits(s)} ${S.zakatCurrency}';
  }
}
