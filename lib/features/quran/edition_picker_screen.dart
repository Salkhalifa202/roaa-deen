// «الطبعات» — شاشة اختيار طبعة المصحف وتنزيلها عند الطلب.
//
// القاعدة اللي الشاشة دي بتخدمها: التطبيق نفسه يفضل صغير (تحت ٥٠ ميجا)،
// والصفحات الكاملة تتنزّل لما المستخدم يختار طبعة، مش تتحمّل مع التثبيت.
// صفحة الفاتحة مضمّنة جوه التطبيق، فالشاشة مبتطلعش فاضية أبدًا حتى قبل
// ما أي طبعة تتنزّل.
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_edition.dart';

/// شاشة الطبعات: كتالوج من الشبكة، حالة كل طبعة، تنزيل بحاله، وحذف.
class EditionPickerScreen extends StatefulWidget {
  const EditionPickerScreen({
    super.key,
    required this.catalog,
    required this.store,
    this.onPicked,
  });

  final MushafEditionCatalog catalog;
  final MushafEditionStore store;
  final void Function(MushafEdition edition)? onPicked;

  @override
  State<EditionPickerScreen> createState() => _EditionPickerScreenState();
}

class _EditionPickerScreenState extends State<EditionPickerScreen> {
  List<MushafEdition>? _editions;
  final Map<String, EditionProgress> _progress = <String, EditionProgress>{};
  String? _error;
  String? _current;

  static const Color _paper = Color(0xFFF7EFD8);
  static const Color _card = Color(0xFFFDF8EC);
  static const Color _edge = Color(0xFFE0D3AE);
  static const Color _ink = Color(0xFF1E3B2A);
  static const Color _green = Color(0xFF0E4A36);
  static const Color _muted = Color(0xFF6B7A6E);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final List<MushafEdition> list = await widget.catalog.fetch();
      if (!mounted) return;
      setState(() {
        _editions = list;
        _error = null;
      });
      for (final MushafEdition e in list) {
        final bool ready = await widget.store.isReady(e);
        if (!mounted) return;
        if (ready) {
          setState(() => _progress[e.id] =
              const EditionProgress(EditionState.ready, 0, 0));
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'تعذّر تحميل قائمة الطبعات. تحقّق من الاتصال.');
    }
  }

  Future<void> _download(MushafEdition e) async {
    setState(() => _current = e.id);
    final Directory? dir = await widget.store.download(
      e,
      onProgress: (EditionProgress p) {
        if (!mounted) return;
        setState(() => _progress[e.id] = p);
      },
    );
    if (!mounted) return;
    setState(() => _current = null);
    if (dir != null) {
      widget.onPicked?.call(e);
    } else {
      setState(() => _error = 'تعذّر تنزيل «${e.name}». أعد المحاولة.');
    }
  }

  Future<void> _remove(MushafEdition e) async {
    await widget.store.remove(e);
    if (!mounted) return;
    setState(() => _progress[e.id] =
        const EditionProgress(EditionState.absent, 0, 0));
  }

  String _size(int bytes) {
    if (bytes <= 0) return '';
    final double mb = bytes / (1024 * 1024);
    return '${arabicDigits(mb.toStringAsFixed(0))} ميجا';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF3F6B52),
        appBar: AppBar(
          backgroundColor: const Color(0xFF3F6B52),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'المصحف',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            decoration: BoxDecoration(
              color: _paper,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'اختر طبعة المصحف',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'تُنزَّل الصفحات عند الطلب، فيبقى التطبيق خفيفًا. صفحة الفاتحة مضمّنة دائمًا.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    height: 1.6,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 12),
                if (_error != null) ...<Widget>[
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      color: Color(0xFF9B2C2C),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_editions == null && _error == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    ),
                  ),
                if (_editions != null)
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _editions!.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (BuildContext context, int i) =>
                          _tile(_editions![i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(MushafEdition e) {
    final EditionProgress? p = _progress[e.id];
    final bool ready = p?.state == EditionState.ready;
    final bool busy = p?.state == EditionState.downloading;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ready ? _green : _edge, width: ready ? 1.4 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      e.name,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      <String>[
                        e.riwayah,
                        '${arabicNumber(e.pageCount)} صفحة',
                        if (_size(e.archiveBytes).isNotEmpty) _size(e.archiveBytes),
                      ].join(' · '),
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (ready)
                TextButton(
                  onPressed: () => _remove(e),
                  child: const Text(
                    'حذف',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      color: _muted,
                    ),
                  ),
                )
              else
                FilledButton(
                  onPressed: _current == null ? () => _download(e) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text(
                    'تنزيل',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (e.note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              e.note,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                height: 1.55,
                color: _muted,
              ),
            ),
          ],
          if (busy) ...<Widget>[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: p!.fraction,
                minHeight: 5,
                backgroundColor: _edge,
                valueColor: const AlwaysStoppedAnimation<Color>(_green),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${arabicDigits((p.fraction * 100).toStringAsFixed(0))}٪',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: _muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
