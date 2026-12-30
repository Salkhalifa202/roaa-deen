import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show Clipboard, ClipboardData, HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/screen_awake.dart';
import '../../core/storage.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'ayah_share_card.dart';
import 'ghareeb_sheet.dart';
import 'memorisation_screen.dart';
import 'tajweed_screen.dart';
import 'quran_notes.dart';
import 'quran_repository.dart';
import 'tafsir_sheet.dart';
import '../../core/arabic_digits.dart';
import '../../core/arabic_text.dart';

/// قراءة سورة: النص العثماني كما هو، رقم كل آية، وعلامة قراءة تُحفظ.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.repository,
    required this.surahIndex,
    this.initialAyah,
    this.audioOffline = false,
  });

  final QuranRepository repository;
  /// رقم السورة (١..١١٤) — نفس الترقيم اللي في `QuranRepository.surah`.
  final int surahIndex;
  final int? initialAyah;

  /// التلاوة الصوتية للسورة دي متنزّلة على الجهاز للتلاوة المختارة.
  final bool audioOffline;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

/// خلفية صفحة القراءة: بيضاء، كريمية ورقية، أو داكنة لليل.
enum ReaderTone {
  day('نهار — بيضاء'),
  cream('ورقية — كريمية'),
  night('ليل — داكنة');

  const ReaderTone(this.labelAr);

  final String labelAr;

  /// لون الورق؛ `null` معناها إن الشاشة بتاخد لون السمة الافتراضي.
  Color? get paper => switch (this) {
        ReaderTone.day => null,
        ReaderTone.cream => const Color(0xFFF6EEDC),
        ReaderTone.night => const Color(0xFF0E1216),
      };

  /// لون الحبر؛ `null` معناه لون النص الافتراضي في السمة.
  Color? get ink => switch (this) {
        ReaderTone.day => null,
        ReaderTone.cream => const Color(0xFF2A2118),
        ReaderTone.night => const Color(0xFFE8E2D2),
      };
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  static const String _toneKey = 'quran.reader.tone';

  final ScrollController _scroll = ScrollController();
  final GlobalKey _cardKey = GlobalKey();
  double _fontSize = 26;
  Ayah? _shareAyah;
  ReaderTone _tone = ReaderTone.day;
  Timer? _autoScroll;

  @override
  void initState() {
    super.initState();
    QuranNotes.load();
    final String? saved = AppStorage.getString(_toneKey);
    if (saved != null) {
      for (final ReaderTone t in ReaderTone.values) {
        if (t.name == saved) _tone = t;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    ScreenAwake.set(false);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _chooseTone() async {
    final ReaderTone? chosen = await showModalBottomSheet<ReaderTone>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  S.readerToneTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final ReaderTone t in ReaderTone.values)
              ListTile(
                leading: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: t.paper ?? Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                title: Text(t.labelAr),
                selected: _tone == t,
                trailing: _tone == t
                    ? const Icon(Icons.check_rounded, size: 18)
                    : null,
                onTap: () => Navigator.of(context).pop(t),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || chosen == _tone) return;
    setState(() => _tone = chosen);
    await AppStorage.setString(_toneKey, chosen.name);
  }

  /// تمرير تلقائي بطيء لآخر الصفحة، والشاشة بتفضل صاحية طول ما هو شغّال.
  void _toggleAutoScroll() {
    if (_autoScroll != null) {
      _autoScroll!.cancel();
      setState(() => _autoScroll = null);
      ScreenAwake.set(false);
      return;
    }
    ScreenAwake.set(true);
    setState(() {
      _autoScroll = Timer.periodic(const Duration(milliseconds: 250), (Timer t) {
        if (!_scroll.hasClients) return;
        final double max = _scroll.position.maxScrollExtent;
        final double next = (_scroll.offset + 6).clamp(0.0, max);
        if (next >= max) {
          t.cancel();
          setState(() => _autoScroll = null);
          ScreenAwake.set(false);
          return;
        }
        _scroll.jumpTo(next);
      });
    });
  }

  void _restoreScroll() {
    final ayah = widget.initialAyah;
    if (ayah == null || !_scroll.hasClients) return;
    // قفزة تقريبية لمكان الآية المحفوظة؛ القراءة نفسها هي المرجع.
    final ratio = (ayah / (widget.repository.surah(widget.surahIndex)?.ayahs.length ?? 1))
        .clamp(0.0, 1.0);
    final target = _scroll.position.maxScrollExtent * ratio;
    _scroll.jumpTo(target);
  }

  /// الضغط على آية: تفسيرها أو حفظ علامة القراءة.
  Future<void> _ayahActions(Ayah ayah) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text(S.tafsirTitle),
              onTap: () => Navigator.of(context).pop('tafsir'),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: const Text(S.ayahMarkAction),
              onTap: () => Navigator.of(context).pop('mark'),
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: const Text(S.ghareebMenu),
              onTap: () => Navigator.of(context).pop('ghareeb'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: const Text(S.ayahNoteAction),
              onTap: () => Navigator.of(context).pop('note'),
            ),
            ListTile(
              leading: const Icon(Icons.flag_rounded),
              title: const Text(S.ayahColourMarkAction),
              onTap: () => Navigator.of(context).pop('colour'),
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text(S.ayahCopyPlain),
              onTap: () => Navigator.of(context).pop('copyPlain'),
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_rounded),
              title: const Text(S.ayahCopyFull),
              onTap: () => Navigator.of(context).pop('copyFull'),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share_rounded),
              title: const Text(S.ayahShareAction),
              onTap: () => Navigator.of(context).pop('share'),
            ),
            ListTile(
              leading: const Icon(Icons.school_rounded),
              title: const Text(S.memFromHere),
              onTap: () => Navigator.of(context).pop('memorise'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'tafsir') {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (BuildContext context) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          child: TafsirSheet(
            surah: widget.surahIndex,
            ayah: ayah.number,
            surahName:
                widget.repository.surah(widget.surahIndex)?.meta.name ?? '',
          ),
        ),
      );
    } else if (action == 'mark') {
      await _mark(ayah);
    } else if (action == 'note') {
      await _note(ayah);
    } else if (action == 'colour') {
      await _colour(ayah);
    } else if (action == 'ghareeb') {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (BuildContext context) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: GhareebSheet(
            surah: widget.surahIndex,
            ayah: ayah.number,
            surahName:
                widget.repository.surah(widget.surahIndex)?.meta.name ?? '',
          ),
        ),
      );
    } else if (action == 'copyPlain') {
      await _copyAyah(ayah, withDiacritics: false);
    } else if (action == 'copyFull') {
      await _copyAyah(ayah, withDiacritics: true);
    } else if (action == 'share') {
      await _shareAyahCard(ayah);
    } else if (action == 'memorise') {
      await _memorise(ayah);
    }
  }

  /// ملاحظة شخصية تحت الآية، محفوظة في «ملاحظاتي».
  Future<void> _note(Ayah ayah) async {
    final QuranNote? existing =
        QuranNotes.get(widget.surahIndex, ayah.number);
    final TextEditingController controller =
        TextEditingController(text: existing?.text ?? '');
    final String? text = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.ayahNoteAction),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: S.ayahNoteHint,
            border: OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text(S.save),
          ),
        ],
      ),
    );
    if (text == null) return;
    await QuranNotes.save(
      QuranNote(
        surah: widget.surahIndex,
        ayah: ayah.number,
        text: text.trim(),
        mark: existing?.mark,
        at: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  /// علامة ملوّنة: حفظ أو ورد أو تدبّر.
  Future<void> _colour(Ayah ayah) async {
    final QuranNote? existing =
        QuranNotes.get(widget.surahIndex, ayah.number);
    final AyahMark? chosen = await showModalBottomSheet<AyahMark>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final AyahMark mark in AyahMark.values)
              ListTile(
                leading: Icon(
                  Icons.circle,
                  size: 16,
                  color: _markColour(mark),
                ),
                title: Text(mark.labelAr),
                selected: existing?.mark == mark,
                onTap: () => Navigator.of(context).pop(mark),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    await QuranNotes.save(
      QuranNote(
        surah: widget.surahIndex,
        ayah: ayah.number,
        text: existing?.text ?? '',
        mark: chosen,
        at: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _memorise(Ayah ayah) async {
    final surah = widget.repository.surah(widget.surahIndex);
    if (surah == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MemorisationScreen(
          surahIndex: widget.surahIndex,
          surahName: surah.meta.name,
          ayahs: surah.ayahs,
          startAyah: ayah.number,
        ),
      ),
    );
  }

  /// كارت مشاركة الآية: الكارت بيتركّب بره الشاشة، بيتصوّر، وبعدها بيتشارك.
  Future<void> _shareAyahCard(Ayah ayah) async {
    final surah = widget.repository.surah(widget.surahIndex);
    if (surah == null) return;
    setState(() => _shareAyah = ayah);
    await WidgetsBinding.instance.endOfFrame;
    final Uint8List bytes = await captureWidget(_cardKey);
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_ayah.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: 'سورة ${surah.meta.name} · ${S.ayahWord} '
            '${arabicNumber(ayah.number)} · '
            '${Brand.appNameAr}',
      ),
    );
    if (!mounted) return;
    setState(() => _shareAyah = null);
  }

  /// نسخ الآية: بالنص المشكول كما في المصحف، أو من غير تشكيل للبحث واللصق.
  Future<void> _copyAyah(Ayah ayah, {required bool withDiacritics}) async {
    final String text =
        withDiacritics ? ayah.text : stripDiacritics(ayah.text);
    await Clipboard.setData(
      ClipboardData(
        text: '$text ﴿${arabicNumber(ayah.number)}﴾',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(S.ayahCopied),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  QuranNote? _noteFor(Ayah ayah) =>
      QuranNotes.get(widget.surahIndex, ayah.number);

  Color _markColour(AyahMark mark) {
    switch (mark) {
      case AyahMark.memorise:
        return const Color(0xFF2E7D32);
      case AyahMark.wird:
        return const Color(0xFFC9A227);
      case AyahMark.reflect:
        return const Color(0xFF1565C0);
    }
  }

  Future<void> _mark(Ayah ayah) async {
    await HapticFeedback.selectionClick();
    await widget.repository.saveMark(
      surah: widget.surahIndex,
      ayah: ayah.number,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${S.markSaved} · ${S.ayahWord} ${arabicNumber(ayah.number)}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final surah = widget.repository.surah(widget.surahIndex);

    if (surah == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final Color? paper = _tone.paper;
    final Color? ink = _tone.ink;
    return Stack(
      children: <Widget>[
        Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        title: Text(
          'سورة ${surah.meta.name}',
          style: textTheme.titleLarge?.copyWith(
            fontFamily: AppTheme.textFont,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: S.tajweedTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => TajweedScreen(
                  repository: widget.repository,
                  surahIndex: widget.surahIndex,
                ),
              ),
            ),
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: S.memModeTitle,
            onPressed: () => _memorise(
              widget.repository.surah(widget.surahIndex)!.ayahs.first,
            ),
            icon: const Icon(Icons.school_outlined),
          ),
          IconButton(
            tooltip: S.readerToneTitle,
            onPressed: _chooseTone,
            icon: const Icon(Icons.contrast_rounded),
          ),
          IconButton(
            tooltip: _autoScroll == null
                ? S.readerAutoScroll
                : S.readerAutoScrollStop,
            onPressed: _toggleAutoScroll,
            icon: Icon(
              _autoScroll == null
                  ? Icons.swipe_down_rounded
                  : Icons.pause_rounded,
            ),
          ),
          if (widget.audioOffline)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                avatar: Icon(
                  Icons.offline_pin_rounded,
                  size: 14,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                label: Text(
                  S.quranOfflineBadge,
                  style: textTheme.labelSmall,
                ),
              ),
            ),
          IconButton(
            tooltip: S.textSmaller,
            onPressed: () => setState(
              () => _fontSize = (_fontSize - 2).clamp(18, 40),
            ),
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: S.textBigger,
            onPressed: () => setState(
              () => _fontSize = (_fontSize + 2).clamp(18, 40),
            ),
            icon: const Icon(Icons.text_increase_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          itemCount: surah.ayahs.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              // ملف تنزيل بيحط البسملة في أول آية من كل سورة (ما عدا التوبة)،
              // فمفيش هيدر بسملة منفصل هنا — عرضها مرتين هيبقى غلط.
              return Column(
                children: <Widget>[
                  Container(
                    height: 1,
                    color: theme.dividerColor,
                    margin: const EdgeInsets.only(bottom: 16),
                  ),
                ],
              );
            }
            if (index == surah.ayahs.length + 1) {
              return Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Text(
                  S.quranNotice,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
              );
            }
            final ayah = surah.ayahs[index - 1];
            return InkWell(
              onTap: () => _ayahActions(ayah),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(text: ayah.text),
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: '\uFD3F${arabicNumber(ayah.number)}\uFD3E',
                            style: TextStyle(
                              fontFamily: AppTheme.textFont,
                              fontSize: _fontSize * 0.72,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppTheme.textFont,
                        fontSize: _fontSize,
                        height: 2.0,
                        color: ink ?? theme.colorScheme.onSurface,
                      ),
                    ),
                    if (_noteFor(ayah) != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          if (_noteFor(ayah)!.mark != null)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Icon(
                                Icons.circle,
                                size: 10,
                                color: _markColour(_noteFor(ayah)!.mark!),
                              ),
                            ),
                          if (_noteFor(ayah)!.text.isNotEmpty)
                            Icon(
                              Icons.sticky_note_2_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
        if (_shareAyah != null)
          ShareCardLayer(
            boundaryKey: _cardKey,
            child: AyahShareCard(
              surahName: surah.meta.name,
              ayahNumber: _shareAyah!.number,
              text: _shareAyah!.text,
            ),
          ),
      ],
    );
  }
}
