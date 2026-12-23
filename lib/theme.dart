import 'package:material_ui/material_ui.dart';

/// Design tokens carried over from the Optsam Fundus prototype.
class AppColors {
  static const primary = Color(0xFF0A5FF2);
  static const primaryDeep = Color(0xFF0747C4);
  static const primarySoft = Color(0xFFEDF3FE);
  static const primary100 = Color(0xFFE6EEFF);
  static const primary200 = Color(0xFFC9D9FF);

  static const navy = Color(0xFF0B1229);
  static const ink = Color(0xFF111A33);
  static const muted = Color(0xFF6E7B93);
  static const hint = Color(0xFF8A96AD);

  static const page = Color(0xFFF5F8FF);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFDDE8FB);
  static const borderStrong = Color(0xFFC6D7F5);

  static const retina = Color(0xFFE8863A);
  static const retinaDeep = Color(0xFFB4531F);
  static const amber = Color(0xFFB76A00);
  static const amberSoft = Color(0xFFFFF4E0);
  static const success = Color(0xFF1F9D61);
  static const successSoft = Color(0xFFE6F6EE);
  static const danger = Color(0xFFD93636);
  static const dangerSoft = Color(0xFFFDECEC);
  static const info = primary;
  static const infoSoft = primarySoft;
}

class AppTheme {
  static const display = 'ClashDisplay';
  static const body = 'Inter';

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.page,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
      fontFamily: body,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(
            bodyColor: AppColors.ink,
            displayColor: AppColors.navy,
            fontFamily: body,
          )
          .copyWith(
            headlineLarge: const TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w700,
              fontSize: 28,
              height: 1.18,
              letterSpacing: -0.6,
              color: AppColors.navy,
            ),
            headlineMedium: const TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w700,
              fontSize: 22,
              height: 1.2,
              letterSpacing: -0.5,
              color: AppColors.navy,
            ),
            titleLarge: const TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              height: 1.25,
              letterSpacing: -0.3,
              color: AppColors.navy,
            ),
            titleMedium: const TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w600,
              fontSize: 15.5,
              height: 1.3,
              color: AppColors.navy,
            ),
            bodyLarge: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.ink,
            ),
            bodyMedium: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.ink,
            ),
            bodySmall: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.muted,
            ),
            labelLarge: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14.5),
        labelStyle: const TextStyle(color: AppColors.ink, fontSize: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
      ),
    );
  }
}

/// Reusable text styles that are not part of the Material text theme.
class AppText {
  static const screenSub = TextStyle(
    fontSize: 14,
    height: 1.5,
    color: AppColors.muted,
  );

  static const eyebrow = TextStyle(
    fontFamily: AppTheme.display,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: AppColors.primary,
  );

  static const sectionTitle = TextStyle(
    fontFamily: AppTheme.display,
    fontSize: 16.5,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
    letterSpacing: -0.2,
  );

  static const personName = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const personMeta = TextStyle(
    fontSize: 12.5,
    color: AppColors.muted,
  );
}
