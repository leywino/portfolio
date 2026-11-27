import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';

// ---------------------------------------------------------------------------
// Core palette — warm obsidian ground, layered charcoal surfaces, amber accent.
// Foreground tokens are intentionally high contrast so muted copy stays
// readable on every surface.
// ---------------------------------------------------------------------------

/// Page ground (deepest layer).
final Color kGround = '#16130F'.toColor();

/// Default elevated surface for cards, sheets and the menu.
final Color kSurface = '#221E1A'.toColor();

/// Second elevation, used for raised chips/badges inside a [kSurface].
final Color kSurfaceElevated = '#2A2520'.toColor();

/// Hover/selected surface.
final Color kSurfaceHover = '#302A24'.toColor();

/// Hairline borders and dividers.
final Color kBorder = '#3B342C'.toColor();

/// Emphasised border for focus and hover.
final Color kBorderStrong = '#5A4C3B'.toColor();

/// Primary ink (warm off-white).
final Color kInk = '#F5EFE6'.toColor();

/// Secondary, still-accessible muted ink.
final Color kInkMuted = '#A79E92'.toColor();

/// Low-emphasis metadata ink. Contrast on [kGround] is 5.96:1 and on
/// [kSurfaceElevated] 4.88:1, so it remains AA-readable for small labels.
final Color kInkSubtle = '#9A9184'.toColor();

/// Primary accent — warm amber/gold.
final Color kGold = '#E8B04B'.toColor();

/// Warm coral, used sparingly for emphasis on top of gold.
final Color kCoral = '#E8836D'.toColor();

/// Refined sage secondary accent.
final Color kSage = '#A8C6A0'.toColor();

// ---------------------------------------------------------------------------
// Legacy aliases. Kept so existing widgets pick up the refreshed palette
// without a sweeping rename; new code should prefer the semantic tokens above.
// ---------------------------------------------------------------------------

/// Page background.
final Color kPrimary = kGround;

/// Secondary accent.
final Color kSecondary = kSage;

final Color kPrimaryMedium = '#F2C66D'.toColor();
final Color kCoffee = '#5C4033'.toColor();
const Color kTransparent = Colors.transparent;
const Color kTeal = Colors.teal;
final Color kTeal200 = Colors.teal.shade200;
const Color kBlossom = Color(0xFF50B7CD);

/// Primary ink.
final Color kWhite = kInk;

/// Elevated surface.
final Color kDarkSlate = kSurface;
final Color kWhite50 = kInk.withValues(alpha: 0.5);
const Color kBlack = Colors.black;
const Color kBlack12 = Colors.black12;
const Color kBlack26 = Colors.black26;
const Color kDeepBlack = Color(0xFF110F0D);
final Color kGrey50 = Colors.grey.shade50;
final Color kGrey100 = Colors.grey.shade100;
final Color kGrey300 = Colors.grey.shade300;
final Color kGrey500 = Colors.grey.shade500;
const Color kGrey = Colors.grey;
final Color kBlue50 = Colors.blue.shade50;
const Color kYellow = Colors.yellow;
final Color kYellow300 = Colors.yellow.shade300;
const Color kGreen = Colors.green;
final Color kGreen100 = Colors.green.shade100;
const Color kRed = Colors.red;

/// Primary accent (historic name).
final Color kCoralPink = kGold;

/// Muted ink (historic name).
final Color kLightGray = kInkMuted;

final Color kRed100 = Colors.red.shade100;
final Color kIndigo100 = Colors.indigo.shade100;
final Color kSmokyGray = '#C9C0B4'.toColor();
final Color kVintageTan = '#BCA28F'.toColor();
final Color kParchmentCream = '#E9DDBB'.toColor();
final Color kMossGray = '#88856D'.toColor();
final Color kBrickBronze = '#5C4634'.toColor();
final Color kSepiaTone = '#B78D72'.toColor();

final List<Color> kMenuColors = [
  kSmokyGray,
  kVintageTan,
  kParchmentCream,
  kMossGray,
  kBrickBronze,
  kSepiaTone,
];

List<Color> kToolColors = [
  kTeal200,
  kRed100,
  kIndigo100,
  kBlue50,
];
