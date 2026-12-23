import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ud_sass_app/core/theme/app_theme.dart';
import 'package:ud_sass_app/core/theme/theme_app.dart';

void main() {
  test('accent palette changes controls without recoloring surfaces', () {
    final themeDocument = ThemeApp.fromPreset('neutral');

    ThemeData themeFor(Color seedColor) => AppTheme.materialFor(
      brightness: Brightness.light,
      seedColor: seedColor,
      colorTokens: themeDocument.light,
      useSeedColorAsPrimary: true,
    );

    final blueTheme = themeFor(Colors.blue);
    final orangeTheme = themeFor(Colors.deepOrange);

    expect(blueTheme.colorScheme.primary, Colors.blue);
    expect(orangeTheme.colorScheme.primary, Colors.deepOrange);
    expect(blueTheme.colorScheme.surface, orangeTheme.colorScheme.surface);
    expect(
      blueTheme.colorScheme.surfaceContainer,
      orangeTheme.colorScheme.surfaceContainer,
    );
    expect(blueTheme.cardTheme.color, orangeTheme.cardTheme.color);

    final buttonColor = blueTheme.filledButtonTheme.style?.backgroundColor
        ?.resolve({});
    expect(buttonColor, blueTheme.colorScheme.primary);

    final focusedBorder =
        blueTheme.inputDecorationTheme.focusedBorder as OutlineInputBorder;
    expect(focusedBorder.borderSide.color, blueTheme.colorScheme.primary);
  });
}
