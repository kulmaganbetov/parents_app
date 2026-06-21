import 'package:flutter_test/flutter_test.dart';
import 'package:physics_ar_app/main.dart';
import 'package:physics_ar_app/presentation/providers/locale_provider.dart';

void main() {
  testWidgets('Parent monitor app smoke test', (WidgetTester tester) async {
    final localeProvider = LocaleProvider();
    await localeProvider.loadLocale();
    await tester.pumpWidget(ParentMonitorApp(localeProvider: localeProvider));
    expect(find.byType(ParentMonitorApp), findsOneWidget);
  });
}
