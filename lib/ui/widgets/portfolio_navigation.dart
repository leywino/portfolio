import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.router.dart';

/// Starts the shared wipe from any descendant of [Wrapper], falling back to a
/// plain route replacement outside it (tests, previews).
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
