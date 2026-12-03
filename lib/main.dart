import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/theme_ex.dart';
import 'package:personal_portfolio/app/app.locator.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        _reportError(details.exception, details.stack ?? StackTrace.empty);
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        _reportError(error, stack);
        return true;
      };

      setPathUrlStrategy();
      await setupLocator(stackedRouter: stackedRouter);
      runApp(const MainApp());
    },
    (Object error, StackTrace stack) => _reportError(error, stack),
  );
}

void _reportError(Object error, StackTrace stack) {
  // Hook point for a crash reporting service (Sentry, Crashlytics, etc.).
  debugPrint('Unhandled error: $error\n$stack');
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Widget app = MaterialApp.router(
      title: 'Muhammad Arshad — Flutter Developer',
      debugShowCheckedModeBanner: false,
      routerDelegate: stackedRouter.delegate(),
      routeInformationParser: stackedRouter.defaultRouteParser(),
      theme: context.theme(),
    );
    final bool reduceMotion = WidgetsBinding
        .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (reduceMotion) return app;
    return app.animate().fadeIn(
          delay: const Duration(milliseconds: 50),
          duration: const Duration(milliseconds: 400),
        );
  }
}
