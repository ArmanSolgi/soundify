import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:soundify/main.dart';

void main() {
  testWidgets('Soundify starts with the login route', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SoundifyApp(),
      ),
    );

    expect(find.text('Login'), findsOneWidget);
  });
}
