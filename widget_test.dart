import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shabakaty_plus/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the Shabakaty Plus app title', (tester) async {
    await tester.pumpWidget(const ShabakatyApp());
    await tester.pumpAndSettle();
    expect(find.text('شبكتي بلس'), findsOneWidget);
  });
}
