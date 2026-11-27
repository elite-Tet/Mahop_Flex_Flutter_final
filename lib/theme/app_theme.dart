import 'package:flutter/material.dart';

/// "Daylight Board" design tokens.
/// One loud colour ([signal]) means "you can cook this". Everything else stays quiet.
class AppColors {
  AppColors._();

  static const bg = Color(0xFFEFF1EA); // page
  static const panel = Color(0xFFFFFFFF); // boards, cards
  static const slat = Color(0xFFE1E5D9); // steppers, chips, dividers
  static const ink = Color(0xFF16211A); // primary text
  static const dim = Color(0xFF56635A); // secondary text
  static const signal = Color(0xFF12873D); // "Ready" fill (white text on it passes AA)
  static const signalText = Color(0xFF0F7A36); // green used as text on light ground
  static const warn = Color(0xFFB4531B); // missing / short
  static const line = Color(0x1716211A); // hairlines
  static const danger = Color(0xFFB3261E);
}

class AppRadius {
  AppRadius._();
  static const board = 14.0;
  static const control = 8.0;
  static const chip = 4.0;
}

class AppText {
  AppText._();

  static const family = 'SFPro';

  /// Board face: heavy, tight. For screen titles, recipe names, big numbers.
  static TextStyle display(double size, {Color color = AppColors.ink}) => TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.0,
        letterSpacing: -size * 0.03,
        color: color,
      );

  /// Small uppercase label (section headers, units).
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: AppColors.dim,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.signal,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.signal,
    onPrimary: Colors.white,
    secondary: AppColors.signalText,
    surface: AppColors.panel,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.dim,
    error: AppColors.danger,
    outline: AppColors.line,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: AppText.family);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.bg,
      indicatorColor: AppColors.slat,
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: AppText.family,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected) ? AppColors.signalText : AppColors.dim,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? AppColors.signalText : AppColors.dim,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.signal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control)),
        textStyle: const TextStyle(fontFamily: AppText.family, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        backgroundColor: AppColors.slat,
        side: BorderSide.none,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control)),
        textStyle: const TextStyle(fontFamily: AppText.family, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.panel,
      hintStyle: const TextStyle(color: AppColors.dim),
      prefixIconColor: AppColors.dim,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.signal, width: 2),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(fontFamily: AppText.family, color: Colors.white, fontWeight: FontWeight.w600),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
  );
}
