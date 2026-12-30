import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

SystemUiOverlayStyle appSystemUiStyle({bool lightStatusBar = false}) {
  final base = lightStatusBar
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark;

  return base.copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );
}
