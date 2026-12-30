import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../theme/app_theme.dart';
import '../../core/strings.dart';
import 'quran_repository.dart';

/// وضع الحفظ: نطاق آيات، عدد تكرار لكل آية، وإخفاء النص للاختبار.
///
/// الفكرة إن الحافظ بيكرّر الآية بعدد مرات بيختاره، وكل ما يخلّص يضغط «تمّ»
/// فينقص العدّاد؛ لما يخلص العدد بينتقل للآية اللي بعدها. النص بيتخفي
/// اختياريًا (ويتكشف بالضغط) عشان يختبر نفسه قبل ما يسمّع.
class MemorisationScreen extends StatefulWidget {
  const MemorisationScreen({
    super.key,
    required this.surahIndex,
    required this.surahName,
    required this.ayahs,
    this.startAyah,
  });

  final int surahIndex;
  final String surahName;
  final List<Ayah> ayahs;
  final int? startAyah;

  @override
  State<MemorisationScreen> createState() => _MemorisationScreenState();
}

class _MemorisationScreenState extends State<MemorisationScreen> {
  late int _from = (widget.startAyah ?? 1).clamp(1, widget.ayahs.length);
  late int _to = widget.ayahs.length;
  late int _current = _from;
  int _repeat = 3;
  int _done = 0;
  bool _hideText = false;
  bool _revealed = false;

  Ayah get _ayah => widget.ayahs[_current - 1];

  int get _span => _to - _from + 1;

  void _advance() {
    if (_current >= _to) {
      setState(() {
        _done = 0;
        _revealed = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(S.memRangeDone)));
      return;
    }
    setState(() {
      _done = 0;
      _revealed = false;
      _current += 1;
    });
  }

  void _tick() {
    if (_done + 1 >= _repeat) {
      _advance();
      return;
    }
    setState(() => _done += 1);
  }

  void _back() {
    if (_current <= _from) return;
    setState(() {
      _done = 0;
      _revealed = false;
      _current -= 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final bool hidden = _hideText && !_revealed;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${S.memModeTitle} · ${widget.surahName}'),
          actions: <Widget>[
            IconButton(
              tooltip: _hideText ? S.memShowText : S.memHideText,
              onPressed: () => setState(() {
                _hideText = !_hideText;
                _revealed = false;
              }),
              icon: Icon(
                _hideText
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _RangeField(
                        label: S.memFrom,
                        value: _from,
                        max: widget.ayahs.length,
                        onChanged: (int v) => setState(() {
                          _from = v;
                          if (_to < _from) _to = _from;
                          if (_current < _from) _current = _from;
                          _done = 0;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RangeField(
                        label: S.memTo,
                        value: _to,
                        max: widget.ayahs.length,
                        onChanged: (int v) => setState(() {
                          _to = v;
                          if (_from > _to) _from = _to;
                          if (_current > _to) _current = _to;
                          _done = 0;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    for (final int n in <int>[3, 5, 7, 10])
                      ChoiceChip(
                        label: Text('×${arabicNumber(n)}'),
                        selected: _repeat == n,
                        showCheckmark: false,
                        onSelected: (_) => setState(() {
                          _repeat = n;
                          _done = 0;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                '${S.ayahWord} ${arabicNumber(_current)}',
                                style: textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${arabicNumber(_done)} من ${arabicNumber(_repeat)}',
                                style: textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: (_current - _from + 1) / _span,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: GestureDetector(
                              onTap: hidden
                                  ? () => setState(() => _revealed = true)
                                  : null,
                              child: Center(
                                child: hidden
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Icon(
                                            Icons.visibility_off_rounded,
                                            size: 34,
                                            color: theme.colorScheme
                                                .onSurfaceVariant,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            S.memTapToReveal,
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      )
                                    : SingleChildScrollView(
                                        child: Text(
                                          _ayah.text,
                                          textDirection: TextDirection.rtl,
                                          style: TextStyle(
                                            fontFamily: AppTheme.textFont,
                                            fontSize: 26,
                                            height: 2.1,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    IconButton.filledTonal(
                      onPressed: _current > _from ? _back : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                      tooltip: S.memPrevious,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _tick,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(S.memDoneButton),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RangeField extends StatelessWidget {
  const _RangeField({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      items: <DropdownMenuItem<int>>[
        for (int i = 1; i <= max; i++)
          DropdownMenuItem<int>(
            value: i,
            child: Text(arabicNumber(i)),
          ),
      ],
      onChanged: (int? v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
