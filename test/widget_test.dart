import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zanzisoko/main.dart';

void main() {
  testWidgets('ZanziSokoApp renders Explore tab', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ZanziSokoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ZanziSoko'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
  });
}
