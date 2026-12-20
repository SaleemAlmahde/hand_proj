import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class MapPinIcons {
  static const String defaultId = 'hihfad_pin_default';
  static const String selectedId = 'hihfad_pin_selected';

  static Uint8List? _defaultCache;
  static Uint8List? _selectedCache;

  /// دبوس عادي (الأخضر الغامق للهوية مع إطار أبيض)
  static Future<Uint8List> defaultPin() async {
    return _defaultCache ??= await _renderPin(
      fillColor: const Color(0xFF167279),
      width: 128,
      height: 160,
    );
  }

  /// دبوس محدّد (تركوازي الهوية للتمييز عند الضغط)
  static Future<Uint8List> selectedPin() async {
    return _selectedCache ??= await _renderPin(
      fillColor: const Color(0xFF00CBC4),
      width: 128,
      height: 160,
    );
  }

  static Future<Uint8List> _renderPin({
    required Color fillColor,
    required double width,
    required double height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    final centerX = width / 2;
    final radius = width * 0.36;
    final circleCenterY = radius + width * 0.10;
    final tipY = height - width * 0.08;

    final pinPath = Path()
      ..moveTo(centerX, tipY)
      ..cubicTo(
        centerX - radius * 0.35,
        tipY - radius * 0.85,
        centerX - radius,
        circleCenterY + radius * 0.70,
        centerX - radius,
        circleCenterY,
      )
      ..arcToPoint(
        Offset(centerX + radius, circleCenterY),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..cubicTo(
        centerX + radius,
        circleCenterY + radius * 0.70,
        centerX + radius * 0.35,
        tipY - radius * 0.85,
        centerX,
        tipY,
      )
      ..close();

    // ظل ناعم أسفل الدبوس
    canvas.drawShadow(
      pinPath,
      const Color(0xFF167279).withValues(alpha: 0.45),
      8,
      true,
    );

    // تعبئة الدبوس
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // إطار أبيض حول الدبوس
    canvas.drawPath(
      pinPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.065
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );

    // النقطة البيضاء في المنتصف
    canvas.drawCircle(
      Offset(centerX, circleCenterY),
      radius * 0.36,
      Paint()
        ..color = Colors.white
        ..isAntiAlias = true,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return byteData!.buffer.asUint8List();
  }
}
