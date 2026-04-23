import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:like_a_local/app.dart';
import 'package:like_a_local/core/services/app_services.dart';

void main() {
  testWidgets('splash screen renders primary onboarding CTA', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final services = await AppServices.bootstrap(
      initializePlatformServices: false,
    );

    await tester.pumpWidget(LikeALocalApp(services: services));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Explore like a local'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
