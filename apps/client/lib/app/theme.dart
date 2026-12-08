import 'package:material_ui/material_ui.dart';

/// Colour tokens from the Figma file "App interface" (Foundations · Colour), light and dark.
///
/// Ink navy carries the interface (steady, secure), bridge teal means connection and the main
/// action, amber is only for incoming requests and timers, red only means stop.
@immutable
class NvColors extends ThemeExtension<NvColors> {
  /// Creates a token set.
  const NvColors({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentContainer,
    required this.live,
    required this.attentionFill,
    required this.attentionText,
    required this.attentionContainer,
    required this.dangerFill,
    required this.dangerText,
    required this.focusRing,
  });

  /// Light mode tokens.
  static const NvColors light = NvColors(
    canvas: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    borderSubtle: Color(0xFFD3DAE6),
    textPrimary: Color(0xFF0C1422),
    textSecondary: Color(0xFF56688C),
    accent: Color(0xFF0A7A73),
    accentContainer: Color(0xFFECFBF9),
    live: Color(0xFF14A89E),
    attentionFill: Color(0xFFF2A516),
    attentionText: Color(0xFF8A5300),
    attentionContainer: Color(0xFFFFF1D6),
    dangerFill: Color(0xFFD1343A),
    dangerText: Color(0xFFB4232C),
    focusRing: Color(0xFF0D918A),
  );

  /// Dark mode tokens.
  static const NvColors dark = NvColors(
    canvas: Color(0xFF070D18),
    surface: Color(0xFF0C1422),
    raised: Color(0xFF111B2D),
    borderSubtle: Color(0xFF22314D),
    textPrimary: Color(0xFFE8ECF3),
    textSecondary: Color(0xFF8191B0),
    accent: Color(0xFF34C6BA),
    accentContainer: Color(0xFF06231F),
    live: Color(0xFF34C6BA),
    attentionFill: Color(0xFFF2A516),
    attentionText: Color(0xFFFFCE6B),
    attentionContainer: Color(0xFF2E220A),
    dangerFill: Color(0xFFD1343A),
    dangerText: Color(0xFFFF7A7F),
    focusRing: Color(0xFF7ADCD2),
  );

  /// Page background.
  final Color canvas;

  /// Cards and sheets.
  final Color surface;

  /// Elevated cards (dark mode lifts them slightly).
  final Color raised;

  /// Hairlines and card borders.
  final Color borderSubtle;

  /// Main text.
  final Color textPrimary;

  /// Supporting text.
  final Color textSecondary;

  /// Main action and connection colour (bridge teal).
  final Color accent;

  /// Tinted background behind accent content.
  final Color accentContainer;

  /// "Online" / "ready" dots and the discovery pulse.
  final Color live;

  /// Incoming requests and timers.
  final Color attentionFill;

  /// Text on [attentionContainer].
  final Color attentionText;

  /// Background for attention content.
  final Color attentionContainer;

  /// Disconnect, reject, remove.
  final Color dangerFill;

  /// Danger text on surfaces.
  final Color dangerText;

  /// Keyboard focus outline.
  final Color focusRing;

  /// The tokens of the current theme.
  static NvColors of(BuildContext context) =>
      Theme.of(context).extension<NvColors>() ?? light;

  @override
  NvColors copyWith() => this;

  @override
  NvColors lerp(NvColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return NvColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      borderSubtle: mix(borderSubtle, other.borderSubtle),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      accent: mix(accent, other.accent),
      accentContainer: mix(accentContainer, other.accentContainer),
      live: mix(live, other.live),
      attentionFill: mix(attentionFill, other.attentionFill),
      attentionText: mix(attentionText, other.attentionText),
      attentionContainer: mix(attentionContainer, other.attentionContainer),
      dangerFill: mix(dangerFill, other.dangerFill),
      dangerText: mix(dangerText, other.dangerText),
      focusRing: mix(focusRing, other.focusRing),
    );
  }
}

/// Corner radii (Figma: 4, 8, 12, 16, 28, full).
abstract final class NvRadius {
  /// Cards.
  static const double card = 16;

  /// Inputs and buttons.
  static const double control = 12;

  /// Pills and chips.
  static const double pill = 999;
}

/// Builds the light or dark theme. [bengali] uses the taller Bengali line heights of the Figma type
/// scale, for when Bengali returns (the UI is English only for now, ADR-0014). Fonts are the platform's own (Roboto/Noto on Android, Segoe UI on
/// Windows): nothing is bundled (AGENTS.md rule 1).
ThemeData buildSetuTheme(Brightness brightness, {bool bengali = false}) {
  final nv = brightness == Brightness.dark ? NvColors.dark : NvColors.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: nv.accent,
        brightness: brightness,
      ).copyWith(
        primary: nv.accent,
        onPrimary: brightness == Brightness.dark
            ? const Color(0xFF04201D)
            : Colors.white,
        primaryContainer: nv.accentContainer,
        onPrimaryContainer: nv.textPrimary,
        tertiary: nv.attentionFill,
        tertiaryContainer: nv.attentionContainer,
        onTertiaryContainer: nv.attentionText,
        error: nv.dangerText,
        surface: nv.surface,
        onSurface: nv.textPrimary,
        onSurfaceVariant: nv.textSecondary,
        outline: nv.borderSubtle,
        outlineVariant: nv.borderSubtle,
        surfaceContainerLowest: nv.canvas,
        surfaceContainerLow: nv.surface,
        surfaceContainer: nv.surface,
        surfaceContainerHigh: nv.raised,
      );

  // Figma type scale: size / line height. Bengali needs more line height for its glyphs.
  TextStyle style(
    double size,
    double latinLine,
    double bengaliLine,
    FontWeight weight,
  ) => TextStyle(
    fontSize: size,
    height: (bengali ? bengaliLine : latinLine) / size,
    fontWeight: weight,
    color: nv.textPrimary,
    letterSpacing: 0,
  );

  final text = TextTheme(
    headlineMedium: style(28, 36, 40, FontWeight.w600),
    titleLarge: style(22, 28, 32, FontWeight.w600),
    titleMedium: style(16, 24, 26, FontWeight.w600),
    bodyLarge: style(16, 24, 28, FontWeight.w400),
    bodyMedium: style(14, 20, 24, FontWeight.w400),
    labelLarge: style(14, 20, 22, FontWeight.w500),
    labelMedium: style(12, 16, 20, FontWeight.w500),
    bodySmall: style(
      12,
      16,
      20,
      FontWeight.w400,
    ).copyWith(color: nv.textSecondary),
  );

  return ThemeData(
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: nv.canvas,
    textTheme: text,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    extensions: [nv],
    cardTheme: CardThemeData(
      color: nv.raised,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NvRadius.card),
        side: BorderSide(color: nv.borderSubtle),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: nv.canvas,
      foregroundColor: nv.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerTheme: DividerThemeData(
      color: nv.borderSubtle,
      thickness: 1,
      space: 1,
    ),
  );
}
