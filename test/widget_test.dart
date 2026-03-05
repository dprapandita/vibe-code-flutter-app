import 'package:flutter_test/flutter_test.dart';
import 'package:journal_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App should load', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: SpiritJournalApp()));

    // Verify that the title is present.
    expect(find.text('SpiritJournal'), findsOneWidget);
  });
}
