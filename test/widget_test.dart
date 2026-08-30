import 'package:flutter_test/flutter_test.dart';
import 'package:gravity_blocks/main.dart';

void main() {
  test('unsupported wood component falls while keeping its shape', () {
    final board = List.generate(6, (_) => List<BlockKind?>.filled(3, null));
    board[1][0] = BlockKind.wood;
    board[2][0] = BlockKind.wood;

    settleUnsupportedWood(board);

    expect(board[4][0], BlockKind.wood);
    expect(board[5][0], BlockKind.wood);
    expect(board.expand((row) => row).whereType<BlockKind>().length, 2);
  });

  test('supported wood component stays fixed', () {
    final board = List.generate(5, (_) => List<BlockKind?>.filled(3, null));
    board[1][0] = BlockKind.wood;
    board[1][1] = BlockKind.wood;
    board[2][0] = BlockKind.stone;

    settleUnsupportedWood(board);

    expect(board[1][0], BlockKind.wood);
    expect(board[1][1], BlockKind.wood);
  });

  testWidgets('Gravity Blocks opens with both game modes', (tester) async {
    await tester.pumpWidget(const GravityBlocksApp());

    expect(find.text('스테이지'), findsOneWidget);
    expect(find.text('무한도전'), findsOneWidget);
  });
}
