import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/contact/contact_viewmodel.dart';
import 'package:personal_portfolio/ui/views/contact/widgets/contact_content.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/sections/footer_section.dart';
import 'package:visibility_detector/visibility_detector.dart';

Widget _app(Widget child, {Size size = const Size(1200, 900)}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: ThemeData.dark(useMaterial3: true),
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('contact page presents working contact actions',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ContactViewModel viewModel = ContactViewModel();
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      _app(ContactContent(viewModel: viewModel)),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(ksWorkingTogether), findsOneWidget);
    expect(find.text(ksEmail), findsOneWidget);
    expect(find.text(ksPhone), findsOneWidget);
    expect(find.text(ksEmailMe), findsOneWidget);
    expect(find.text(ksOpenToWork.toUpperCase()), findsOneWidget);
    expect(find.text(ksFindMeOnline.toUpperCase()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('copying the email shows confirmation feedback',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final List<MethodCall> clipboardCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform,
            (MethodCall call) async {
      if (call.method == 'Clipboard.setData') clipboardCalls.add(call);
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final ContactViewModel viewModel = ContactViewModel();
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(_app(ContactContent(viewModel: viewModel)));
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.byTooltip('Copy Email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(clipboardCalls, hasLength(1));
    expect(find.text(ksEmailCopied), findsOneWidget);
    expect(viewModel.isCopied(ksEmail), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('footer closes the page with contact and signature',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final HomeViewModel viewModel = HomeViewModel();
    addTearDown(viewModel.dispose);
    viewModel.init();

    await tester.pumpWidget(
      _app(
        Scaffold(
          body: SingleChildScrollView(
            child: FooterSection(viewModel: viewModel),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(ksWorkingTogether), findsOneWidget);
    expect(find.text(ksEmail), findsOneWidget);
    expect(find.text(ksMadeWith), findsOneWidget);
    expect(find.text(ksCC), findsOneWidget);
    expect(find.byTooltip(ksBackToTop), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
