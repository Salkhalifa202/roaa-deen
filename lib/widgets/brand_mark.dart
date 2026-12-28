import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';

/// علامة ROAA كما أرسلها: الذهبي داخل المعيّن، بخلفية شفافة.
///
/// الملف: assets/branding/roaa_mark.png (مقصوص من صورة المستخدم ومفتوح
/// الخلفية)، فبيشتغل على الوضع الفاتح والداكن من غير مربع أسود حواليه.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        Brand.markAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: Brand.appNameAr,
      ),
    );
  }
}
