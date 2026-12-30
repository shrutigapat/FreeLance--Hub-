import 'package:flutter_test/flutter_test.dart';
import 'package:freelancehub/main.dart';

void main() {
  testWidgets('FreelanceHub landing page renders', (tester) async {
    await tester.pumpWidget(const FreelanceHubApp());
    await tester.pumpAndSettle();
    expect(find.text('FreelanceHub'), findsOneWidget);
    expect(find.textContaining('Your skills.'), findsOneWidget);
  });

  testWidgets('Get started opens the registration page', (tester) async {
    await tester.pumpWidget(const FreelanceHubApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });
}
