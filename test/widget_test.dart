import 'package:flutter_test/flutter_test.dart';
import 'package:fundus/app_state.dart';
import 'package:fundus/main.dart';

void main() {
  testWidgets('Welcome screen language choice syncs with Settings', (tester) async {
    appLanguage.value = 0;
    await tester.pumpWidget(const OptsamApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to\nOptsam Fundus'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Pick Kiswahili on the welcome screen.
    await tester.tap(find.text('SW'));
    await tester.pumpAndSettle();
    expect(appLanguage.value, 1);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Screening overview'), findsOneWidget);
    expect(find.text('Recent screenings'), findsOneWidget);
    expect(find.text('Screen'), findsOneWidget);

    await tester.tap(find.text('Patients'));
    await tester.pumpAndSettle();
    expect(find.text('Every screening, kept with the person it belongs to.'), findsOneWidget);

    // Settings uses the same shared choice, and changing it there updates the same value.
    expect(appLanguage.value, 1);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(appLanguage.value, 0);
  });
}
