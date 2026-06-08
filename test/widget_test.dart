// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:namer_app/main.dart';

void main() {
  testWidgets('To-Do app can add, complete, and remove tasks',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('To-Do List'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);

    final quickAdd = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Quick add a new task');
    await tester.enterText(quickAdd, 'Buy milk');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
    await tester.pumpAndSettle();

    final dialogField = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Task name');
    await tester.enterText(dialogField, 'Buy milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('No tasks yet'), findsNothing);
    expect(find.text('Buy milk'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    final completedText = tester.widget<Text>(find.text('Buy milk'));
    expect(completedText.style?.decoration, TextDecoration.lineThrough);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('No tasks yet'), findsOneWidget);
  });
}
