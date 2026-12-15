import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/main.dart';

void main() {
  testWidgets('force-terminated apps appear in All and Terminations activity', (
    tester,
  ) async {
    await tester.pumpWidget(const ProcessMonitorApp());

    await tester.tap(find.text('Processes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chrome').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Terminate Process'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminate').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Activity').last);
    await tester.pumpAndSettle();
    expect(find.text('Chrome force terminated'), findsOneWidget);

    await tester.tap(find.text('Terminations'));
    await tester.pumpAndSettle();
    expect(find.text('Chrome force terminated'), findsOneWidget);
  });
}
