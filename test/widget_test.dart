import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('can add and filter a task', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const TaskManagerApp());
    expect(find.text('No tasks yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Write project brief',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add task'));
    await tester.pump();

    expect(find.text('Write project brief'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    await tester.tap(find.text('Completed'));
    await tester.pump();
    expect(find.text('No completed tasks'), findsOneWidget);
  });
}
