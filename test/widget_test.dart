import 'package:flutter_test/flutter_test.dart';

import 'package:resquat_ai/app.dart';

void main() {
  testWidgets('Home screen shows main menu buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const ResquatApp());
    await tester.pumpAndSettle();

    expect(find.text('스쿼트 촬영'), findsOneWidget);
    expect(find.text('통증 부위 입력'), findsOneWidget);
    expect(find.text('PAPS 체력 입력'), findsOneWidget);
    expect(find.text('기록 보기'), findsOneWidget);
  });
}
