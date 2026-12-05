import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/core/theme/app_colors.dart';

class AppThemeCubit extends Cubit<AppPalette> {
  AppThemeCubit() : super(AppPalette.options.first) {
    AppColors.usePalette(state);
  }

  static const _preferenceKey = 'recipe_bhai_theme_palette_v1';

  Future<void> restore() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final palette = AppPalette.byId(preferences.getString(_preferenceKey));
      AppColors.usePalette(palette);
      if (!isClosed) emit(palette);
    } catch (_) {
      AppColors.usePalette(state);
    }
  }

  Future<void> select(AppPalette palette) async {
    AppColors.usePalette(palette);
    if (!isClosed) emit(palette);
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_preferenceKey, palette.id);
    } catch (_) {
      // Keep the selected palette for this session if storage is unavailable.
    }
  }
}
