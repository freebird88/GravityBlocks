import 'package:flutter_test/flutter_test.dart';
import 'package:gravity_blocks/main.dart';

void main() {
  testWidgets('Gravity Blocks opens its game board', (tester) async {
    await tester.pumpWidget(const GravityBlocksApp());

    expect(find.text('GRAVITY\nBLOCKS'), findsOneWidget);
    expect(find.text('즉시 하강'), findsOneWidget);
  });
}
