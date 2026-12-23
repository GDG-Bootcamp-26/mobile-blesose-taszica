import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taszica/app.dart';
import 'package:taszica/features/home/home_page.dart';

void main() {
  Finder homeDismissible() => find.descendant(
        of: find.byType(HomePage),
        matching: find.byType(Dismissible),
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> addTask(WidgetTester tester, String title) async {
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, title);
    await tester.tap(find.text('Choose a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
  }

  testWidgets('add a task, save it, then mark it completed', (tester) async {
    await tester.pumpWidget(const TaszicaApp());
    await tester.pumpAndSettle();

    // Empty home screen.
    expect(find.text('No tasks yet'), findsOneWidget);

    // Open the add-task form.
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    // Empty title is rejected.
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task title.'), findsOneWidget);

    // Fill the form.
    await tester.enterText(
      find.byType(TextFormField).first,
      'Chemistry lab report',
    );
    await tester.tap(find.text('Choose a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    // The task is on the home screen: in the list and in "Due today".
    expect(homeDismissible(), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HomePage),
        matching: find.text('Chemistry lab report'),
      ),
      findsNWidgets(2),
    );
    // The "Pending" filter chip, the summary label and the tile status.
    expect(find.text('Pending'), findsNWidgets(3));

    // Toggle it to completed.
    await tester.ensureVisible(homeDismissible());
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: homeDismissible(),
        matching: find.text('Chemistry lab report'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsNWidgets(3)); // chip + summary + tile
    expect(find.text('Pending'), findsNWidgets(2)); // chip + summary
  });

  testWidgets('search hides tasks that do not match', (tester) async {
    await tester.pumpWidget(const TaszicaApp());
    await tester.pumpAndSettle();
    await addTask(tester, 'Chemistry lab report');

    await tester.enterText(
      find.descendant(
        of: find.byType(HomePage),
        matching: find.byType(TextField),
      ),
      'math',
    );
    await tester.pumpAndSettle();

    expect(find.text('No tasks match your search.'), findsOneWidget);
    expect(homeDismissible(), findsNothing);
  });

  testWidgets('delete with swipe can be undone', (tester) async {
    await tester.pumpWidget(const TaszicaApp());
    await tester.pumpAndSettle();
    await addTask(tester, 'Chemistry lab report');

    await tester.ensureVisible(homeDismissible());
    await tester.pumpAndSettle();
    await tester.drag(homeDismissible(), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(homeDismissible(), findsNothing);
    expect(find.text('Task deleted.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(homeDismissible(), findsOneWidget);
  });

  testWidgets('type tabs show only tasks of that type', (tester) async {
    await tester.pumpWidget(const TaszicaApp());
    await tester.pumpAndSettle();
    await addTask(tester, 'Chemistry lab report');

    await tester.tap(find.text('Tests'));
    await tester.pumpAndSettle();
    expect(find.text('Chemistry lab report'), findsNothing);

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Chemistry lab report'), findsOneWidget);
  });
}
