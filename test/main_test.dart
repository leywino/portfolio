import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/main.dart' as app;
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUpAll(
    () => VisibilityDetectorController.instance.updateInterval = Duration.zero,
  );

  testWidgets('MainApp renders the routed application', (
    WidgetTester tester,
  ) async {
    final FlutterExceptionHandler? originalFlutterOnError =
        FlutterError.onError;
    final ErrorCallback? originalPlatformOnError =
        PlatformDispatcher.instance.onError;
    final DebugPrintCallback originalDebugPrint = debugPrint;
    addTearDown(() {
      FlutterError.onError = originalFlutterOnError;
      PlatformDispatcher.instance.onError = originalPlatformOnError;
      debugPrint = originalDebugPrint;
    });

    app.main();
    await tester.pumpAndSettle();

    expect(find.byType(app.MainApp), findsOneWidget);
    final MaterialApp materialApp = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(materialApp.title, 'Muhammad Arshad — Flutter Developer');
    expect(materialApp.debugShowCheckedModeBanner, isFalse);
    expect(materialApp.routerDelegate, isNotNull);
    expect(materialApp.routeInformationParser, isNotNull);

    final List<String> logs = <String>[];
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logs.add(message);
    };

    expect(FlutterError.onError, isNotNull);
    FlutterError.onError!(
      FlutterErrorDetails(exception: StateError('render failure')),
    );
    expect(logs.join(), contains('Unhandled error'));
    expect(logs.join(), contains('render failure'));

    expect(PlatformDispatcher.instance.onError, isNotNull);
    final bool handled = PlatformDispatcher.instance.onError!(
      ArgumentError('async failure'),
      StackTrace.current,
    );
    expect(handled, isTrue);
    expect(logs.join(), contains('async failure'));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
