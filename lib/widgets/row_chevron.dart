import 'package:material_ui/material_ui.dart';

/// سهم الصفوف اللي بتفتح حاجة.
///
/// في RTL حرف الشمال هو آخر الصف، فالسهم لازم يشاور شمال. أيقونة
/// chevron_left بتتعكس مع اتجاه النص فبتطلع شبه سهم الرجوع، فبنثبّت
/// اتجاهها LTR هنا مرة واحدة بدل ما كل شاشة تصلّحها لوحدها.
class RowChevron extends StatelessWidget {
  const RowChevron({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(
        Icons.chevron_left_rounded,
        size: size,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
