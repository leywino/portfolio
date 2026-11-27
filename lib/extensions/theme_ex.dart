import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

const bold = FontWeight.w700;
const semiBold = FontWeight.w600;
const medium = FontWeight.w500;
const light = FontWeight.w300;

// ---------------------------------------------------------------------------
// Editorial type scale. Heights and tracking are part of the design, not
// per-widget afterthoughts: displays stay tight, body copy stays readable.
// ---------------------------------------------------------------------------

const TextStyle kDisplayLarge = TextStyle(
  fontSize: s80,
  fontWeight: semiBold,
  height: 1.04,
  letterSpacing: -2.0,
);

const TextStyle kDisplayMedium = TextStyle(
  fontSize: s60,
  fontWeight: semiBold,
  height: 1.08,
  letterSpacing: -1.4,
);

const TextStyle kDisplaySmall = TextStyle(
  fontSize: s42,
  fontWeight: semiBold,
  height: 1.12,
  letterSpacing: -0.8,
);

const TextStyle kHeadlineLarge = TextStyle(
  fontSize: s38,
  fontWeight: semiBold,
  height: 1.18,
  letterSpacing: -0.6,
);

const TextStyle kHeadlineMedium = TextStyle(
  fontSize: s32,
  fontWeight: semiBold,
  height: 1.2,
  letterSpacing: -0.4,
);

const TextStyle kHeadlineSmall = TextStyle(
  fontSize: s26,
  fontWeight: bold,
  height: 1.24,
  letterSpacing: -0.2,
);

const TextStyle kTitleLarge = TextStyle(
  fontSize: s24,
  fontWeight: bold,
  height: 1.28,
  letterSpacing: -0.2,
);

const TextStyle kTitleMedium = TextStyle(
  fontSize: s20,
  fontWeight: semiBold,
  height: 1.32,
  letterSpacing: -0.1,
);

const TextStyle kTitleSmall = TextStyle(
  fontSize: s18,
  fontWeight: semiBold,
  height: 1.35,
);

const TextStyle kLabelLarge = TextStyle(
  fontSize: s14,
  fontWeight: semiBold,
  height: 1.35,
  letterSpacing: 0.2,
);

const TextStyle kBodyLarge = TextStyle(
  fontSize: s16,
  fontWeight: medium,
  height: 1.7,
  letterSpacing: 0.1,
);

const TextStyle kBodyMedium = TextStyle(
  fontSize: s14,
  fontWeight: medium,
  height: 1.65,
  letterSpacing: 0.1,
);

const TextStyle kBodySmall = TextStyle(
  fontSize: s12,
  fontWeight: medium,
  height: 1.5,
  letterSpacing: 0.4,
);

/// Single application theme. Built once and shared by every route, which
/// avoids rebuilding the full style graph on each `context.theme()` call.
final ThemeData portfolioTheme = _buildPortfolioTheme();

ThemeData _buildPortfolioTheme() {
  final TextTheme base = ThemeData.dark(useMaterial3: true).textTheme;
  final TextTheme textTheme = base
      .copyWith(
        displayLarge: kDisplayLarge,
        displayMedium: kDisplayMedium,
        displaySmall: kDisplaySmall,
        headlineLarge: kHeadlineLarge,
        headlineMedium: kHeadlineMedium,
        headlineSmall: kHeadlineSmall,
        titleLarge: kTitleLarge,
        titleMedium: kTitleMedium,
        titleSmall: kTitleSmall,
        labelLarge: kLabelLarge,
        bodyLarge: kBodyLarge,
        bodyMedium: kBodyMedium,
        bodySmall: kBodySmall,
      )
      .apply(
        bodyColor: kInk,
        displayColor: kInk,
        fontFamily: 'JetBrainsMono',
      );

  final ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: kGold,
    onPrimary: kGround,
    primaryContainer: kSurfaceElevated,
    onPrimaryContainer: kGold,
    secondary: kSage,
    onSecondary: kGround,
    secondaryContainer: kSurfaceElevated,
    onSecondaryContainer: kSage,
    error: kRed,
    onError: kWhite,
    surface: kSurface,
    onSurface: kInk,
    surfaceContainerHighest: kSurfaceElevated,
    outline: kBorder,
    outlineVariant: kBorderStrong,
  );

  return ThemeData(
    fontFamily: 'JetBrainsMono',
    useMaterial3: true,
    scaffoldBackgroundColor: kGround,
    canvasColor: kGround,
    cardColor: kSurface,
    dividerColor: kBorder,
    hintColor: kInkSubtle,
    textTheme: textTheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: kGold,
      selectionColor: kGold.withValues(alpha: 0.32),
      selectionHandleColor: kGold,
    ),
    colorScheme: colorScheme,
    iconTheme: IconThemeData(color: kInk),
    highlightColor: kTransparent,
    focusColor: kGold.withValues(alpha: 0.24),
    splashColor: kGold.withValues(alpha: 0.10),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    appBarTheme: AppBarTheme(
      backgroundColor: kTransparent,
      elevation: s0,
      foregroundColor: kInk,
      toolbarHeight: s100,
      titleTextStyle: textTheme.labelLarge?.copyWith(
        fontWeight: bold,
        color: kInk,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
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
    ),
  );
}

extension ThemeEx on BuildContext {
  /// The one application theme. Kept as a method for call-site compatibility.
  ThemeData theme() => portfolioTheme;

  TextTheme textTheme() => portfolioTheme.textTheme;

  TextStyle get displayLarge => kDisplayLarge;
  TextStyle get displayMedium => kDisplayMedium;
  TextStyle get displaySmall => kDisplaySmall;
  TextStyle get headlineLarge => kHeadlineLarge;
  TextStyle get headlineMedium => kHeadlineMedium;
  TextStyle get headlineSmall => kHeadlineSmall;
  TextStyle get titleLarge => kTitleLarge;
  TextStyle get titleMedium => kTitleMedium;
  TextStyle get titleSmall => kTitleSmall;
  TextStyle get labelLarge => kLabelLarge;
  TextStyle get bodyLarge => kBodyLarge;
  TextStyle get bodyMedium => kBodyMedium;
  TextStyle get bodySmall => kBodySmall;
}
