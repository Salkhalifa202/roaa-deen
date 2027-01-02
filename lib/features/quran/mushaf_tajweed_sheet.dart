import 'package:material_ui/material_ui.dart';

import '../../core/settings_controller.dart';
import 'mutashabihat_screen.dart';
import 'tajweed_colour_guide.dart';

/// ورقة «التجويد والمتشابهات» اللي بتطلع من الشريط السفلي.
///
/// كارتين: التجويد (مفتاح تلوين الأحكام + مدخل دليل الألوان)، ومتشابهات
/// الآيات (الجدول الذهبي — مركز تفسير للدراسات).
Future<void> showMushafTajweedSheet(
  BuildContext context, {
  String? ayahKey,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFBF7E6),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (BuildContext context) => _TajweedSheet(ayahKey: ayahKey),
  );
}

class _TajweedSheet extends StatefulWidget {
  const _TajweedSheet({this.ayahKey});

  /// الآية اللي القارئ واقف عليها — المتشابهات بتفتح عليها مش على فهرس.
  final String? ayahKey;

  @override
  State<_TajweedSheet> createState() => _TajweedSheetState();
}

class _TajweedSheetState extends State<_TajweedSheet> {
  static const Color kGreen = Color(0xFF14442F);
  static const Color kGold = Color(0xFFCBA62A);
  static const Color kInk = Color(0xFF2A2118);

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = SettingsController.instance;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: kGreen.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'التجويد والمتشابهات',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kGreen,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 12),
              _card(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.palette_outlined, size: 20, color: kGreen),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'التجويد',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      Switch(
                        value: settings.tajweedColours,
                        activeThumbColor: kGreen,
                        onChanged: (bool v) => setState(() {
                          settings.setTajweedColours(v);
                        }),
                      ),
                    ],
                  ),
                  const Text(
                    'تلوين أحكام التجويد',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      color: Color(0xFF6B6252),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const Divider(height: 20, color: Color(0xFFE6DCC2)),
                  InkWell(
                    onTap: () => showTajweedColourGuide(context),
                    child: Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'دليل وفائد ألوان التجويد',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: kGreen,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            size: 20, color: kGreen),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.ayahKey == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) => MutashabihatScreen(
                              ayahKey: widget.ayahKey!,
                            ),
                          ),
                        );
                      },
                child: _card(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.compare_arrows_rounded,
                          size: 20, color: kGreen),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'متشابهات الآيات',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: kInk,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: kGold.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: kGold.withValues(alpha: 0.55)),
                        ),
                        child: const Text(
                          'متشابهات الألفاظ',
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8A6A10),
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // مصدر حقيقي، وبحدوده: إحداثيات مراجَعة، مش تأييد علمي،
                  // وليست شاملة — نفس تحفّظ المجموعة المفتوحة.
                  const Text(
                    'عن درة التنزيل والبرهان وملاك التأويل — إحداثيات مراجَعة، غير شاملة',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      height: 1.35,
                      color: Color(0xFF6B6252),
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6DCC2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
