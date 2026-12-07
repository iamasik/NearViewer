import 'package:material_ui/material_ui.dart';

/// Seed color for the Material 3 scheme (teal: a calm "bridge" color).
const Color _seed = Color(0xFF00897B);

/// Builds the light or dark Material 3 theme.
ThemeData buildSetuTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );
}
