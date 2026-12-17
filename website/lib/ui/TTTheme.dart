import 'package:material_ui/material_ui.dart';

/// Colours of the TT-Hub design system (tt-hub: site/shell/tokens.css), pillar "Turnier".
/// Keep the values in step with tokens.css, see tt-hub docs/design-system.md.
class TTColors {
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color line;
  final Color lineStrong;
  final Color danger;
  final Color warn;
  final Color warnSoft;

  const TTColors({
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.line,
    required this.lineStrong,
    required this.danger,
    required this.warn,
    required this.warnSoft,
  });

  static const light = TTColors(
    accent: Color(0xFF1F7A00),
    accentSoft: Color(0xFFEBF9E5),
    onAccent: Color(0xFFFFFFFF),
    bg: Color(0xFFF5F7F8),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF0F3F5),
    ink: Color(0xFF1A1F24),
    muted: Color(0xFF5F6873),
    line: Color(0xFFE3E7EB),
    lineStrong: Color(0xFF79808A),
    danger: Color(0xFFC0233B),
    warn: Color(0xFF9A5B00),
    warnSoft: Color(0xFFFFF4E0),
  );

  static const dark = TTColors(
    accent: Color(0xFF6EE33F),
    accentSoft: Color(0xFF16290F),
    onAccent: Color(0xFF101418),
    bg: Color(0xFF121518),
    surface: Color(0xFF1B1F24),
    surface2: Color(0xFF232830),
    ink: Color(0xFFE8ECEF),
    muted: Color(0xFF9AA4AE),
    line: Color(0xFF2C3238),
    lineStrong: Color(0xFF6B7580),
    danger: Color(0xFFFF7A8C),
    warn: Color(0xFFFFB24D),
    warnSoft: Color(0xFF33230D),
  );

  static TTColors of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class TTTheme {
  static const double radius = 12;
  static const double radiusSm = 8;
  static const double maxTool = 960;

  static ThemeData light() => _build(TTColors.light, Brightness.light);

  static ThemeData dark() => _build(TTColors.dark, Brightness.dark);

  static ThemeData _build(TTColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.ink,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.danger,
      onError: c.onAccent,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      surfaceContainerHighest: c.surface2,
      outline: c.lineStrong,
      outlineVariant: c.line,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Roboto');
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    final textStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.surface,
      dividerColor: c.line,
      textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(0, 44),
          padding: EdgeInsets.symmetric(horizontal: 18),
          shape: buttonShape,
          textStyle: textStyle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: Size(0, 44),
          shape: buttonShape,
          textStyle: textStyle,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusSm)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: BorderSide(color: c.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.muted)),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : null),
        checkColor: WidgetStateProperty.all(c.onAccent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onAccent : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : null),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: c.accent,
        collapsedIconColor: c.muted,
        textColor: c.ink,
        collapsedTextColor: c.ink,
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))),
    );
  }

  /// A card of the design system: surface, thin line, 12 px radius.
  static BoxDecoration card(BuildContext context) {
    final c = TTColors.of(context);
    return BoxDecoration(
      color: c.surface,
      border: Border.all(color: c.line),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1)),
        BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, 4)),
      ],
    );
  }
}
