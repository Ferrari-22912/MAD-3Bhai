import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color sky = Color(0xFF0284C7);
  static const Color primary = Color(0xFF0369A1);
  static const Color deepBlue = Color(0xFF075985);
  static const Color ink = Color(0xFF16324F);
  static const Color muted = Color(0xFF647D96);
  static const Color surface = Color(0xFFF4FAFF);
  static const Color outline = Color(0xFFD8EAF6);
  static const Color error = Color(0xFFB3261E);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sky, primary, deepBlue],
  );
}
