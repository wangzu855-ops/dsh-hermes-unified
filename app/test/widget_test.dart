import 'package:flutter_test/flutter_test.dart';

import 'package:dsh_hermes_unified/main.dart';

void main() {
  testWidgets('app renders', (tester) async {
    await tester.pumpWidget(const UnifiedApp());
    expect(find.text('DSH'), findsOneWidget);
    expect(find.text('Hermes'), findsOneWidget);
  });
}
