import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/main.dart';

void main() {
  testWidgets('theme setting switches the app to light mode', (tester) async {
    await tester.pumpWidget(const ProcessMonitorApp());

    final darkTheme = Theme.of(tester.element(find.byType(ProcessMonitorHome)));
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.scaffoldBackgroundColor, const Color(0xFF0F0F0F));
    expect(darkTheme.colorScheme.primary, const Color(0xFF5DD62C));

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Light Mode'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Light Mode'));
    await tester.pumpAndSettle();

    final lightTheme = Theme.of(
      tester.element(find.byType(ProcessMonitorHome)),
    );
    expect(lightTheme.brightness, Brightness.light);
    expect(lightTheme.scaffoldBackgroundColor, Colors.white);
    expect(lightTheme.colorScheme.primary, const Color(0xFF525AFF));
  });
}
