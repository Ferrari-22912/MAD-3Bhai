import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:three_bhai/core/theme/app_colors.dart';
import 'package:three_bhai/core/theme/app_theme_cubit.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('provides twelve palettes with unique stable identifiers', () {
    expect(AppPalette.options, hasLength(12));
    expect(
      AppPalette.options.map((palette) => palette.id).toSet(),
      hasLength(12),
    );
  });

  test('selection updates active colors and persists across startup', () async {
    final cubit = AppThemeCubit();
    final selected = AppPalette.options[4];

    await cubit.select(selected);

    expect(cubit.state.id, selected.id);
    expect(AppColors.primary, selected.primary);
    await cubit.close();

    final restored = AppThemeCubit();
    await restored.restore();
    expect(restored.state.id, selected.id);
    expect(AppColors.primary, selected.primary);
    await restored.close();
  });
}
