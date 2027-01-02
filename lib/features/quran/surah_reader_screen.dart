import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show Clipboard, ClipboardData, HapticFeedback;
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';


import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/screen_awake.dart';
import '../../core/settings_controller.dart';
import '../../core/storage.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'ayah_audio.dart';
import 'ayah_share_card.dart';
import 'quran_audio_player.dart';
import 'mushaf_page_composition.dart';
import 'qcf_page.dart';
import 'quran_navigation.dart';
import 'reciters.dart';
import 'memorisation_screen.dart';
import 'tajweed_screen.dart';
import 'mushaf_frame.dart';
import 'mushaf_highlight.dart';
import 'mushaf_ayah_overlay.dart';
import 'mushaf_image_ayahs.dart';
import 'mushaf_layout.dart';
import 'mushaf_ornament.dart';
import 'mushaf_page_images.dart';
import 'mushaf_ready_page.dart';
import 'mushaf_green_nav.dart';
import 'surah_index.dart';
import 'surah_index_screen.dart';
import 'mushaf_page_store.dart';
import 'mushaf_style.dart';
import 'quran_notes.dart';
import 'quran_repository.dart';
import 'tafsir.dart';
import 'tafsir_sheet.dart';
import '../../core/arabic_digits.dart';
import '../../core/arabic_text.dart';

/// قراءة سورة: النص العثماني كما هو، رقم كل آية، وعلامة قراءة تُحفظ.
/// ارتفاع الشريطين العايمين في وضع المصحف المصوّر (شريط علوي ٥٦ ومنيو سفلي ٧٥).
/// الصفحة بتقصّ من مساحتها قدهم لما يكونوا ظاهرين، فالترويسة ورقم الصفحة
/// ما يختفوش تحتهم.
const double kMushafChromeBottom = 86;

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.repository,
    required this.surahIndex,
    this.initialAyah,
    this.initialPage,
    this.audioOffline = false,
    this.player,
    this.recitation,
    this.reciterName,
    this.pageFontFamily,
    this.layout,
    this.rowMap,
    this.showFrame = true,
    this.showSideRail = true,
    this.startImmersive = true,
    this.style = MushafStyle.emerald,
  });

  /// اللغة البصرية للواجهة: الإطار والشريط والألوان.
  final MushafStyle style;

  final QuranRepository repository;
  /// رقم السورة (١..١١٤) — نفس الترقيم اللي في `QuranRepository.surah`.
  final int surahIndex;
  final int? initialAyah;

  /// صفحة تفتح عليها الشاشة (انتقال إلى صفحة من شريط القراءة).
  final int? initialPage;

  /// التلاوة الصوتية للسورة دي متنزّلة على الجهاز للتلاوة المختارة.
  final bool audioOffline;

  /// المشغّل والتلاوة المختارة: بيهم بنشغّل نطاقات الاستماع آية-آية.
  final QuranPlayer? player;
  final QuranRecitation? recitation;
  final String? reciterName;

  /// خط صفحات المصحف: بيتحدد من الاختبار أو من الإعدادات، وافتراضيًا خط التطبيق.
  final String? pageFontFamily;

  /// تخطيط الصفحات جاهزًا (للاختبار)، وإلا بيتحمّل من الأصول.
  final MushafLayout? layout;

  /// صفوف الصفحات المقيسة جاهزة (للاختبار)، وإلا بتتحمّل من الأصول.
  /// التحميل غير المتزامن بيتأخر أحيانًا عن أول إطار، والتظليل بيختفي؛
  /// الاختبار بيحقنها فيبقى حتمي.
  final MushafRowMap? rowMap;

  /// الإطار الزخرفي حوالين الصفحة. لما يتقفل، النص بياخد العرض كله للحواف
  /// والشريط السفلي بيفضل زي ما هو.
  final bool showFrame;

  /// الشريط الجانبي العايم جوه الإطار. ورا فلاج عشان لو طلع مزحوم يتقفل.
  final bool showSideRail;

  /// تبدأ الشاشة على الصفحة لوحدها من غير شريط التطبيق ولا الشريط السفلي.
  /// الصفحة الجاهزة شايلة شريطها ورقمها، فالوضع ده هو اللي بيملأ الشاشة.
  final bool startImmersive;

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

  /// خطوط صفحات QCF ونصوصها من الأصول. الصفحات اللي أصولها لسه مش متاحة
  /// بترجع للصورة/النص القديم من غير ما القارئ يحس بفرق.
  final QcfPageSource _qcfSource = AssetQcfPageSource();

  final ScrollController _scroll = ScrollController();
  final GlobalKey _cardKey = GlobalKey();
  final Map<int, GlobalKey> _pageKeys = <int, GlobalKey>{};
  final Map<int, TapGestureRecognizer> _taps = <int, TapGestureRecognizer>{};
  QuranNavigation? _nav;
  MushafLayout? _layout;

  /// كتلة النص المقيسة لكل صفحة، ولمس الآية على صفحة الصورة.
  MushafTextBlocks? _textBlocks;
  final Map<int, MushafPageShapes> _imageShapes = <int, MushafPageShapes>{};
  int _visiblePage = 1;
  // مقاس خط الصفحة محسوب على أوسع سطر في السورة كلها، مش في الصفحة الحالية،
  // عشان كل صفحات المصحف تطلع بنفس المقاس.
  double? _pageSizeCache;
  String _pageSizeKey = '';
  // ملء الشاشة: لمسة تخفي الشريطين، ولمسة ترجّعهم.
  late bool _immersive = widget.startImmersive;

  /// جدول بيانات الصفحات: الجزء والحزب واسم السورة لكل صفحة.
  MushafPagesMeta? _pagesMeta;

  /// أشرطة السور: مكان كل شريط واسمه.
  MushafBands? _bands;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pagesMeta != null) return;
    MushafPagesMeta.load(bundle: DefaultAssetBundle.of(context)).then(
      (MushafPagesMeta meta) {
        if (mounted) setState(() => _pagesMeta = meta);
      },
    );
    MushafBands.load(bundle: DefaultAssetBundle.of(context)).then(
      (MushafBands bands) {
        if (mounted) setState(() => _bands = bands);
      },
    );
  }

  /// بيانات الصفحة للشريط. لو الجدول لسه بيتحمّل، بنقع على اللي الشاشة
  /// تعرفه أصلًا من التنقّل بدل ما الشريط يفضل فاضي.
  MushafPageMeta _pageMeta(int page) {
    final MushafPageMeta? meta = _pagesMeta?.of(page);
    if (meta != null) return meta;
    final Surah? surah = widget.repository.surah(widget.surahIndex);
    return MushafPageMeta(
      page: page,
      juz: 1,
      hizb: 1,
      surahs: <int>[widget.surahIndex],
      names: <String>[surah?.meta.name ?? ''],
    );
  }
  // الشريط الجانبي: الوضع المختار، وعرضه المحجوز من نص الصفحة.
  int _railMode = 0;
  static const double _railWidth = 38;
  PageController? _pageController;
  int _pageControllerIndex = -1;
  int? _followedPage;
  double _fontSize = 26;
  Ayah? _shareAyah;

  /// صفوف الصفحات المقيسة، للتظليل على الصفحة المطبوعة.
  MushafRowMap? _rowMap;

  /// عدد تكرار الآية اللي الزرار بيلف عليه: ٣ ← ٥ ← ٧ ← ١٠.
  int _repeat = 3;

  int _nextRepeat() {
    const List<int> counts = <int>[3, 5, 7, 10];
    final int at = counts.indexOf(_repeat);
    setState(() => _repeat = counts[(at + 1) % counts.length]);
    return _repeat;
  }
  ReaderTone _tone = ReaderTone.day;
  Timer? _autoScroll;

  @override
  void initState() {
    super.initState();
    // مفتاح تلوين التجويد في ورقة «التجويد والمتشابهات» لازم يغيّر الصفحة
    // على طول، فبنسجل مستمع للإعدادات.
    SettingsController.instance.addListener(_onSettingsChanged);
    QuranNotes.load();
    if (widget.rowMap != null) {
      _rowMap = widget.rowMap;
    } else {
      MushafRowMap.load().then((MushafRowMap? m) {
        if (mounted && m != null) setState(() => _rowMap = m);
      });
    }
    final String? saved = AppStorage.getString(_toneKey);
    if (saved != null) {
      for (final ReaderTone t in ReaderTone.values) {
        if (t.name == saved) _tone = t;
      }
    }
    // القراءة نفسها سبب كافٍ إن الشاشة تفضل صاحية، إلا لو المستخدم قافل
    // الإعداد. المسكة دي بتتشال لوحدها لما نسيب الشاشة.
    if (ScreenAwake.readingEnabled) ScreenAwake.hold('reading');
    _scroll.addListener(_trackVisiblePage);
    widget.player?.addListener(_followPlayer);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
    QuranNavigation.load().then((QuranNavigation nav) {
      if (!mounted) return;
      setState(() {
        _nav = nav;
        // الصفحة الظاهرة تبدأ من أول صفحة فيها السورة، مش من ١. البقرة
        // بتبدأ في صفحة ٢، فالافتراضي ١ كان بيخلّي الفوتر يقول ١ والشريط
        // العلوي يقول ٢ في نفس الشاشة.
        final Surah? surah = widget.repository.surah(widget.surahIndex);
        if (surah != null && surah.ayahs.isNotEmpty) {
          _visiblePage = widget.initialPage ??
              _pageNumberForNumber(
                widget.initialAyah ?? surah.ayahs.first.number,
              );
        }
      });
    });
    if (widget.layout != null) {
      _layout = widget.layout;
      return;
    }
    MushafTextBlocks.load().then((MushafTextBlocks? blocks) {
      if (!mounted || blocks == null) return;
      setState(() => _textBlocks = blocks);
    });
    MushafLayout.load().then((MushafLayout? layout) {
      if (!mounted || layout == null) return;
      setState(() => _layout = layout);
    });
  }

  /// متابعة التلاوة: الصفحة اللي فيها الآية الجارية تتحرك لها تلقائيًا.
  ///
  /// الحركة على مستوى الصفحة، لأن الصفحة هي الوحدة اللي ليها موضع معروف
  /// في القائمة. التظليل نفسه على مستوى الآية، وهو مضبوط لأن التشغيل
  /// بملفات آية-آية.
  void _followPlayer() {
    final QuranPlayer? player = widget.player;
    final int? ayah = player?.currentAyah;
    if (player == null || ayah == null || !player.playing) return;
    final int page = _pageNumberForNumber(ayah);
    if (page == _followedPage) return;
    _followedPage = page;
    // الصفحات بقت أفقية: بننقل الصفحة نفسها بدل ما نمرّر قائمة.
    if (!mounted || page == _visiblePage) return;
    setState(() => _visiblePage = page);
  }

  int _pageNumberForNumber(int ayahNumber) {
    final QuranNavigation? nav = _nav;
    if (nav == null) return 1;
    int page = 1;
    for (final QuranNavPoint p in nav.pages) {
      if (p.surah < widget.surahIndex ||
          (p.surah == widget.surahIndex && p.ayah <= ayahNumber)) {
        page = p.index;
      } else {
        break;
      }
    }
    return page;
  }

  /// الصفحة الظاهرة: بنقيس آخر إطار صفحة لسه طرفه فوق في الشاشة.
  void _trackVisiblePage() {
    if (!_scroll.hasClients) return;
    int found = _visiblePage;
    for (final MapEntry<int, GlobalKey> entry in _pageKeys.entries) {
      final BuildContext? ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final RenderObject? box = ctx.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final double top = box.localToGlobal(Offset.zero).dy;
      if (top <= 150) {
        found = entry.key;
      } else {
        break;
      }
    }
    if (found != _visiblePage && mounted) {
      setState(() => _visiblePage = found);
    }
  }

  @override
  void dispose() {
    SettingsController.instance.removeListener(_onSettingsChanged);
    widget.player?.removeListener(_followPlayer);
    for (final TapGestureRecognizer tap in _taps.values) {
      tap.dispose();
    }
    _taps.clear();
    _autoScroll?.cancel();
    ScreenAwake.releaseAll();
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

  /// مستطيل تظليل الآية اللي بتتقرأ على الصفحة [pageNumber]، أو null.
  ///
  /// التظليل بيشتغل على الصفحة المطبوعة بس، وبيغطي السطر (أو السطور) اللي
  /// فيها الآية — مفيش تخمين لمكان الكلمة. الصفحات اللي قياسها تقديري
  /// مابيتحطلوهاش تظليل.
  Rect? _highlightRectFor(int pageNumber) {
    final QuranPlayer? player = widget.player;
    final MushafRowMap? rows = _rowMap;
    final MushafPage? page = _layout?.pages[pageNumber];
    final int? ayah = player?.currentAyah;
    if (player == null || rows == null || page == null || ayah == null) {
      return null;
    }
    if (player.surah != widget.surahIndex) return null;
    return highlightRectFor(rows: rows, page: page, ayah: ayah);
  }

  /// سرعة التلاوة بالأرقام العربية، زي ما بتتعرض في الشريط.
  String _speedLabel(double speed) {
    if (speed == 0.75) return '٠٫٧٥';
    if (speed == 1.25) return '١٫٢٥';
    if (speed == 1.5) return '١٫٥';
    return '١';
  }

  /// تمرير تلقائي بطيء لآخر الصفحة، والشاشة بتفضل صاحية طول ما هو شغّال.
  void _toggleAutoScroll() {
    if (_autoScroll != null) {
      _autoScroll!.cancel();
      setState(() => _autoScroll = null);
      ScreenAwake.release('autoscroll');
      return;
    }
    ScreenAwake.hold('autoscroll');
    setState(() {
      _autoScroll = Timer.periodic(const Duration(milliseconds: 250), (Timer t) {
        if (!_scroll.hasClients) return;
        final double max = _scroll.position.maxScrollExtent;
        final double next = (_scroll.offset + 6).clamp(0.0, max);
        if (next >= max) {
          t.cancel();
          setState(() => _autoScroll = null);
          ScreenAwake.release('autoscroll');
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

  /// أشكال الآيات على صفحة الصورة لهذه الصفحة (محسوبة مرة واحدة).
  List<MushafAyahShape> _imageShapesFor(int pageNumber) {
    final MushafTextBlocks? blocks = _textBlocks;
    final MushafPage? layoutPage = _layout?.pages[pageNumber];
    if (blocks == null || layoutPage == null) return const <MushafAyahShape>[];
    final Rect? box = blocks.boxFor(pageNumber);
    if (box == null) return const <MushafAyahShape>[];
    return _imageShapes.putIfAbsent(
      pageNumber,
      () => MushafImageAyahs.shapes(
        page: pageNumber,
        layout: layoutPage,
        inkBox: box,
      ),
    ).ayahs;
  }

  /// لمس آية على الصفحة المرسومة.
  ///
  /// رقم السورة جاي من الشكل نفسه لأن الصفحة ممكن يكون فيها أكتر من سورة
  /// (آخر صفحة فيها ٣ سور)، وساعتها رقم الآية لوحده ملتبس.
  void _openTappedAyah(MushafAyahShape? shape, int pageNumber) {
    if (shape == null) return;
    final int surahNumber = shape.surah ?? _pageMeta(pageNumber).surahs.first;
    final Surah? surah = widget.repository.surah(surahNumber);
    if (surah == null) return;
    Ayah? found;
    for (final Ayah a in surah.ayahs) {
      if (a.number == shape.ayah) {
        found = a;
        break;
      }
    }
    if (found == null) return;
    _ayahActions(found);
  }

  /// الطبعة اللي القارئ اختارها آخر مرة (٠ = الأولى).
  int _savedTafsirEdition() {
    final String? raw = AppStorage.getString(K.quranTafsirEdition);
    final int? n = raw == null ? null : int.tryParse(raw);
    if (n == null || n < 0 || n >= tafsirEditions.length) return 0;
    return n;
  }

  /// الشريط العلوي: مفتاح واحد بيفتح ورقة الإعدادات. الشريط كان فيه أربع
  /// أيقونات بتتزاحم على عرض ضيق وتتقص — العلاج إن اللي فيه يقل، مش إن
  /// المسافات تتظبط.
  Future<void> _openReaderSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: Text(S.readerToneTitle),
              onTap: () {
                Navigator.of(sheet).pop();
                _chooseTone();
              },
            ),
            ListTile(
              leading: const Icon(Icons.format_size_rounded),
              title: Text(S.textBigger),
              onTap: () {
                Navigator.of(sheet).pop();
                setState(() => _fontSize = (_fontSize + 2).clamp(18, 40));
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_fields_rounded),
              title: Text(S.textSmaller),
              onTap: () {
                Navigator.of(sheet).pop();
                setState(() => _fontSize = (_fontSize - 2).clamp(18, 40));
              },
            ),
            ListTile(
              leading: const Icon(Icons.color_lens_outlined),
              title: Text(S.tajweedTitle),
              onTap: () {
                Navigator.of(sheet).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => TajweedScreen(
                      repository: widget.repository,
                      surahIndex: widget.surahIndex,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(S.tafsirTitle),
              onTap: () {
                Navigator.of(sheet).pop();
                _ayahActions(_currentAyah());
              },
            ),
            ListTile(
              leading: Icon(
                _autoScroll == null
                    ? Icons.swipe_down_rounded
                    : Icons.pause_rounded,
              ),
              title: Text(
                _autoScroll == null ? S.readerAutoScroll : S.readerAutoScrollStop,
              ),
              onTap: () {
                Navigator.of(sheet).pop();
                _toggleAutoScroll();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// أول آية في الصفحة الظاهرة — اللي الشريط بيتكلم عنها.
  Ayah _currentAyah() {
    final Surah? surah = widget.repository.surah(widget.surahIndex);
    if (surah == null || surah.ayahs.isEmpty) {
      return const Ayah(number: 1, text: '');
    }
    for (final Ayah a in surah.ayahs) {
      if (_pageNumberForNumber(a.number) == _visiblePage) return a;
    }
    return surah.ayahs.first;
  }

  /// انتقال إلى صفحة: بيقبل أرقام عربية أو لاتينية، وبيودّي لصفحة في سورة
  /// تانية لو الرقم بره السورة اللي هو فيها.
  Future<void> _pageJump() async {
    final TextEditingController controller = TextEditingController();
    final int? page = await showDialog<int>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        title: const Text('انتقال إلى صفحة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(hintText: '١ .. ٦٠٤'),
          onSubmitted: (String value) =>
              Navigator.of(dialog).pop(_parsePage(value)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialog).pop(_parsePage(controller.text)),
            child: const Text('اذهب'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (page == null || !mounted) return;
    final Surah? surah = widget.repository.surah(widget.surahIndex);
    if (surah == null) return;
    final List<int> pages = <int>[
      for (final List<Ayah> block in _pagesOf(surah)) _pageNumberFor(block.first),
    ];
    if (pages.contains(page)) {
      setState(() => _visiblePage = page);
      final int index = pages.indexOf(page);
      if (_pageController?.hasClients ?? false) {
        _pageController!.jumpToPage(index);
      }
      return;
    }
    // صفحة بره السورة: بنفتح السورة اللي بتملكها على الصفحة دي.
    int target = 1;
    for (final MapEntry<int, int> e in surahStartPages.entries) {
      if (e.value <= page && e.key >= target) target = e.key;
    }
    if (target == widget.surahIndex) return;
    // push مش pushReplacement: الرجوع لازم يرجّعه للسورة اللي كان فيها،
    // مش لتاب القرآن.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => SurahReaderScreen(
          repository: widget.repository,
          surahIndex: target,
          initialPage: page,
          layout: _layout,
          style: widget.style,
          audioOffline: widget.audioOffline,
          player: widget.player,
          recitation: widget.recitation,
          reciterName: widget.reciterName,
        ),
      ),
    );
  }

  int? _parsePage(String raw) {
    final String western = raw
        .replaceAll('٠', '0').replaceAll('١', '1').replaceAll('٢', '2')
        .replaceAll('٣', '3').replaceAll('٤', '4').replaceAll('٥', '5')
        .replaceAll('٦', '6').replaceAll('٧', '7').replaceAll('٨', '8')
        .replaceAll('٩', '9');
    final int? n = int.tryParse(western.trim());
    if (n == null || n < 1 || n > 604) return null;
    return n;
  }

  /// فهرس السور: بيرجع رقم السورة، والشاشة بتفتحها.
  Future<void> _openSurahIndex() async {
    final int? chosen = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (BuildContext context) => SurahIndexScreen(
          repository: widget.repository,
          current: widget.surahIndex,
        ),
      ),
    );
    if (chosen == null || !mounted || chosen == widget.surahIndex) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => SurahReaderScreen(
          repository: widget.repository,
          surahIndex: chosen,
          layout: _layout,
          style: widget.style,
          audioOffline: widget.audioOffline,
          player: widget.player,
          recitation: widget.recitation,
          reciterName: widget.reciterName,
        ),
      ),
    );
  }

  /// مشاركة الصفحة: نص الآيات اللي عليها مع المرجع. الزرار كان بيفتح رسالة
  /// «قريبًا»، والقارئ مش عارف يشارك حاجة من المصحف.
  Future<void> _sharePage() async {
    final Surah? surah = widget.repository.surah(widget.surahIndex);
    if (surah == null) return;
    final List<Ayah> block = <Ayah>[
      for (final Ayah a in surah.ayahs)
        if (_pageNumberForNumber(a.number) == _visiblePage) a,
    ];
    if (block.isEmpty) return;
    final StringBuffer body = StringBuffer()
      ..write('سورة ${surah.meta.name} — صفحة ${arabicNumber(_visiblePage)}\n\n')
      ..write(block.map((Ayah a) => '${a.text} ﴿${arabicNumber(a.number)}﴾').join(' '))
      ..write('\n\n— من تطبيق رؤى');
    await SharePlus.instance.share(ShareParams(text: body.toString()));
  }

  /// الضغط على آية: تفسيرها أو حفظ علامة القراءة.
  Future<void> _ayahActions(Ayah ayah) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        // تسع خيارات مش بتسع على شاشة قصيرة: القائمة بتتحرك بدل ما تتقص،
        // وكان آخرها بيتقطع على أي شاشة أقل من ٨٠٠ بكسل.
        child: SingleChildScrollView(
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
              leading: const Icon(Icons.headphones_rounded),
              title: const Text(S.listenTitle),
              onTap: () => Navigator.of(context).pop('listen'),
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
            initialEdition: _savedTafsirEdition(),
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
    } else if (action == 'listen') {
      await _listen(ayah);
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

  /// نطاق استماع من الآية دي: آية / لآخر السورة / السورة / الصفحة / الجزء /
  /// مخصّص. بيمشي على مصدر صوت الآيات، والتلاوات غير المربوطة بتقول للمستخدم
  /// إن الاستماع ليها على مستوى السورة بدل ما تفضل ساكتة.
  Future<void> _listen(Ayah ayah, {bool askRange = false}) async {
    final QuranPlayer? player = widget.player;
    final QuranRecitation? recitation = widget.recitation;
    final surah = widget.repository.surah(widget.surahIndex);
    if (player == null || recitation == null || surah == null) return;
    if (!AyahAudio.supports(recitation.code)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(S.listenUnavailable),
            duration: const Duration(seconds: 4),
          ),
        );
      return;
    }

    final int last = surah.ayahs.length;
    // التشغيل المتتابع مفعّل افتراضيًا (قرار صاحب التطبيق): من الآية دي
    // لآخر السورة من غير ما نسأل. اللي عايز نطاق تاني بيدوس «نطاق تاني» في
    // الرسالة، أو يقفل الخيار من الإعدادات فيرجع للسؤال.
    if (!askRange && SettingsController.instance.sequentialPlayback) {
      await _playRange(
        player,
        recitation,
        surah.meta.name,
        AyahRange(surah: widget.surahIndex, from: ayah.number, to: last),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${S.listenSequentialStarted} ${arabicNumber(ayah.number)}',
            ),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: S.listenRangeAction,
              onPressed: () => _listen(ayah, askRange: true),
            ),
          ),
        );
      return;
    }
    final String? kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${S.listenTitle} · ${S.ayahWord} '
                  '${arabicNumber(ayah.number)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.looks_one_rounded),
              title: const Text(S.listenThisAyah),
              onTap: () => Navigator.of(context).pop('ayah'),
            ),
            ListTile(
              leading: const Icon(Icons.south_rounded),
              title: const Text(S.listenToEnd),
              onTap: () => Navigator.of(context).pop('toEnd'),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text(S.listenWholeSurah),
              onTap: () => Navigator.of(context).pop('surah'),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_rounded),
              title: const Text(S.listenPage),
              onTap: () => Navigator.of(context).pop('page'),
            ),
            ListTile(
              leading: const Icon(Icons.view_agenda_rounded),
              title: const Text(S.listenJuz),
              onTap: () => Navigator.of(context).pop('juz'),
            ),
            ListTile(
              leading: const Icon(Icons.grid_view_rounded),
              title: const Text(S.listenRub),
              onTap: () => Navigator.of(context).pop('rub'),
            ),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text(S.listenCustom),
              onTap: () => Navigator.of(context).pop('custom'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                S.listenWithinSurahNote,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.6,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;

    AyahRange? range;
    switch (kind) {
      case 'ayah':
        range = AyahRange(
          surah: widget.surahIndex,
          from: ayah.number,
          to: ayah.number,
        );
        break;
      case 'toEnd':
        range = AyahRange(
          surah: widget.surahIndex,
          from: ayah.number,
          to: last,
        );
        break;
      case 'surah':
        range = AyahRange(surah: widget.surahIndex, from: 1, to: last);
        break;
      case 'page':
        {
          final QuranNavigation nav = await QuranNavigation.load();
          range = AyahRange(
            surah: widget.surahIndex,
            from: ayah.number,
            to: _blockEnd(nav.pages, ayah.number, last),
          );
        }
        break;
      case 'juz':
        {
          final QuranNavigation nav = await QuranNavigation.load();
          range = AyahRange(
            surah: widget.surahIndex,
            from: ayah.number,
            to: _juzEnd(nav, ayah.number, last),
          );
        }
        break;
      case 'rub':
        {
          final QuranNavigation nav = await QuranNavigation.load();
          range = AyahRange(
            surah: widget.surahIndex,
            from: ayah.number,
            to: rubEndFor(
              nav.rubs,
              surah: widget.surahIndex,
              ayah: ayah.number,
              last: last,
            ),
          );
        }
        break;
      case 'custom':
        {
          final AyahRange? custom = await _customRange(ayah, last);
          if (custom == null) return;
          range = custom;
        }
        break;
    }
    if (range == null || !range.isValid) return;
    await _playRange(player, recitation, surah.meta.name, range);
  }

  /// آخر آية في نفس الصفحة: بداية الصفحة اللي بعدها ناقص واحد.
  int _blockEnd(List<QuranNavPoint> points, int ayah, int last) {
    int start = 1;
    int end = last;
    for (int i = 0; i < points.length; i++) {
      final QuranNavPoint p = points[i];
      if (p.surah != widget.surahIndex) continue;
      if (p.ayah <= ayah && p.ayah >= start) start = p.ayah;
      if (p.ayah > ayah) {
        end = p.ayah - 1;
        break;
      }
    }
    return end.clamp(start, last);
  }

  /// آخر آية في الجزء: الجزء بيبدأ عند كل حزب فردي (١، ٣، ٥…)، والحزب
  /// نص الجزء، فبداية الجزء اللي بعدنا هي بداية الحزب الفردي اللي بعده.
  int _juzEnd(QuranNavigation nav, int ayah, int last) {
    for (final QuranNavPoint h in nav.hizbs) {
      // بدايات الأجزاء هي الأحزاب الفردية: ١، ٣، ٥… والحزب نص الجزء.
      if (!h.index.isOdd) continue;
      if (h.surah == widget.surahIndex && h.ayah > ayah) {
        return (h.ayah - 1).clamp(1, last);
      }
      if (h.surah > widget.surahIndex) return last;
    }
    return last;
  }

  Future<AyahRange?> _customRange(Ayah ayah, int last) async {
    final TextEditingController from =
        TextEditingController(text: '${ayah.number}');
    final TextEditingController to =
        TextEditingController(text: '${ayah.number}');
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.listenCustom),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: from,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: S.listenFrom),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: to,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: S.listenTo),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.save),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    final int a = int.tryParse(arabicToInt(from.text.trim())) ?? 0;
    final int b = int.tryParse(arabicToInt(to.text.trim())) ?? 0;
    if (a < 1 || b < a) return null;
    return AyahRange(
      surah: widget.surahIndex,
      from: a,
      to: b.clamp(a, last),
    );
  }

  Future<void> _playRange(
    QuranPlayer player,
    QuranRecitation recitation,
    String surahName,
    AyahRange range, {
    int repeat = 1,
  }) async {
    final List<String>? urls =
        await AyahAudio.urlsFor(recitation.code, widget.surahIndex);
    if (urls == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(S.listenUnavailable)));
      return;
    }
    final AyahQueue queue = buildAyahQueue(range: range, urls: urls, repeat: repeat);
    if (queue.isEmpty) return;
    await player.playRange(
      recitation.code,
      surah: widget.surahIndex,
      surahName: surahName,
      reciterName: widget.reciterName ?? recitation.riwayah,
      urls: queue.urls,
      ayahs: queue.ayahs,
    );
  }

  /// شريط صغير تحت القراءة: الآية اللي بتتقرأ، تشغيل/إيقاف، وتكرارها.
  /// كارت القارئ: دائرة ذهبية بحروف الاسم الأولى، بلا صورة شخصية.
  ///
  /// مفيش عندنا حقوق صورة أي شيخ، فالكارت بيحمل الاسم والحروف الأولى فقط.
  Widget _reciterCard(ThemeData theme, int? ayah) {
    final String name = widget.reciterName ?? widget.recitation?.riwayah ?? '';
    final List<String> words = name
        .split(RegExp(r'\s+'))
        .where((String w) => w.trim().isNotEmpty)
        .toList();
    final String initials = words.isEmpty
        ? '﷽'
        : words.take(2).map((String w) => w.substring(0, 1)).join();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: <Color>[
                  theme.colorScheme.secondary.withValues(alpha: 0.95),
                  theme.colorScheme.secondary.withValues(alpha: 0.55),
                ],
              ),
            ),
            child: Text(
              initials,
              style: theme.textTheme.labelMedium?.copyWith(
                fontFamily: AppTheme.textFont,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 96),
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listenBar() {
    final QuranPlayer? player = widget.player;
    final QuranRecitation? recitation = widget.recitation;
    if (player == null || recitation == null) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: player,
      builder: (BuildContext context, Widget? child) {
        if (!player.isRange || player.surah != widget.surahIndex) {
          return const SizedBox.shrink();
        }
        final ThemeData theme = Theme.of(context);
        final int? ayah = player.currentAyah;
        return Material(
          color: theme.colorScheme.surfaceContainerHighest,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: player.playing ? S.quranPause : S.quranListen,
                    onPressed: player.toggle,
                    icon: Icon(
                      player.playing
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_fill_rounded,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  _reciterCard(theme, ayah),
                  Expanded(
                    child: Text(
                      ayah == null
                          ? S.listenPlaying
                          : '${S.ayahWord} ${arabicNumber(ayah)}',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // سرعة التلاوة: ٠٫٧٥ / ١ / ١٫٢٥ / ١٫٥ — الضغط بيلف بينهم،
                  // والحفظ بيبدأ من الأبطأ.
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(40, 32),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        player.setSpeed(nextRecitationSpeed(player.speed)),
                    child: Text(
                      '×${_speedLabel(player.speed)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // فاصل السكوت بين الآيات: بدون / ثانيتان / خمس ثوانٍ.
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 32),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () =>
                        player.setAyahGap(nextAyahGap(player.ayahGap)),
                    child: Text(
                      player.ayahGap == AyahGap.none
                          ? S.listenGapNone
                          : player.ayahGap.labelAr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  // التكرار بقى زرار واحد بيلف على ٣ / ٥ / ٧ / ١٠ — أربع
                  // أزرار + لافتة كانوا بيعملوا طفح في الصف على عرض ١٠٨٠.
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 32),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: ayah == null
                        ? null
                        : () {
                            final int next = _nextRepeat();
                            _playRange(
                              player,
                              recitation,
                              widget.repository
                                      .surah(widget.surahIndex)
                                      ?.meta
                                      .name ??
                                  '',
                              AyahRange(
                                surah: widget.surahIndex,
                                from: ayah,
                                to: ayah,
                              ),
                              repeat: next,
                            );
                          },
                    child: Text(
                      '×${arabicNumber(_repeat)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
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

  /// آيات السورة مقسومة على صفحات المصحف (٦٠٤ صفحة) من فهرس التنقّل.
  List<List<Ayah>> _pagesOf(Surah surah) {
    final QuranNavigation? nav = _nav;
    final List<int> starts = <int>[1];
    if (nav != null) {
      for (final QuranNavPoint page in nav.pages) {
        if (page.surah == widget.surahIndex && page.ayah > 1) {
          starts.add(page.ayah);
        }
      }
    }
    final List<List<Ayah>> out = <List<Ayah>>[];
    for (int i = 0; i < starts.length; i++) {
      final int from = starts[i];
      final int to = i + 1 < starts.length ? starts[i + 1] - 1 : surah.ayahs.length;
      final List<Ayah> block = <Ayah>[
        for (final Ayah ayah in surah.ayahs)
          if (ayah.number >= from && ayah.number <= to) ayah,
      ];
      if (block.isNotEmpty) out.add(block);
    }
    return out.isEmpty ? <List<Ayah>>[surah.ayahs] : out;
  }

  int _pageNumberFor(Ayah ayah) {
    final QuranNavigation? nav = _nav;
    if (nav == null) return 1;
    int page = 1;
    for (final QuranNavPoint p in nav.pages) {
      if (p.surah < widget.surahIndex ||
          (p.surah == widget.surahIndex && p.ayah <= ayah.number)) {
        page = p.index;
      } else {
        break;
      }
    }
    return page;
  }

  int _indexAt(List<QuranNavPoint> points, Ayah ayah) {
    int found = 1;
    for (final QuranNavPoint p in points) {
      if (p.surah < widget.surahIndex ||
          (p.surah == widget.surahIndex && p.ayah <= ayah.number)) {
        found = p.index;
      } else {
        break;
      }
    }
    return found;
  }

  /// سطر الشريط العلوي: الجزء والحزب والربع والصفحة للآية اللي فوق.
  /// سطر التذييل الرفيع تحت الإطار: اسم السورة يمين، رقم الصفحة في النص،
  /// والجزء والحزب والربع شمال. الأرقام من `assets/quran/navigation.json`
  /// (Quran.com API v4 metadata) — مش مخترعة ولا محسوبة باليد.
  /// زرار لسه ما اتعملش: بيقول «قريبًا» بدل ما يودّي مكان تاني.
  /// هل المستخدم قافل تلوين التجويد؟ ساعتها بنعرض النسخة العادية.
  bool get _plainPages => !SettingsController.instance.tajweedColours;

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  /// صفحة عادية مش متنزّلة: بننزّلها في الخلفية والصفحة الملوّنة بتفضل
  /// معروضة — مفيش شاشة بيضا في نص القراءة.
  void _ensurePlainPage(int page) {
    if (!_plainPages) return;
    if (MushafPageStore.fileFor(page, plain: true) != null) return;
    MushafPageStore.ensurePlainPage(page).then((bool ok) {
      if (ok && mounted) setState(() {});
    });
  }

  Widget _footerLine(
    BuildContext context,
    String surahName,
    int pageNumber,
    Ayah firstVisible,
    Color? paper,
  ) {
    final ThemeData theme = Theme.of(context);
    final QuranNavigation? nav = _nav;
    final int hizb = nav == null ? 0 : _indexAt(nav.hizbs, firstVisible);
    final int rub = nav == null ? 0 : _indexAt(nav.rubs, firstVisible);
    final int juz = hizb == 0 ? 0 : (hizb + 1) ~/ 2;
    final Color ink = theme.brightness == Brightness.dark
        ? const Color(0xFF9DBFA8)
        : const Color(0xFF0E4A36);
    final TextStyle side = TextStyle(
      fontFamily: AppTheme.textFont,
      fontSize: 11,
      height: 1.1,
      color: ink.withValues(alpha: 0.78),
      fontWeight: FontWeight.w600,
    );
    final TextStyle centre = side.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: ink,
    );
    return Container(
      height: 26,
      color: paper,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: <Widget>[
          Flexible(
            child: Text(
              'سورة $surahName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: side,
            ),
          ),
          const Spacer(),
          Text(arabicNumber(pageNumber), style: centre),
          const Spacer(),
          Flexible(
            child: Text(
              nav == null
                  ? ''
                  : '${S.quranJuz} ${arabicNumber(juz)} · ${S.quranHizb} '
                      '${arabicNumber(hizb)} · ${S.quranRub} ${arabicNumber(rub)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: side,
            ),
          ),
        ],
      ),
    );
  }

  String _navLine(Ayah ayah) {
    final QuranNavigation? nav = _nav;
    if (nav == null) return '';
    final int hizb = _indexAt(nav.hizbs, ayah);
    final int rub = _indexAt(nav.rubs, ayah);
    final int juz = (hizb + 1) ~/ 2;
    return '${S.quranJuz} ${arabicNumber(juz)} · ${S.quranHizb} '
        '${arabicNumber(hizb)} · ${S.quranRub} ${arabicNumber(rub)} · '
        '${S.quranPage} ${arabicNumber(_pageNumberFor(ayah))}';
  }

  TapGestureRecognizer _tapFor(Ayah ayah) {
    return _taps.putIfAbsent(
      ayah.number,
      () => TapGestureRecognizer()..onTap = () => _ayahActions(ayah),
    );
  }

  /// نص الصفحة كنص واحد متصل مبرَّر، بفواصل آيات مزخرفة.
  List<InlineSpan> _spans(List<Ayah> page, ThemeData theme, Color? ink) {
    final Color gold = theme.colorScheme.secondary;
    final int? current = widget.player?.currentAyah;
    final List<InlineSpan> spans = <InlineSpan>[];
    for (final Ayah ayah in page) {
      final QuranNote? note = _noteFor(ayah);
      final bool playing = current == ayah.number;
      spans.add(
        TextSpan(
          text: '${ayah.text} ',
          recognizer: _tapFor(ayah),
          style: TextStyle(
            backgroundColor: playing ? gold.withValues(alpha: 0.16) : null,
            decoration: note != null && note.text.isNotEmpty
                ? TextDecoration.underline
                : null,
            decorationColor: gold.withValues(alpha: 0.6),
          ),
        ),
      );
      spans.add(
        TextSpan(
          text: '\uFD3F${arabicNumber(ayah.number)}\uFD3E ',
          style: TextStyle(
            fontSize: _fontSize * 0.66,
            color: note?.mark != null ? _markColour(note!.mark!) : gold,
          ),
        ),
      );
    }
    return spans;
  }

  /// جسم الصفحة: تخطيط سطور من QUL لو موجود، وإلا نص مبرَّر واحد.
  Widget _pageBody(List<Ayah> page, int pageNumber, ThemeData theme, Color? ink) {
    final MushafPage? layoutPage = _layout?.pages[pageNumber];
    if (layoutPage == null) {
      return Text.rich(
        TextSpan(children: _spans(page, theme, ink)),
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: AppTheme.textFont,
          fontSize: _fontSize,
          height: 2.0,
          color: ink ?? theme.colorScheme.onSurface,
        ),
      );
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = _pageFontSize(constraints.maxWidth);
        // شبكة ثابتة من ١٥ خانة، من فوق لتحت، ونفس ارتفاع السطر في كل
        // صفحة: خانة = ارتفاع الصفحة ÷ ١٥. الصفحة اللي أسطرها أقل (زي
        // صفحة ٢، ٨ أسطر) بتسيب الفراغ تحت، مش بتتوسّط ومش بتتفرّق.
        final double pitch = constraints.maxHeight / 15.0;
        final List<MushafLine> lines = layoutPage.lines;
        // سطر اسم السورة في التخطيط بيقع آخر الصفحة اللي قبل بداية السورة
        // (النور: آخر سطر في ٣٤٩)، فالصفحة اللي بتبدأ بسورة بيبان فيها
        // الاسم برضه — الصفحة الواحدة بتتقري لوحدها.
        final bool opensSurah =
            lines.isNotEmpty && lines.first.isBasmallah;
        // كل سطر في خانته برقمه في mushaf_layout.json، من غير أي إزاحة.
        final List<Widget> slots =
            List<Widget>.filled(15, const SizedBox.shrink());
        for (int i = 0; i < lines.length && i < 15; i++) {
          final MushafLine line = lines[i];
          slots[i] = line.isSurahName
              ? _surahHeader(line.surahNumber, size, pitch)
              : line.isBasmallah
                  ? _basmallahLine(theme, ink, size, pitch)
                  : _lineWidget(line, theme, ink, size, pitch);
        }
        if (opensSurah) {
          // الخرطوشة والبسملة في خانة واحدة، عشان الخانة الـ١٥ تفضل هي هي
          // في كل الصفحات وارتفاع السطر ما يتغيّرش.
          slots[0] = Column(
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              SizedBox(
                height: pitch * 0.68,
                child: _surahHeader(widget.surahIndex, size, pitch * 0.68),
              ),
              SizedBox(
                height: pitch * 0.32,
                child: Center(
                  child: _basmallahLine(
                      theme, ink, pitch * 0.24, pitch * 0.24),
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < 15; i++)
              SizedBox(
                key: ValueKey<String>('mushaf-slot-$pageNumber-$i'),
                height: pitch,
                child: Center(child: slots[i]),
              ),
          ],
        );
      },
    );
  }

  /// كونترولر الصفحات: بيتعمل مرة، ولو الصفحة المطلوبة اتغيّرت بنقفز ليها.
  PageController _controllerFor(int index) {
    final PageController? existing = _pageController;
    if (existing == null) {
      _pageController = PageController(initialPage: index);
      _pageControllerIndex = index;
      return _pageController!;
    }
    if (_pageControllerIndex != index) {
      _pageControllerIndex = index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (existing.hasClients) existing.jumpToPage(index);
      });
    }
    return existing;
  }

  /// مقاس خط واحد للمصحف كله: بنقيس أوسع سطر في الـ٦٠٤ صفحة ونصغّر عليه.
  /// المقاس لازم يبقى واحد في المصحف كله زي المطبوع، مش لكل سورة ولا لكل صفحة.
  double _pageFontSize(double width) {
    final String family = widget.pageFontFamily ?? AppTheme.textFont;
    final String key = '$family|${width.round()}|'
        '${_fontSize.toStringAsFixed(2)}|${_layout == null}';
    final double? cached = _pageSizeCache;
    if (cached != null && key == _pageSizeKey) return cached;
    final MushafLayout? layout = _layout;
    if (layout == null) return _fontSize;
    final double screen = MediaQuery.sizeOf(context).height;
    final double height = (screen - 220).clamp(240.0, 2400.0);
    double size = _fontSize;
    final double heightCap = (height - 30) / (1.9 * 15);
    if (heightCap > 0 && size > heightCap) size = heightCap;
    double widest = 0;
    for (final MushafPage page in layout.pages.values) {
      for (final MushafLine line in page.lines) {
        final double lineWidth = _lineWidth(line, size, family);
        if (lineWidth > widest) widest = lineWidth;
      }
    }
    if (widest > width && widest > 0) size = size * width / widest;
    _pageSizeCache = size;
    _pageSizeKey = key;
    return size;
  }

  /// ترويسة السورة في مكانها جوه الصفحة (سطر `surah_name` في التخطيط).
  Widget _surahHeader(int? surahNumber, double size, [double? pitch]) {
    final int index = surahNumber ?? widget.surahIndex;
    final Surah? surah = widget.repository.surah(index);
    if (surah == null) return const SizedBox.shrink();
    // في صفحة المصحف الخرطوشة بتقعد في خانة سطر واحدة، فبتتضغط.
    // FittedBox ما ينفعش هنا: بيدي الـRow جوه الخرطوشة عرض غير محدود
    // وExpanded بينفجر.
    final bool tight = pitch != null;
    return SurahCartouche(
      name: surah.meta.name,
      ayahCount: surah.meta.ayas,
      isMeccan: surah.meta.isMeccan,
      surahNumber: widget.surahIndex,
      compact: tight,
      slotHeight: pitch,
    );
  }

  /// البسملة في مكانها جوه الصفحة (سطر `basmallah` في التخطيط).
  ///
  /// النص من مصحفنا نفسه (أول آية في الفاتحة)، مش مكتوب هنا.
  Widget _basmallahLine(
      ThemeData theme, Color? ink, double size, [double? pitch]) {
    final Surah? fatiha = widget.repository.surah(1);
    final String? text = (fatiha == null || fatiha.ayahs.isEmpty)
        ? null
        : fatiha.ayahs.first.text;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size * 0.1),
      child: Text(
        text,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontFamily: widget.pageFontFamily ?? AppTheme.textFont,
          fontSize: size,
          height: pitch == null ? 1.9 : (pitch / size).clamp(1.0, 2.5),
          color: ink ?? theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  /// عرض الكلمة عند مقاس مرجعي (١٠٠). القياس بالـTextPainter غالي، فبنعمله
  /// مرة واحدة لكل كلمة فريدة ونستخدم الناتج لكل المقاسات بالنسبة.
  static final Map<String, double> _wordWidthCache = <String, double>{};

  double _wordWidth(String text, String family, String? familyOverride) {
    final String key = '${familyOverride ?? family}|$text';
    final double? cached = _wordWidthCache[key];
    if (cached != null) return cached;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: familyOverride ?? family,
          fontSize: 100,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    _wordWidthCache[key] = painter.width;
    return painter.width;
  }

  /// عرض السطر الطبيعي بالمقاس ده — من غير قياس جديد لو الكلمة اتقاست قبل كده.
  double _lineWidth(MushafLine line, double size, String family) {
    double total = 0;
    for (final MushafWord word in line.words) {
      total += _wordWidth(word.text, family, null) * size / 100 + size * 0.08;
      final int? ayahNumber = word.ayah;
      if (ayahNumber != null) {
        total += _wordWidth(
              '\uFD3F${arabicNumber(ayahNumber)}\uFD3E',
              family,
              'Amiri',
            ) *
                size /
                100 +
            size * 0.08;
      }
    }
    return total;
  }

  /// سطر مطبوع: الكلمات موزّعة على عرض الصفحة، ورقم الآية مزخرف.
  Widget _lineWidget(
      MushafLine line, ThemeData theme, Color? ink, double size,
      [double? pitch]) {
    final Color gold = theme.colorScheme.secondary;
    final TextStyle wordStyle = TextStyle(
      fontFamily: widget.pageFontFamily ?? AppTheme.textFont,
      fontSize: size,
      // ارتفاع السطر مشغول من خانته في الصفحة، مش رقم ثابت: كده ١٥ سطر
      // بيدخلوا في الارتفاع المتاح بدل ما يطفحوا.
      height: pitch == null ? 1.9 : (pitch / size).clamp(1.05, 3.0),
      color: ink ?? theme.colorScheme.onSurface,
    );
    final List<Widget> parts = <Widget>[];
    for (final MushafWord word in line.words) {
      final int? ayahNumber = word.ayah;
      final QuranNote? note = ayahNumber == null
          ? null
          : QuranNotes.get(widget.surahIndex, ayahNumber);
      final bool playing = ayahNumber != null && widget.player?.currentAyah == ayahNumber;
      parts.add(
        // fit: loose — الكلمة تاخد عرضها الطبيعي، والمساحة الفاضية تتوزّع
        // بين الكلمات. من غير كده كل كلمة بتاخد flex متساوي، فالكلمة الطويلة
        // بتتكسّر جوه خانتها (الْكِتَابُ → الْكِتَـ + بُ) والسطر بيطلع مفكّك.
        Flexible(
          fit: FlexFit.loose,
          child: GestureDetector(
            onTap: ayahNumber == null ? null : () => _ayahActionsOf(ayahNumber),
            child: Text(
              word.text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: wordStyle.copyWith(
                backgroundColor: playing ? gold.withValues(alpha: 0.16) : null,
                decoration: note != null ? TextDecoration.underline : null,
                decorationColor: gold.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      );
      if (ayahNumber != null) {
        // وردة رقم الآية: شكل زخرفي والرقم جواه بحجم مقروء من بعيد.
        parts.add(
          Baseline(
            baseline: size * 0.42,
            baselineType: TextBaseline.alphabetic,
            child: AyahRosette(number: ayahNumber, size: size * 0.9),
          ),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        textDirection: TextDirection.rtl,
        // خط أساس واحد لكل كلمات السطر. من غيره كل كلمة بتقف على ارتفاع
        // حسب صندوقها، والسطر بيطلع مبعثر رأسيًا بدل ما يبقى سطر مطبوع.
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: line.centered
            ? MainAxisAlignment.center
            : MainAxisAlignment.spaceBetween,
        children: parts,
      ),
    );
  }

  /// لمس كلمة في سطر مطبوع بيفتح أدوات الآية اللي بتنتهي عنده.
  void _ayahActionsOf(int ayahNumber) {
    final Surah? surah = widget.repository.surah(widget.surahIndex);
    if (surah == null) return;
    for (final Ayah ayah in surah.ayahs) {
      if (ayah.number == ayahNumber) {
        _ayahActions(ayah);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final surah = widget.repository.surah(widget.surahIndex);

    if (surah == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // الصفحة الجاهزة ورقتها جوه الصورة، فورق الشاشة لازم يطابقها بالظبط
    // عشان الحد بين الصورة والشاشة ما يبانش. الوضع الليلي هو اللي بيختار.
    // أرضية الشاشة حوالين الصفحة لازم تكون ورق الصفحة نفسه (أبيض)، مش
    // ورق الوضع الليلي: الصفحة المطبوعة ورقتها بيضا، وأي فرق بين الاتنين
    // بيبان شريط أسود أو رمادي فوق الصفحة وتحتها على الجهاز.
    // الأرضية حوالين الصفحة: لما الصفحة صورة مطبوعة، الورق جواها. اللي
    // حوالينها هو أرضية اللغة البصرية المختارة — ولو حطينا الورق الأبيض
    // هنا كمان، التلات لغات بيطلعوا نفس الشاشة بالظبط والاختيار مش بيفرق.
    final Color? paper = pageImagesAvailable
        ? (theme.brightness == Brightness.dark
            ? Color.lerp(widget.style.ground, const Color(0xFF000000), 0.55)!
            : widget.style.ground)
        : _tone.paper;
    final Color? ink = _tone.ink;
    final List<List<Ayah>> pages = _pagesOf(surah);
    // أرقام الصفحات مش بالضرورة ١..ن: البقرة أول صفحة فيها رقمها ٢. فبنطابق
    // رقم الصفحة الظاهرة على أرقام البلوكات بدل ما نعتبره فهرسًا.
    final List<int> pageNumbers = <int>[
      for (final List<Ayah> block in pages) _pageNumberFor(block.first),
    ];
    int pageIndex = pageNumbers.indexOf(_visiblePage);
    if (pageIndex < 0) pageIndex = 0;
    final Ayah firstVisible = pages[pageIndex].first;


    final PreferredSizeWidget appBarWidget = AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  color: widget.style.barColor.withValues(alpha: 0.84),
                ),
              ),
            ),
            foregroundColor: widget.style.barText,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            titleSpacing: 6,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'سورة ${surah.meta.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontFamily: AppTheme.textFont,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _navLine(firstVisible),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              // مفتاح واحد: الشريط كله بقى سكة خروج واسم ومفتاح إعدادات.
              // كل خيار جوه الورقة مكتوب باسمه، مش أيقونة تتخمّن.
              IconButton(
                tooltip: 'إعدادات القراءة',
                onPressed: _openReaderSettings,
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          );

    final Widget navBarWidget = Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _listenBar(),
              MushafGreenNav(
                style: widget.style,
                pageNumber: _visiblePage,
                progress: pages.length <= 1
                    ? 0
                    : (pageIndex / (pages.length - 1)).clamp(0.0, 1.0),
                onPrevious: () => _controllerFor(pageIndex).previousPage(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOut,
                    ),
                onNext: () => _controllerFor(pageIndex).nextPage(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOut,
                    ),
                onPlay: () => _listen(pages[pageIndex].first),
                onBookmark: () => _mark(pages[pageIndex].first),
                onPageJump: _pageJump,
                onShare: _sharePage,
                onSurahIndex: _openSurahIndex,
              ),
            ],
          );

    if (_plainPages) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _ensurePlainPage(_visiblePage));
    }

    return Stack(
      children: <Widget>[
        Scaffold(
          backgroundColor: paper,
          // مفيش AppBar خالص: الإطار بيملا الشاشة من فوق لتحت زي ما سيد طلب،
          // والأشرطة بتظهر عايمة فوق الصفحة عند اللمس وبتختفي باللمة اللي بعدها.
          extendBody: true,
          body: SafeArea(
            top: false,
            bottom: true,
            // الصفحة المطبوعة شريط السورة على أولها، والشريطين عايمين فوقها.
            // فلو الشريط ظاهر والصفحة واخدة الشاشة كلها، الترويسة بتختفي تحته.
            // بنقصّ من المساحة المتاحة للصفحة قد الشريطين بالظبط، فالترويسة
            // تفضل كاملة ورقم الصفحة يفضل باين، وبيرجع زي ما هو لما يختفوا.
            child: Padding(
              // شريط الحالة لازم يتخصم دايمًا: ترويسة الصفحة المطبوعة (الجزء
              // والحزب) بتقع في أول ٤٢ بكسل من الصفحة، فلو الصفحة بدأت من
              // تحت شريط الحالة على طول، الترويسة بتتقص. والمساحة السفلية
              // بتتخصم بس لما الشريط السفلي ظاهر.
              // المساحة دي ثابتة مهما كانت الأشرطة ظاهرة أو مخفية: اللمسة
              // بتخفي الأشرطة وخلاص. قبل كده كانت بتتغيّر مع اللمسة، فالصفحة
              // كانت بتكبر وتصغر مع كل لمسة — والمستخدم شاف ده «الآيات بتصغر
              // لما أضغط».
              // الأشرطة عايمة فوق الصفحة، مش بتاخد مساحة منها: أي مساحة
              // محجوزة بتصغّر الصفحة، والصفحة لازم تملأ إطارها ١٠٨٠×٢٣٠٧.
              // المساحة الوحيدة المحجوزة هي شريط الحالة، عشان ترويسة الصفحة
              // (الجزء والحزب) ما تتقصش.
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top,
              ),
              child: Column(
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _immersive = !_immersive),
              child: PageView.builder(
                controller: _controllerFor(pageIndex),
                // تمرير متصل زي مرجع المستخدم: الشريط بيمشي مع الإصبع
                // من غير ما يقفز صفحة-صفحة.
                pageSnapping: false,
                itemCount: pages.length,
                onPageChanged: (int index) {
                  setState(() => _visiblePage = pageNumbers[index]);
                  // الصفحة والتي قبلها والتي بعدها بس.
                  precacheMushafPages(context, pageNumbers[index]);
                },
                itemBuilder: (BuildContext context, int index) {
                  final List<Ayah> page = pages[index];
                  final int pageNumber = pageNumbers[index];
                  return MushafPageView(
                    key: _pageKeys.putIfAbsent(pageNumber, () => GlobalKey()),
                    style: widget.style,
                    pageNumber: pageNumber,
                    bare: pageImagesAvailable,
                    // الصورة بتحمل إطارها المطبوع: مفيش إطار من عندنا عليها،
                    // فالفلاج مالوش معنى هنا ومش بنمرّره. الرسم من النص هو
                    // اللي الفلاج بيفرق معاه.
                    showFrame: pageImagesAvailable || widget.showFrame,
                    // الشريط الجانبي عايم فوق الصفحة كمان، مش بيحجز من عرضها.
                    reservedRight: 0,
                    header: (index == 0 && _layout?.pages[pageNumber] == null)
                        ? SurahCartouche(
                            name: surah.meta.name,
                            ayahCount: surah.meta.ayas,
                            isMeccan: surah.meta.isMeccan,
                            surahNumber: widget.surahIndex,
                          )
                        : null,
                    // الصورة هي الصفحة لما المصدر يوصل؛ لحد ساعتها الرسم
                    // من النص شغال زي ما هو.
                    // خط صفحة QCF لو موجود على الجهاز؛ غير كده الصورة/النص
                    // القديم. الانتقال صفحة بصفحة من غير ما حد يتكسر.
                    // حلية اللغة البصرية حوالين الصفحة المطبوعة: الصورة
                    // بتحمل إطارها المطبوع، فاللي بيتغيّر مع اللغة هو الأرضية
                    // والخط الذهبي حواليها. قبل كده الصورة كانت بتملا الشاشة
                    // فالتلات لغات بيطلعوا نفس الشاشة بالظبط.
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: paper ?? widget.style.ground,
                        border: Border.all(
                          color: widget.style.barAccent.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: QcfMushafPage(
                      pageNumber: pageNumber,
                      source: _qcfSource,
                      // الترويسة وشريط السورة: الصفحة المرسومة كانت بتطلع
                      // فاضية من فوق لأن مفيش حد كان بيمرّرهم.
                      juzLabel: '${S.juzWord} ${arabicNumber(_pageMeta(pageNumber).juz)}',
                      surahLabel: _pageMeta(pageNumber).names.isNotEmpty
                          ? _pageMeta(pageNumber).names.first
                          : null,
                      band: _pageMeta(pageNumber).surahs.isNotEmpty
                          ? SurahBandStrip(surah: _pageMeta(pageNumber).surahs.first)
                          : null,
                      // لمس الآية على الصفحة المرسومة: الشكل بيتحسب من
                      // سطور التخطيط، والرقم بيروح لنفس قائمة الأدوات اللي
                      // مسار النص بيستخدمها.
                      layoutLines: _layout?.pages[pageNumber]?.lines,
                      // اللمس على آية بيفتح أدواتها، واللمس على فراغ
                      // بيرجّع سلوك الشاشة القديم: إظهار/إخفاء الأشرطة.
                      onAyahTap: (MushafAyahShape? shape) {
                        if (shape == null) {
                          setState(() => _immersive = !_immersive);
                        } else {
                          _openTappedAyah(shape, pageNumber);
                        }
                      },
                      fallback: pageImagesAvailable
                        ? MushafReadyPage(
                            style: widget.style,
                            shapes: _imageShapesFor(pageNumber),
                            onAyahTap: (MushafAyahShape? shape) =>
                                _openTappedAyah(shape, pageNumber),
                            // الصورة هي الصفحة: مفيش إطار من عندنا ولا نافذة
                            // ولا قص — الصورة بتحمل إطارها وورقها بنفسها.
                            plain: true,
                            cropTop: 0,
                            // ارتفاع الورقة في الإصدار الجديد (١٠٨٠×٢١٦٠).
                            cropWindow: 2160,
                            pageNumber: pageNumber,
                            // الصفحة المطبوعة ورقتها بيضا، والورق جزء من
                            // الصفحة مش من الشاشة. في الوضع الليلي كان بيتحط
                            // ورق ليلي (٤٢٪ إضاءة = ١٠٧ رمادي) تحت صورة
                            // شفافة، فالصفحة كلها تطلع أرضية رمادية على
                            // الجهاز. بنعرض الصفحة دايمًا بصورتها النهارية
                            // اللي ورقتها معاها.
                            brightness: Brightness.light,
                            meta: _pageMeta(pageNumber),
                            // شريط السورة من رسمنا (مش من الصورة) — بس
                            // للصفحات اللي بتفتح سورة.
                            bands: _bands?.of(pageNumber) ??
                                const <MushafBand>[],
                            bandsIndex: _bands,
                            plainVariant: false,
                            highlightRect: _highlightRectFor(pageNumber),
                          )
                        : _pageBody(page, pageNumber, theme, ink),
                        ),
                      ),
                    ),
                  );
                },
                  ),
                ),
                  ),
                // سطر التذييل الرفيع تحت الإطار: اسم السورة يمين، رقم الصفحة
                // في النص، والجزء والحزب والربع شمال — زي الطبع.
                if (!kPlainMushafPage)
                  _footerLine(
                  context,
                  surah.meta.name,
                  pageNumbers[pageIndex],
                  firstVisible,
                  paper,
                ),
              ],
              ),
            ),
          ),
        ),
        // الشريط العلوي عايم فوق الصفحة عند اللمس، ومش بيزقّ الإطار لتحت.
        if (!_immersive)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
                child: SizedBox(height: kToolbarHeight, child: appBarWidget),
              ),
            ),
          ),
        if (!_immersive)
          // الشريط السفلي بقى برّه Scaffold، فمحتاج Material بتاعه (الـSlider
          // وInkWell بيرفضوا يتبنوا من غيره).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              color: Colors.transparent,
              child: navBarWidget,
            ),
          ),
        // الشريط الجانبي بيقع فوق الإطار في وضع المصحف المصوّر، ومفيش
        // مساحة برّه الإطار (سمكه ٢٤ بكسل). أوامره موجودة في البار العلوي.
        if (widget.showSideRail && !_immersive && !pageImagesAvailable)
          Positioned(
            top: 52,
            bottom: 92,
            right: 2,
            width: _railWidth,
            child: Center(
              child: MushafSideRail(
                selected: _railMode,
                onSelect: (int i) => setState(() => _railMode = i),
                paper: paper,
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
