import 'package:flutter_test/flutter_test.dart';
import 'package:fundus/app_state.dart';
import 'package:fundus/main.dart';

void main() {
  testWidgets('English / Kiswahili switch changes screen text', (
    tester,
  ) async {
    appLanguage.value = 0;
    await tester.pumpWidget(const OptsamApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to\nOptsam Fundus'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    // Pick Kiswahili on the welcome screen: text changes at once.
    await tester.tap(find.text('SW'));
    await tester.pumpAndSettle();
    expect(appLanguage.value, 1);
    expect(find.text('Karibu\nOptsam Fundus'), findsOneWidget);
    expect(find.text('Anza sasa'), findsOneWidget);
    expect(find.text('Lugha'), findsOneWidget);

    await tester.tap(find.text('Anza sasa'));
    await tester.pumpAndSettle();

    expect(find.text('Muhtasari wa uchunguzi'), findsOneWidget);
    expect(find.text('Uchunguzi wa hivi karibuni'), findsOneWidget);
    expect(find.text('Chunguza'), findsOneWidget);

    await tester.tap(find.text('Wagonjwa'));
    await tester.pumpAndSettle();
    expect(
      find.text('Kila uchunguzi huhifadhiwa pamoja na mtu wake.'),
      findsOneWidget,
    );

    // Settings uses the same shared choice.
    expect(appLanguage.value, 1);
    await tester.tap(find.text('Mipangilio'));
    await tester.pumpAndSettle();
    expect(find.text('Lugha'), findsOneWidget);

    // Switch back to English in Settings.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(appLanguage.value, 0);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Language'), findsOneWidget);
  });
}
