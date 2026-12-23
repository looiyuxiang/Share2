import 'package:flutter/material.dart';

/// Colours taken from the old HTML app (reference/index.html).
abstract final class AppColors {
  static const purple = Color(0xFF2E1452);
  static const gold = Color(0xFFD4AF37);

  static const creamBg = Color(0xFFF6F0E2);
  static const creamCard = Color(0xFFFFFDF8);
  static const ink = Color(0xFF1A1024);
  static const mute = Color(0xFF685C70);
  static const line = Color(0xFFE2D5B8);

  static const nightBg = Color(0xFF110A1C);
  static const nightCard = Color(0xFF1B1229);
  static const nightInk = Color(0xFFF6EFE0);
  static const nightMute = Color(0xFFB9ABC4);
  static const nightLine = Color(0xFF36284A);

  // Untung, normal spend, rugi / over limit. Light then dark.
  static const green = Color(0xFF178A55);
  static const greenDark = Color(0xFF4FD48F);
  static const orange = Color(0xFFE08A1E);
  static const orangeDark = Color(0xFFFFAD4D);
  static const red = Color(0xFFC62F45);
  static const redDark = Color(0xFFFF7086);
}

/// Extra colours that Material's ColorScheme has no slot for.
@immutable
class MoneyColors extends ThemeExtension<MoneyColors> {
  const MoneyColors({
    required this.untung,
    required this.rugi,
    required this.normal,
    required this.mute,
  });

  final Color untung;
  final Color rugi;
  final Color normal;
  final Color mute;

  static const light = MoneyColors(
    untung: AppColors.green,
    rugi: AppColors.red,
    normal: AppColors.orange,
    mute: AppColors.mute,
  );
  static const dark = MoneyColors(
    untung: AppColors.greenDark,
    rugi: AppColors.redDark,
    normal: AppColors.orangeDark,
    mute: AppColors.nightMute,
  );

  @override
  MoneyColors copyWith({
    Color? untung,
    Color? rugi,
    Color? normal,
    Color? mute,
  }) => MoneyColors(
    untung: untung ?? this.untung,
    rugi: rugi ?? this.rugi,
    normal: normal ?? this.normal,
    mute: mute ?? this.mute,
  );

  @override
  MoneyColors lerp(MoneyColors? other, double t) {
    if (other == null) return this;
    return MoneyColors(
      untung: Color.lerp(untung, other.untung, t)!,
      rugi: Color.lerp(rugi, other.rugi, t)!,
      normal: Color.lerp(normal, other.normal, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
    );
  }
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final bg = dark ? AppColors.nightBg : AppColors.creamBg;
  final card = dark ? AppColors.nightCard : AppColors.creamCard;
  final ink = dark ? AppColors.nightInk : AppColors.ink;
  final line = dark ? AppColors.nightLine : AppColors.line;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? AppColors.gold : AppColors.purple,
    onPrimary: dark ? AppColors.purple : Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.purple,
    error: dark ? AppColors.redDark : AppColors.red,
    onError: Colors.white,
    surface: bg,
    onSurface: ink,
    surfaceContainerLowest: card,
    surfaceContainerLow: card,
    surfaceContainer: card,
    outline: line,
    outlineVariant: line,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    fontFamily: 'Inter',
    // Chinese comes from the phone's own font. This name only matters to
    // tool/play_pictures.dart, which loads one: tests have no phone fonts.
    fontFamilyFallback: const ['ChineseForPictures'],
  );

  final text = base.textTheme.copyWith(
    displaySmall: base.textTheme.displaySmall?.copyWith(
      fontFamily: 'DMSerifDisplay',
    ),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontFamily: 'DMSerifDisplay',
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontFamily: 'DMSerifDisplay',
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w800,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w600,
    ),
  );

  return base.copyWith(
    textTheme: text,
    extensions: [dark ? MoneyColors.dark : MoneyColors.light],
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(color: ink),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      // In line with the text and buttons around it.
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: AppColors.gold.withValues(alpha: 0.35),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? scheme.primary : ink,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.purple,
    ),
  );
}
