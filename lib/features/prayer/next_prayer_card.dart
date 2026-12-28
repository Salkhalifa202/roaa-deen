import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'prayer_service.dart';
import '../../theme/app_theme.dart';

/// كارت الصلاة القادمة مع العدّاد التنازلي، بيتحدّث كل 30 ثانية.
class NextPrayerCard extends StatefulWidget {
  const NextPrayerCard({super.key, this.onTap, this.now});

  final VoidCallback? onTap;

  /// وقت ثابت يُمرَّر في الاختبارات عشان العدّاد ما يتغيّرش مع الساعة.
  final DateTime? now;

  @override
  State<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<NextPrayerCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;
    final location = PrayerService.savedOrDefault();
    final next = PrayerService.next(
      location: location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      now: widget.now,
    );
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[Color(0xFF1E1C17), Brand.ink],
            ),
            border: Border.all(
              color: Brand.gold.withValues(alpha: 0.35),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.mosque_rounded, size: 18, color: Brand.goldBright),
                  const SizedBox(width: 8),
                  Text(
                    S.nextPrayer,
                    style: textTheme.labelLarge?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (location.isFallback)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        location.label,
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    next.slot.name,
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      formatClock(next.slot.time),
                      style: textTheme.titleMedium?.copyWith(
                        color: Brand.goldBright,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // السطر ده بخط Amiri كامل: الواو في Cairo وهي لوحدها بين رقمين
              // بتطلع بشكل قريب من g اللاتيني، فبنغيّر الصوت للجملة كلها.
              Text(
                '${S.remaining} ${formatRemaining(next.remaining)}'
                '${next.isTomorrow ? ' · غدًا' : ''}',
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                  fontFamily: AppTheme.textFont,
                  fontSize: (textTheme.bodyMedium?.fontSize ?? 14) + 2,
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _progress(next.remaining),
                  minHeight: 5,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(Brand.gold),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${S.method}: ${_methodLabel(settings.methodKey)}',
                style: textTheme.labelSmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _progress(Duration remaining) {
    const window = Duration(hours: 6);
    final value = 1 - (remaining.inMinutes / window.inMinutes);
    return value.clamp(0.02, 1.0);
  }

  String _methodLabel(String key) =>
      _methodName(key) +
      (SettingsController.instance.hanafi ? ' · حنفي' : '');

  String _methodName(String key) {
    const labels = <String, String>{
      'egyptian': 'الهيئة المصرية العامة للمساحة',
      'mwl': 'رابطة العالم الإسلامي',
      'umm_al_qura': 'أم القرى',
      'karachi': 'كراتشي',
      'north_america': 'ISNA',
      'dubai': 'دبي',
      'kuwait': 'الكويت',
      'qatar': 'قطر',
      'singapore': 'سنغافورة',
      'turkey': 'تركيا',
      'tehran': 'طهران',
      'moonsighting': 'رؤية الهلال',
    };
    return labels[key] ?? key;
  }
}
