import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/projects/widgets/project_detail_dialog.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';

import '../helpers/project_fixtures.dart';

void main() {
  testWidgets('custom button is keyboard focusable and activates',
      (WidgetTester tester) async {
    int taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CustomButton(
              text: 'View Projects',
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('project dialog closes with Escape', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => ProjectDetailDialog.show(
                context,
                buildProjectItem(title: 'Keyboard Case Study'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailDialog), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(ProjectDetailDialog), findsNothing);
  });
}
