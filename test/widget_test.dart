import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:motodash/app/motodash_app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Login screen shows Motodash brand and sign-in form',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MotodashApp(),
      ),
    );
    // Avoid pumpAndSettle — login uses staggered entrance animations.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Motodash'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Email or phone'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
