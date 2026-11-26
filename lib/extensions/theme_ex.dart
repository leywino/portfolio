import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

const bold = FontWeight.w700;
const semiBold = FontWeight.w600;
const medium = FontWeight.w500;
const light = FontWeight.w300;

extension ThemeEx on BuildContext {
  ThemeData theme() {
    return ThemeData(
      fontFamily: 'JetBrainsMono',
      appBarTheme: appBarTheme(),
      useMaterial3: true,
      scaffoldBackgroundColor: kPrimary,
      canvasColor: kPrimary,
      cardColor: kSurface,
      dividerColor: kBorder,
      hintColor: kInkSubtle,
      textTheme: textTheme().apply(
        bodyColor: kWhite,
        displayColor: kWhite,
        fontFamily: 'JetBrainsMono',
      ),
      textSelectionTheme: textSelectionTheme(),
      colorScheme: colorScheme(),
      iconTheme: iconTheme(),
      highlightColor: kTransparent,
      focusColor: kGold.withValues(alpha: 0.24),
      splashColor: kGold.withValues(alpha: 0.10),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      inputDecorationTheme: inputDecorationTheme(),
    );
  }

  AppBarTheme appBarTheme() {
    return AppBarTheme(
      backgroundColor: kTransparent,
      elevation: s0,
      titleTextStyle: Theme.of(this).textTheme.labelLarge!.copyWith(
            fontWeight: FontWeight.w700,
            color: kInk,
          ),
      foregroundColor: kInk,
      toolbarHeight: s100,
    );
  }

  InputDecorationTheme inputDecorationTheme() {
    return InputDecorationTheme(
      filled: true,
      fillColor: kTransparent,
      alignLabelWithHint: true,
      labelStyle: TextStyle(color: kInkMuted),
      hintStyle: TextStyle(color: kInkSubtle),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: kGold, width: 1.5),
      ),
    );
  }

  TextTheme textTheme() {
    return Theme.of(this).textTheme.copyWith(
          headlineLarge: headlineLarge,
          headlineMedium: headlineMedium,
          headlineSmall: headlineSmall,
          titleLarge: titleLarge,
          titleMedium: titleMedium,
          titleSmall: titleSmall,
          labelLarge: labelLarge,
          bodyLarge: bodyLarge,
          bodyMedium: bodyMedium,
          bodySmall: bodySmall,
        );
  }

  TextStyle get headlineLarge => const TextStyle(
        fontSize: s96,
        fontWeight: semiBold,
      );
  TextStyle get headlineMedium => const TextStyle(
        fontSize: s70,
        fontWeight: semiBold,
      );
  TextStyle get headlineSmall => const TextStyle(
        fontSize: s60,
        fontWeight: bold,
      );
  TextStyle get titleLarge => const TextStyle(
        fontSize: s42,
        fontWeight: bold,
      );
  TextStyle get titleMedium => const TextStyle(
        fontSize: s38,
        fontWeight: bold,
      );
  TextStyle get titleSmall => const TextStyle(
        fontSize: s32,
        fontWeight: bold,
      );
  TextStyle get labelLarge => const TextStyle(
        fontSize: s26,
        fontWeight: bold,
      );
  TextStyle get bodyLarge => const TextStyle(
        fontSize: s18,
        fontWeight: medium,
      );
  TextStyle get bodyMedium => const TextStyle(
        fontSize: s14,
        fontWeight: medium,
      );
  TextStyle get bodySmall => const TextStyle(
        fontSize: s12,
        fontWeight: medium,
      );

  TextSelectionThemeData textSelectionTheme() {
    return TextSelectionThemeData(
      cursorColor: kGold,
      selectionColor: kGold.withValues(alpha: 0.32),
      selectionHandleColor: kGold,
    );
  }

  IconThemeData iconTheme() {
    return IconThemeData(
      color: kInk,
    );
  }

  ColorScheme colorScheme() {
    return ColorScheme(
      brightness: Brightness.dark,
      primary: kGold,
      onPrimary: kGround,
      primaryContainer: kGold.withValues(alpha: 0.18),
      onPrimaryContainer: kGold,
      secondary: kSage,
      onSecondary: kGround,
      secondaryContainer: kSage.withValues(alpha: 0.16),
      onSecondaryContainer: kSage,
      error: kRed,
      onError: kWhite,
      surface: kSurface,
      onSurface: kInk,
      surfaceContainerHighest: kSurfaceElevated,
      outline: kBorder,
      outlineVariant: kBorder.withValues(alpha: 0.6),
    );
  }
}
