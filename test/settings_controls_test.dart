import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_manager/main.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.pumpWidget(const ProcessMonitorApp());
  await tester.tap(find.text('Settings').last);
  await tester.pumpAndSettle();
}

Future<void> _openSetting(WidgetTester tester, String title) async {
  await tester.scrollUntilVisible(
    find.text(title),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.text(title).last);
  await tester.pumpAndSettle();
}

Future<void> _setSliderToMaximum(WidgetTester tester) async {
  await tester.drag(find.byType(Slider), const Offset(500, 0));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CPU threshold and idle time can be adjusted', (tester) async {
    await _openSettings(tester);

    await _openSetting(tester, 'CPU Threshold');
    await _setSliderToMaximum(tester);
    expect(find.text('100%'), findsOneWidget);

    await _openSetting(tester, 'Idle Time');
    await _setSliderToMaximum(tester);
    expect(find.text('120 min'), findsOneWidget);
  });

  testWidgets('update interval can be adjusted', (tester) async {
    await _openSettings(tester);

    await _openSetting(tester, 'Update Interval');
    await _setSliderToMaximum(tester);

    expect(find.text('60 sec'), findsOneWidget);
  });

  testWidgets('blacklisted apps can be selected', (tester) async {
    await _openSettings(tester);

    await _openSetting(tester, 'Blacklist Apps');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Instagram'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('2 apps'), findsOneWidget);
  });
}
