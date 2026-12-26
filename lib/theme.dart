import 'package:flutter/material.dart';

/// Every colour the app uses. Screens read these through `context.c`
/// so Day and Night switch in one place. The look follows Mergelore's
/// interface (view/ui.gd in the game): ink panels, gold rims, bronze plates.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.card,
    required this.line,
    required this.text,
    required this.muted,
    required this.track,
    required this.red,
    required this.redSoft,
    required this.redText,
    required this.blue,
    required this.blueSoft,
    required this.green,
    required this.greenSoft,
    required this.amber,
    required this.amberSoft,
    required this.purple,
    required this.purpleSoft,
    required this.inverse,
    required this.onInverse,
    required this.onInverseMuted,
    required this.onAccent,
    required this.rim,
    required this.gold,
    required this.plate,
    required this.plateRim,
    required this.plateShadow,
    required this.bubble,
    required this.bubbleLine,
    required this.field,
  });

  final Color bg;
  final Color card;
  final Color line;
  final Color text;
  final Color muted;
  final Color track;
  final Color red;
  final Color redSoft;
  final Color redText;
  final Color blue;
  final Color blueSoft;
  final Color green;
  final Color greenSoft;
  final Color amber;
  final Color amberSoft;
  final Color purple;
  final Color purpleSoft;
  final Color inverse;
  final Color onInverse;
  final Color onInverseMuted;

  /// Text or icon colour on a filled accent (blue, amber…).
  final Color onAccent;

  /// Bright frame around the main panels, gold like in Mergelore.
  final Color rim;

  /// Section headings and small gold text.
  final Color gold;

  /// Bronze button plates, their rim and the darker edge below.
  final Color plate;
  final Color plateRim;
  final Color plateShadow;

  /// Speech bubble behind hero lines; its text is always [Parchment.ink].
  final Color bubble;
  final Color bubbleLine;

  /// Inset area inside a panel.
  final Color field;

  /// Parchment and bronze.
  static const day = AppColors(
    bg: Color(0xFFEFE2C4),
    card: Color(0xFFFBF3E1),
    line: Color(0xFFE0CC9F),
    text: Color(0xFF2A2118),
    muted: Color(0xFF6B5A42),
    track: Color(0xFFE2D2AC),
    red: Color(0xFF8C241F),
    redSoft: Color(0xFFF1D5C4),
    redText: Color(0xFF8C241F),
    blue: Color(0xFF2B4C7E),
    blueSoft: Color(0xFFD9DFE4),
    green: Color(0xFF2F5E3A),
    greenSoft: Color(0xFFDCE6CF),
    amber: Color(0xFF8A4B00),
    amberSoft: Color(0xFFF1DBB0),
    purple: Color(0xFF5B3F85),
    purpleSoft: Color(0xFFE6DCE8),
    inverse: Color(0xFF2A2118),
    onInverse: Color(0xFFFFF2D9),
    onInverseMuted: Color(0xFFD9CBB0),
    onAccent: Color(0xFFFFF2D9),
    rim: Color(0xFFB08A45),
    gold: Color(0xFF7A5610),
    plate: Color(0xFF6B4A22),
    plateRim: Color(0xFFB08A45),
    plateShadow: Color(0xFF3F2B13),
    bubble: Color(0xFFFFFFFF),
    bubbleLine: Color(0xFFE3D3AE),
    field: Color(0xFFF6EACF),
  );

  /// Ink and gold.
  static const night = AppColors(
    bg: Color(0xFF14141C),
    card: Color(0xFF1C1B22),
    line: Color(0xFF3A3426),
    text: Color(0xFFFFF2D9),
    muted: Color(0xFFD9CBB0),
    track: Color(0xFF2B2822),
    red: Color(0xFFF0998A),
    redSoft: Color(0xFF3D2220),
    redText: Color(0xFFF0998A),
    blue: Color(0xFF8FB0E3),
    blueSoft: Color(0xFF1F2A3D),
    green: Color(0xFF8CCBA0),
    greenSoft: Color(0xFF1C2E25),
    amber: Color(0xFFF2B45A),
    amberSoft: Color(0xFF38290F),
    purple: Color(0xFFC3AFE6),
    purpleSoft: Color(0xFF2D263B),
    inverse: Color(0xFF2B2620),
    onInverse: Color(0xFFFFF2D9),
    onInverseMuted: Color(0xFFD9CBB0),
    onAccent: Color(0xFF14141C),
    rim: Color(0xFFFFD666),
    gold: Color(0xFFFFD666),
    plate: Color(0xFF4D3821),
    plateRim: Color(0xFFBF9F4C),
    plateShadow: Color(0xFF2E2114),
    bubble: Color(0xFFF3E6C8),
    bubbleLine: Color(0xFFBF9F4C),
    field: Color(0xFF26242A),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is AppColors && t >= 0.5) return other;
    return this;
  }
}

extension AppColorsContext on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}

/// Colours that stay the same in Day and Night: the parchment cards and the
/// three big action plates.
abstract final class Parchment {
  static const Color paper = Color(0xFFF3E6C8);
  static const Color ink = Color(0xFF2A2118);
  static const Color soft = Color(0xFF6B5A42);
  static const Color edge = Color(0xFFB08A45);
  static const Color inset = Color(0xFFE8D7AE);
  static const Color seal = Color(0xFF8C241F);
}

abstract final class Plate {
  static const Color cream = Color(0xFFFFF2D9);
  static const Color creamSoft = Color(0xFFF6D9C8);
  static const Color gold = Color(0xFFFFD666);
  static const Color red = Color(0xFF8C241F);
  static const Color redShadow = Color(0xFF5A1714);
  static const Color green = Color(0xFF2F5E3A);
  static const Color greenShadow = Color(0xFF1C3A23);
}

/// Font for everything Japanese on the cards. It holds every character the
/// decks use, so kanji keep their Japanese shapes in the Chinese interface.
const String kanaFont = 'KleeOne';

/// Interface font, the same one Mergelore uses.
const String uiFont = 'NotoSansTC';

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark ? AppColors.night : AppColors.day;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.gold,
    onPrimary: colors.onAccent,
    secondary: colors.blue,
    onSecondary: colors.onAccent,
    secondaryContainer: colors.plate,
    onSecondaryContainer: Plate.cream,
    error: colors.red,
    onError: colors.onAccent,
    surface: colors.card,
    onSurface: colors.text,
    onSurfaceVariant: colors.muted,
    surfaceContainerHighest: colors.track,
    outline: colors.plateRim,
    outlineVariant: colors.line,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bg,
    fontFamily: uiFont,
    dividerColor: colors.line,
    extensions: [colors],
  );
}

/// Draws [child] in the Day colours whatever the app theme is. Used for the
/// flip cards, which are parchment in both themes.
class ParchmentScope extends StatelessWidget {
  const ParchmentScope({super.key, required this.child});

  final Widget child;

  static final ThemeData _theme = buildTheme(Brightness.light);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _theme,
      child: DefaultTextStyle.merge(style: const TextStyle(color: Parchment.ink), child: child),
    );
  }
}
