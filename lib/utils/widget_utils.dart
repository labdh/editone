import 'package:flutter/cupertino.dart';

List<double>? getWidgetPosition(Key key, {bool fromCenter = true, bool fromEnd = false}) {
  try {
    final RenderBox? renderBox = GlobalObjectKey(key).currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;
    final Size size = renderBox.size;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    if (fromCenter) {
      return [offset.dx + size.width / 2, offset.dy + size.height / 2];
    } else if (fromEnd) {
      return [offset.dx + size.width, offset.dy + size.height];
    } else {
      return [offset.dx, offset.dy];
    }
  } catch (e) {
    debugPrint(e.toString());
    return null;
  }
}

Size getWidgetSize(Key key) {
  try {
    final RenderBox? renderBox = GlobalObjectKey(key).currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return const Size(0, 0);
    return renderBox.size;
  } catch (e) {
    debugPrint(e.toString());
    return const Size(0, 0);
  }
}

double roundOffPhysicalPixel(double height, double dpr) {
  return (height * dpr).floorToDouble() / dpr;
}
