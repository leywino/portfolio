import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.router.dart';

/// Gives any descendant of [Wrapper] a way to start the shared sector-wipe
/// transition instead of calling `stackedRouter.replaceNamed` directly.
///
/// Direct route replacements swap the page instantly and skip the wipe, which
/// reads as a hard cut next to menu navigation. [PortfolioNavigation.to]
/// therefore prefers the wrapper transition and only falls back to a plain
/// replacement when it is used outside a [Wrapper] (tests, previews).
class PortfolioNavigation extends InheritedWidget {
  const PortfolioNavigation({
    super.key,
    required this.navigate,
    required super.child,
  });

  final ValueChanged<String> navigate;

  static void to(BuildContext context, String routeName) {
    final PortfolioNavigation? navigation =
        context.getInheritedWidgetOfExactType<PortfolioNavigation>();
    if (navigation != null) {
      navigation.navigate(routeName);
      return;
    }
    stackedRouter.replaceNamed(routeName);
  }

  @override
  bool updateShouldNotify(PortfolioNavigation oldWidget) =>
      navigate != oldWidget.navigate;
}
