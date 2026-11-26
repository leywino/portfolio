import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/theme_ex.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/app/app.locator.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:flutter_animate/flutter_animate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setPathUrlStrategy();
  await setupLocator(stackedRouter: stackedRouter);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});
  static bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    if (!_navigated) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        stackedRouter.replaceNamed(Routes.projectsView);
      });
    }
    return ResponsiveApp(
      builder: (_) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerDelegate: stackedRouter.delegate(),
        routeInformationParser: stackedRouter.defaultRouteParser(),
        theme: context.theme(),
      ),
    ).animate().fadeIn(
          delay: const Duration(milliseconds: 50),
          duration: const Duration(milliseconds: 400),
        );
  }
}
