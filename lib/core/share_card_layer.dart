import 'package:material_ui/material_ui.dart';

/// يحطّ كارت المشاركة في الشجرة بحيث يتصوّر فعلاً، من غير ما يبان على الشاشة.
///
/// `Offstage` بيوقف الرسم خالص، وبالتالي الـRepaintBoundary ما بيبقى ليه
/// layer يتصوّر منه. هنا الكارت مرسوم لكن مبروك بره حدود الشاشة، فالتصوير
/// بياخد نفس الشجرة اللي المستخدم شايفها على الشاشة الحقيقية.
class ShareCardLayer extends StatelessWidget {
  const ShareCardLayer({
    super.key,
    required this.boundaryKey,
    required this.child,
  });

  final GlobalKey boundaryKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -4000,
      top: 0,
      child: IgnorePointer(
        child: RepaintBoundary(key: boundaryKey, child: child),
      ),
    );
  }
}
