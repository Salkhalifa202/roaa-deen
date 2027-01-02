import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/hijri_offset.dart';
import '../../core/settings_controller.dart';
import '../../core/screen_awake.dart';
import '../../core/storage.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../../widgets/brand_mark.dart';
import '../prayer/adhan_sounds.dart';
import '../prayer/prayer_methods.dart';
import '../prayer/prayer_checks_screen.dart';
import '../prayer/prayer_service.dart';
import 'adhan_settings_card.dart';
import 'about_screen.dart';
import 'legal_notices_screen.dart';
import 'backup_card.dart';
import '../../widgets/row_chevron.dart';
import '../../core/arabic_digits.dart';

/// الإعدادات: المظهر، طريقة الحساب، مذهب العصر، والموقع.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final settings = SettingsController.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return SafeArea(
          child: Column(
            children: <Widget>[
              const SizedBox(height: 6),
              Center(child: RoyalCartouche(title: S.settingsTitle)),
              const SizedBox(height: 4),
              const RoyalRule(height: 10),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  children: <Widget>[
                    const BackupCard(),
                    const SizedBox(height: 18),
                    _SectionTitle(S.appearance),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SegmentedButton<ThemeMode>(
                          segments: const <ButtonSegment<ThemeMode>>[
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              label: Text(S.themeSystem),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text(S.themeLight),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text(S.themeDark),
                            ),
                          ],
                          selected: <ThemeMode>{settings.themeMode},
                          showSelectedIcon: false,
                          onSelectionChanged: (value) =>
                              settings.setThemeMode(value.first),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // تصحيح التاريخ الهجري: أم القرى حساب، والرؤية المحلية
                    // بتختلف يوم في رمضان والعيد. التصحيح بيحرّك التاريخ في
                    // كل مكان بيتعرض فيه.
                    _SectionTitle('التاريخ الهجري'),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: ValueListenableBuilder<int>(
                          valueListenable: HijriOffset.days,
                          builder: (BuildContext context, int days, _) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                'تصحيح التاريخ: ${HijriOffset.label}',
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: <Widget>[
                                  for (int d = -HijriOffset.maxDays;
                                      d <= HijriOffset.maxDays;
                                      d++)
                                    ChoiceChip(
                                      label: Text(_offsetLabel(d)),
                                      selected: d == days,
                                      showCheckmark: false,
                                      onSelected: (bool v) {
                                        if (!v) return;
                                        HijriOffset.set(d);
                                      },
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.calculation),
                    Card(
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            title: Text(
                              prayerMethodByKey(settings.methodKey).label,
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text(S.method),
                            trailing: const RowChevron(),
                            onTap: () => _pickMethod(context, settings),
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          SwitchListTile(
                            title: Text(S.asrMadhab),
                            subtitle: Text(
                              settings.hanafi ? S.madhabHanafi : S.madhabShafi,
                            ),
                            value: settings.hanafi,
                            onChanged: settings.setHanafi,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.locationSection),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.place_outlined,
                          color: theme.colorScheme.secondary,
                        ),
                        title: Text(
                          settings.locationLabel ?? PrayerLocation.cairo.label,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          settings.hasLocation
                              ? '${arabicDigits(settings.latitude!.toStringAsFixed(3))}، '
                                    '${arabicDigits(settings.longitude!.toStringAsFixed(3))}\n'
                                    '${S.locationHint}'
                              : S.locationHint,
                          style: textTheme.labelSmall?.copyWith(height: 1.6),
                        ),
                        isThreeLine: settings.hasLocation,
                        trailing: TextButton(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            messenger.showSnackBar(
                              const SnackBar(content: Text(S.locating)),
                            );
                            await PrayerService.locate();
                            if (!context.mounted) return;
                            messenger
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    SettingsController.instance.locationLabel ??
                                        S.locationDefault,
                                  ),
                                ),
                              );
                          },
                          child: const Text(S.updateLocation),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.adhanSection),
                    Card(child: const PrayerChecksTile()),
                    const SizedBox(height: 10),
                    const AdhanSettingsCard(),
                    const SizedBox(height: 18),
                    _SectionTitle(S.quranTitle),
                    Card(
                      child: Column(
                        children: <Widget>[
                          SwitchListTile(
                            secondary: Icon(
                              Icons.playlist_play_rounded,
                              color: theme.colorScheme.secondary,
                            ),
                            title: Text(S.listenSequential),
                            subtitle: Text(
                              S.listenSequentialHint,
                              style: textTheme.labelSmall?.copyWith(height: 1.6),
                            ),
                            value: settings.sequentialPlayback,
                            onChanged: settings.setSequentialPlayback,
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          const KeepAwakeTile(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.gavel_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                        title: const Text('النص القرآني والرخصة'),
                        subtitle: const Text('Tanzil Project · CC BY 3.0'),
                        trailing: const RowChevron(),
                        onTap: () async {
                          final notice = await rootBundle.loadString(
                            'assets/quran/NOTICE.txt',
                          );
                          if (!context.mounted) return;
                          await showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('حقوق النص القرآني'),
                              content: SingleChildScrollView(
                                child: Text(
                                  notice,
                                  textDirection: TextDirection.ltr,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text(S.ok),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.qiblaCreditsTitle),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.explore_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                        title: const Text(S.qiblaCreditsTitle),
                        subtitle: const Text(S.qiblaCreditsSubtitle),
                        trailing: const RowChevron(),
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text(S.qiblaCreditsTitle),
                            content: SingleChildScrollView(
                              child: Text(
                                S.qiblaCreditsBody,
                                textDirection: TextDirection.ltr,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            actions: <Widget>[
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text(S.ok),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.adhanCreditsTitle),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.graphic_eq_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                        title: const Text(S.adhanCreditsTitle),
                        subtitle: Text(
                          adhanSounds.length > 1
                              ? '${arabicNumber(adhanSounds.length - 1)} تسجيل مضمّن · التراخيص والمصادر'
                              : S.adhanCreditsEmpty,
                          style: textTheme.labelSmall?.copyWith(height: 1.6),
                        ),
                        trailing: const RowChevron(),
                        onTap: () => _showAdhanCredits(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        title: Text(S.legalTitle),
                        leading: Icon(
                          Icons.gavel_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) => Scaffold(
                              appBar: AppBar(title: Text(S.legalTitle)),
                              body: const LegalNoticesScreen(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _SectionTitle(S.about),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        // «عن التطبيق» نافذة فوق الشاشة، مش صفحة جديدة.
                        onTap: () => showAboutSheet(context),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: <Widget>[
                              const BrandMark(size: 42),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      '${Brand.appNameAr} · ${Brand.appNameEn}',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${S.version} ${arabicDigits(Brand.version)} (MVP) · ${Brand.packageId}',
                                      style: textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      S.aboutNotProofread,
                                      style: textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      S.brandNote,
                                      style: textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAdhanCredits(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.adhanCreditsTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (adhanSounds.length == 1)
                Text(S.adhanCreditsEmpty, style: theme.textTheme.bodySmall),
              for (final AdhanSound sound in adhanSounds)
                if (!sound.isDeviceTone)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          sound.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${sound.credit ?? ''}\n${sound.licence ?? ''}',
                          style: theme.textTheme.labelSmall,
                        ),
                        if (sound.sourceUrl != null)
                          Text(
                            'المصدر: ${sound.sourceUrl!}',
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(S.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _pickMethod(
    BuildContext context,
    SettingsController settings,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text(S.calculation),
        children: <Widget>[
          for (final method in prayerMethods)
            ListTile(
              title: Text(method.label),
              trailing: method.key == settings.methodKey
                  ? Icon(
                      Icons.check_rounded,
                      color: Theme.of(context).colorScheme.secondary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop(method.key),
            ),
        ],
      ),
    );
    if (selected != null) {
      await settings.setMethodKey(selected);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          // عنوان القسم بالحبر الذهبي الغامق، زي سطور البيانات في الفهرس،
          // بدل الرمادي عشان اللغة اللونية تفضل واحدة.
          color: RoyalPalette.metaInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}


/// مفتاح «إبقاء الشاشة مضاءة»: بيحفظ الاختيار، وصفحة المصحف بتقراه وقت الفتح.
class KeepAwakeTile extends StatefulWidget {
  const KeepAwakeTile({super.key});

  @override
  State<KeepAwakeTile> createState() => _KeepAwakeTileState();
}

class _KeepAwakeTileState extends State<KeepAwakeTile> {
  late bool _on = ScreenAwake.readingEnabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SwitchListTile(
      value: _on,
      onChanged: (bool v) async {
        setState(() => _on = v);
        await AppStorage.setBool(K.keepAwake, v);
        if (v) {
          await ScreenAwake.hold('reading');
        } else {
          await ScreenAwake.release('reading');
        }
      },
      secondary: Icon(
        Icons.light_mode_rounded,
        color: theme.colorScheme.secondary,
      ),
      title: const Text(S.keepAwakeTitle),
      subtitle: const Text(S.keepAwakeNote),
    );
  }
}

/// نص التصحيح: «بدون تصحيح» أو «+١» / «-١» بأرقام عربية.
String _offsetLabel(int d) {
  const List<String> arabic = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  if (d == 0) return 'بدون تصحيح';
  final String n = d.abs().toString().split('').map((String c) => arabic[int.parse(c)]).join();
  return d > 0 ? '+$n' : '-$n';
}
