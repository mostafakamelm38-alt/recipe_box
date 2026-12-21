import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_box/widgets/state_views.dart';

/// A tiny widget test, so `flutter test` has something real to run.
void main() {
  testWidgets('EmptyView shows its message', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EmptyView(message: 'No recipes yet')),
      ),
    );

    expect(find.text('No recipes yet'), findsOneWidget);
  });

  testWidgets('ErrorView shows the message and the retry button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(message: 'No internet connection.', onRetry: () {}),
        ),
      ),
    );

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
