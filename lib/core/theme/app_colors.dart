import 'package:flutter/material.dart';

@immutable
class AppPalette {
  const AppPalette({
    required this.id,
    required this.name,
    required this.sky,
    required this.primary,
    required this.deep,
  });

  final String id;
  final String name;
  final Color sky;
  final Color primary;
  final Color deep;

  Color get surface => Color.lerp(Colors.white, primary, 0.035)!;
  Color get outline => Color.lerp(Colors.white, primary, 0.20)!;
  Color get ink => Color.lerp(const Color(0xFF16324F), deep, 0.06)!;
  Color get muted => const Color(0xFF647D96);

  static const options = <AppPalette>[
    AppPalette(
      id: 'ocean',
      name: 'Ocean',
      sky: Color(0xFF0284C7),
      primary: Color(0xFF0369A1),
      deep: Color(0xFF075985),
    ),
    AppPalette(
      id: 'forest',
      name: 'Forest',
      sky: Color(0xFF15803D),
      primary: Color(0xFF166534),
      deep: Color(0xFF14532D),
    ),
    AppPalette(
      id: 'berry',
      name: 'Berry',
      sky: Color(0xFFBE185D),
      primary: Color(0xFF9D174D),
      deep: Color(0xFF831843),
    ),
    AppPalette(
      id: 'sunset',
      name: 'Sunset',
      sky: Color(0xFFC2410C),
      primary: Color(0xFF9A3412),
      deep: Color(0xFF7C2D12),
    ),
    AppPalette(
      id: 'violet',
      name: 'Violet',
      sky: Color(0xFF6D28D9),
      primary: Color(0xFF5B21B6),
      deep: Color(0xFF4C1D95),
    ),
    AppPalette(
      id: 'teal',
      name: 'Teal',
      sky: Color(0xFF0F766E),
      primary: Color(0xFF115E59),
      deep: Color(0xFF134E4A),
    ),
    AppPalette(
      id: 'ruby',
      name: 'Ruby',
      sky: Color(0xFFB91C1C),
      primary: Color(0xFF991B1B),
      deep: Color(0xFF7F1D1D),
    ),
    AppPalette(
      id: 'indigo',
      name: 'Indigo',
      sky: Color(0xFF4338CA),
      primary: Color(0xFF3730A3),
      deep: Color(0xFF312E81),
    ),
    AppPalette(
      id: 'amber',
      name: 'Amber',
      sky: Color(0xFFA16207),
      primary: Color(0xFF854D0E),
      deep: Color(0xFF713F12),
    ),
    AppPalette(
      id: 'slate',
      name: 'Slate',
      sky: Color(0xFF475569),
      primary: Color(0xFF334155),
      deep: Color(0xFF1E293B),
    ),
    AppPalette(
      id: 'coral',
      name: 'Coral',
      sky: Color(0xFFBE123C),
      primary: Color(0xFF9F1239),
      deep: Color(0xFF881337),
    ),
    AppPalette(
      id: 'jade',
      name: 'Jade',
      sky: Color(0xFF047857),
      primary: Color(0xFF065F46),
      deep: Color(0xFF064E3B),
    ),
  ];

  static AppPalette byId(String? id) => options.firstWhere(
        (palette) => palette.id == id,
        orElse: () => options.first,
      );
}

abstract final class AppColors {
  static AppPalette _palette = AppPalette.options.first;

  static AppPalette get palette => _palette;
  static void usePalette(AppPalette palette) => _palette = palette;

  static Color get sky => _palette.sky;
  static Color get primary => _palette.primary;
  static Color get deepBlue => _palette.deep;
  static Color get ink => _palette.ink;
  static Color get muted => _palette.muted;
  static Color get surface => _palette.surface;
  static Color get outline => _palette.outline;
  static const Color error = Color(0xFFB3261E);

  static LinearGradient get brandGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [sky, primary, deepBlue],
      );
}
