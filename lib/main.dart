import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/theme_ex.dart';
import 'package:responsive_builder/responsive_builder.dart';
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

  @override
  Widget build(BuildContext context) {
    return ResponsiveApp(
      builder: (_) {
        final Widget app = MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerDelegate: stackedRouter.delegate(),
          routeInformationParser: stackedRouter.defaultRouteParser(),
          theme: context.theme(),
        );
        final bool reduceMotion = WidgetsBinding.instance.platformDispatcher
            .accessibilityFeatures.disableAnimations;
        if (reduceMotion) return app;
        return app.animate().fadeIn(
              delay: const Duration(milliseconds: 50),
              duration: const Duration(milliseconds: 400),
            );
      },
    );
  }
}
