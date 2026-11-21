import 'package:flutter_test/flutter_test.dart';
import 'package:kuhy_credit/kuhy_credit.dart';

import 'widget_helpers.dart';

void main() {
  testWidgets('the character list shows the shared kuhy credit logo', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(KuhyCredit), findsOneWidget);
  });
}
