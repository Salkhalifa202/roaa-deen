import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';

/// يحوّل ويدجت حقيقي (جوّه RepaintBoundary) لصورة PNG.
///
/// `pixelRatio: 1` معناه الصورة بمقاس الويدجت نفسه بالظبط — مفيش تكبير
/// ولا تصغير، فاللي في الصورة هو اللي على الشاشة.
Future<Uint8List> captureWidget(GlobalKey key, {double pixelRatio = 1}) async {
  final RenderRepaintBoundary boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
