import 'package:flutter_test/flutter_test.dart';
import 'package:gravity_blocks/main.dart';

void main() {
  testWidgets('Gravity Blocks opens with both game modes', (tester) async {
    await tester.pumpWidget(const GravityBlocksApp());

    expect(find.text('스테이지'), findsOneWidget);
    expect(find.text('무한도전'), findsOneWidget);
  });
}
