import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:journal_app/core/widgets/rich_text_controller.dart';

void main() {
  testWidgets('RichTextController stack overflow test', (
    WidgetTester tester,
  ) async {
    final controller = RichTextController(text: '- [ ] test\n- [x] test 2');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(controller: controller)),
      ),
    );
    expect(find.byType(TextField), findsOneWidget);

    // Also try to simulate a tap to see if it responds? We can just see if it crashes on build.
  });
}
