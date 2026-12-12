import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/controllers/theme_controller.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('RockPizzaApp renders welcome screen', (tester) async {
    await tester.pumpWidget(RockPizzaApp(themeController: ThemeController()));
    expect(find.text('ROCK PIZZA'), findsOneWidget);
    expect(find.text('Masuk sebagai Member'), findsOneWidget);
  });
}
