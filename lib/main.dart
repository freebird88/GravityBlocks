import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(const GravityBlocksApp());

class GravityBlocksApp extends StatelessWidget {
  const GravityBlocksApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Gravity Blocks',
    theme: ThemeData(useMaterial3: true, fontFamily: 'sans'),
    home: const ModeSelectPage(),
  );
}

enum BlockKind { wood, stone, iron, awl }

enum GameMode { stage, endless }

class ModeSelectPage extends StatelessWidget {
  const ModeSelectPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff110907),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'GRAVITY\nBLOCKS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xffffe4c4),
                    fontSize: 42,
                    height: .85,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '재질로 지형을 바꾸는 낙하 퍼즐',
                  style: TextStyle(
                    color: Color(0xffd6a779),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 36),
                _ModeCard(
                  icon: Icons.translate_rounded,
                  title: '스테이지',
                  subtitle: '한글의 조립 · ㄱ부터 가까지',
                  color: const Color(0xffe6a04f),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GamePage(mode: GameMode.stage),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                _ModeCard(
                  icon: Icons.all_inclusive_rounded,
                  title: '무한도전',
                  subtitle: '끝없이 쌓고, 무너뜨리고, 생존하세요',
                  color: const Color(0xffef6c2b),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GamePage(mode: GameMode.endless),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xff513126),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 42),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xffffdbba),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70),
          ],
        ),
      ),
    ),
  );
}

class Piece {
  Piece(this.cells, {this.x = 0, this.y = 0});
  List<PieceCell> cells;
  int x;
  int y;

  Piece copy() => Piece(List.of(cells), x: x, y: y);
  void rotate() {
    cells = cells.map((cell) => cell.rotated()).toList();
    final minX = cells.map((cell) => cell.offset.x).reduce(min);
    final minY = cells.map((cell) => cell.offset.y).reduce(min);
    cells = cells.map((cell) => cell.translated(-minX, -minY)).toList();
  }
}

class PieceCell {
  const PieceCell(this.offset, this.kind);
  final Point<int> offset;
  final BlockKind kind;

  PieceCell rotated() => PieceCell(Point<int>(-offset.y, offset.x), kind);
  PieceCell translated(int x, int y) =>
      PieceCell(Point<int>(offset.x + x, offset.y + y), kind);
}

void settleUnsupportedWood(List<List<BlockKind?>> board) {
  if (board.isEmpty || board.first.isEmpty) return;
  final rowCount = board.length;
  final columnCount = board.first.length;

  while (true) {
    final visited = List.generate(
      rowCount,
      (_) => List.filled(columnCount, false),
    );
    final components = <List<Point<int>>>[];

    for (var y = rowCount - 1; y >= 0; y--) {
      for (var x = 0; x < columnCount; x++) {
        if (visited[y][x] || board[y][x] != BlockKind.wood) continue;
        final component = <Point<int>>[];
        final pending = <Point<int>>[Point(x, y)];
        visited[y][x] = true;

        while (pending.isNotEmpty) {
          final cell = pending.removeLast();
          component.add(cell);
          for (final offset in const [
            Point<int>(-1, 0),
            Point<int>(1, 0),
            Point<int>(0, -1),
            Point<int>(0, 1),
          ]) {
            final nx = cell.x + offset.x;
            final ny = cell.y + offset.y;
            if (nx < 0 || nx >= columnCount || ny < 0 || ny >= rowCount) {
              continue;
            }
            if (!visited[ny][nx] && board[ny][nx] == BlockKind.wood) {
              visited[ny][nx] = true;
              pending.add(Point(nx, ny));
            }
          }
        }
        components.add(component);
      }
    }

    var moved = false;
    for (final component in components) {
      final cells = component.toSet();
      final canFall = component.every((cell) {
        final belowY = cell.y + 1;
        return belowY < rowCount &&
            (board[belowY][cell.x] == null ||
                cells.contains(Point<int>(cell.x, belowY)));
      });
      if (!canFall) continue;

      for (final cell in component) {
        board[cell.y][cell.x] = null;
      }
      for (final cell in component) {
        board[cell.y + 1][cell.x] = BlockKind.wood;
      }
      moved = true;
    }
    if (!moved) return;
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.mode});
  final GameMode mode;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // This keeps nearly the same board ratio while making cells about 20%
  // larger than the previous 18x32 layout.
  static const columns = 15;
  static const rows = 27;
  final random = Random();
  late List<List<BlockKind?>> board;
  late Piece current;
  Timer? ticker;
  int score = 0;
  int level = 1;
  int stage = 1;
  int combo = 0;
  bool isOver = false;
  bool isStageClear = false;
  double drag = 0;

  String get _stageTheme => switch (stage) {
    1 => '자음 ㄱ',
    2 => '모음 ㅏ',
    3 => '글자 가',
    _ => '한글 조합 $stage',
  };

  int get _stageTarget => 240 + (stage - 1) * 220;

  @override
  void initState() {
    super.initState();
    _newGame();
    ticker = Timer.periodic(const Duration(milliseconds: 580), (_) => _step());
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  void _newGame() {
    board = List.generate(rows, (_) => List.filled(columns, null));
    score = 0;
    level = 1;
    combo = 0;
    isOver = false;
    isStageClear = false;
    current = _spawn();
  }

  Piece _spawn() {
    final shapes = <List<Point<int>>>[
      [
        const Point(0, 0),
        const Point(1, 0),
        const Point(0, 1),
        const Point(1, 1),
      ],
      [
        const Point(0, 0),
        const Point(1, 0),
        const Point(2, 0),
        const Point(1, 1),
      ],
      [
        const Point(0, 0),
        const Point(1, 0),
        const Point(2, 0),
        const Point(3, 0),
      ],
      [
        const Point(0, 0),
        const Point(0, 1),
        const Point(0, 2),
        const Point(0, 3),
      ],
      [
        const Point(0, 0),
        const Point(1, 0),
        const Point(1, 1),
        const Point(2, 1),
      ],
    ];
    final shape = shapes[random.nextInt(shapes.length)];
    final shapeWidth = shape.map((cell) => cell.x).reduce(max) + 1;
    final roll = random.nextInt(100);
    // 50% stone, 20% iron, 10% awl, 20% all-wood. A special piece has
    // exactly one special cell; its other three cells are always wood.
    final special = switch (roll) {
      < 50 => BlockKind.stone,
      < 70 => BlockKind.iron,
      < 80 => BlockKind.awl,
      _ => null,
    };
    final specialIndex = special == null ? -1 : random.nextInt(shape.length);
    return Piece(
      List.generate(
        shape.length,
        (index) => PieceCell(
          shape[index],
          index == specialIndex ? special! : BlockKind.wood,
        ),
      ),
      x: (columns - shapeWidth) ~/ 2,
    );
  }

  bool _fits(Piece piece, {int dx = 0, int dy = 0}) => piece.cells.every((p) {
    final x = piece.x + p.offset.x + dx;
    final y = piece.y + p.offset.y + dy;
    return x >= 0 && x < columns && y < rows && (y < 0 || board[y][x] == null);
  });

  void _step() {
    if (isOver || isStageClear) return;
    if (_fits(current, dy: 1)) {
      setState(() => current.y++);
    } else {
      _lock();
    }
  }

  void _move(int dx) {
    if (!isOver && !isStageClear && _fits(current, dx: dx)) {
      setState(() => current.x += dx);
    }
  }

  void _rotate() {
    if (isOver || isStageClear) return;
    final trial = current.copy()..rotate();
    if (_fits(trial)) setState(() => current = trial);
  }

  void _hardDrop() {
    if (isOver || isStageClear) return;
    setState(() {
      while (_fits(current, dy: 1)) {
        current.y++;
      }
    });
    _lock();
  }

  void _lock() {
    setState(() {
      for (final p in current.cells) {
        final x = current.x + p.offset.x;
        final y = current.y + p.offset.y;
        if (y >= 0 && y < rows) board[y][x] = p.kind;
      }
      _resolveMaterialPhysics();
      _clearLines();
      if (widget.mode == GameMode.stage && score >= _stageTarget) {
        isStageClear = true;
        return;
      }
      current = _spawn();
      if (!_fits(current)) isOver = true;
    });
  }

  void _nextStage() {
    setState(() {
      stage++;
      _newGame();
    });
  }

  void _resolveMaterialPhysics() {
    // Stone slides/falls through any vertical gap. Iron also pushes wood down
    // when it has a free cell beneath it. Awls drill only through wood.
    for (var pass = 0; pass < rows; pass++) {
      for (var y = rows - 2; y >= 0; y--) {
        for (var x = 0; x < columns; x++) {
          final kind = board[y][x];
          if (kind == BlockKind.stone && board[y + 1][x] == null) {
            board[y + 1][x] = kind;
            board[y][x] = null;
          } else if (kind == BlockKind.iron &&
              board[y + 1][x] == BlockKind.wood &&
              y + 2 < rows &&
              board[y + 2][x] == null) {
            board[y + 2][x] = BlockKind.wood;
            board[y + 1][x] = kind;
            board[y][x] = null;
          } else if (kind == BlockKind.awl &&
              board[y + 1][x] == BlockKind.wood) {
            board[y + 1][x] = null;
            board[y][x] = null;
            var destination = y + 1;
            while (destination + 1 < rows &&
                board[destination + 1][x] == null) {
              destination++;
            }
            board[destination][x] = BlockKind.awl;
            score += 35;
          }
        }
      }
    }
    settleUnsupportedWood(board);
  }

  void _clearLines() {
    var cleared = 0;
    for (var y = rows - 1; y >= 0; y--) {
      if (board[y].every((cell) => cell != null)) {
        board.removeAt(y);
        board.insert(0, List.filled(columns, null));
        cleared++;
        y++;
      }
    }
    if (cleared > 0) {
      combo++;
      score += cleared * 100 * combo;
      level = 1 + score ~/ 1200;
    } else {
      combo = 0;
    }
  }

  int _ghostY() {
    var y = current.y;
    while (_fits(current, dy: y - current.y + 1)) {
      y++;
    }
    return y;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff110907),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Reserve thumb-friendly room for the fixed control bar.
            final boardHeight = min(constraints.maxHeight * .52, 680.0);
            final boardWidth = min(
              constraints.maxWidth - 28,
              boardHeight * columns / rows,
            );
            return Center(
              child: SizedBox(
                width: min(constraints.maxWidth, 500),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _TopBar(
                      level: widget.mode == GameMode.stage ? stage : level,
                      score: score,
                      label: widget.mode == GameMode.stage ? 'STAGE' : 'LEVEL',
                    ),
                    if (widget.mode == GameMode.stage)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '한글 스테이지 $stage · $_stageTheme  ·  목표 $_stageTarget',
                          style: const TextStyle(
                            color: Color(0xffffd7aa),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onPanUpdate: (d) {
                        drag += d.delta.dx;
                        if (drag.abs() > 22) {
                          _move(drag.isNegative ? -1 : 1);
                          drag = 0;
                        }
                        if (d.delta.dy > 10) _step();
                      },
                      onPanEnd: (_) => drag = 0,
                      child: Container(
                        width: boardWidth,
                        height: boardHeight,
                        decoration: BoxDecoration(
                          color: const Color(0xff240d08),
                          border: Border.all(
                            color: const Color(0xffd9964e),
                            width: 8,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black,
                              blurRadius: 16,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(
                              painter: BoardPainter(
                                board,
                                current,
                                _ghostY(),
                                isOver,
                              ),
                            ),
                            if (isStageClear)
                              ColoredBox(
                                color: const Color(0xbb1d0803),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'STAGE CLEAR!',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 27,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '$_stageTheme 완성',
                                        style: const TextStyle(
                                          color: Color(0xffffd5a4),
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      FilledButton.icon(
                                        onPressed: _nextStage,
                                        icon: const Icon(
                                          Icons.arrow_forward_rounded,
                                        ),
                                        label: const Text('다음 스테이지'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Row(
                        children: [
                          _Legend(kind: BlockKind.wood, label: '고정'),
                          _Legend(kind: BlockKind.stone, label: '낙하'),
                          _Legend(kind: BlockKind.iron, label: '압축'),
                          _Legend(kind: BlockKind.awl, label: '관통'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _GameControl(
                                  icon: Icons.chevron_left_rounded,
                                  label: '왼쪽 이동',
                                  onPressed: () => _move(-1),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _GameControl(
                                  icon: Icons.chevron_right_rounded,
                                  label: '오른쪽 이동',
                                  onPressed: () => _move(1),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _GameControl(
                                  icon: Icons.rotate_right_rounded,
                                  label: '회전',
                                  onPressed: _rotate,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  style: _dropButtonStyle(),
                                  onPressed: _step,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                  ),
                                  label: const Text(
                                    '한 칸 내림',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.icon(
                                  style: _dropButtonStyle(),
                                  onPressed: _hardDrop,
                                  icon: const Icon(Icons.south_rounded),
                                  label: const Text(
                                    '즉시 하강',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isOver)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FilledButton(
                          onPressed: () => setState(_newGame),
                          child: const Text('다시 시작'),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  ButtonStyle _dropButtonStyle() => FilledButton.styleFrom(
    minimumSize: const Size(0, 58),
    backgroundColor: const Color(0xffe86e28),
    foregroundColor: Colors.white,
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.level,
    required this.score,
    required this.label,
  });
  final int level;
  final int score;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 14),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xff513126),
      border: Border.all(color: const Color(0xffd9964e), width: 5),
      boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 5)],
    ),
    child: Row(
      children: [
        Text(
          '$label\n$level',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            height: 1.05,
            fontWeight: FontWeight.w900,
          ),
        ),
        Expanded(
          child: Text(
            '$score',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xfffff0dd),
              fontSize: 38,
              fontWeight: FontWeight.w900,
              shadows: [Shadow(color: Colors.black, offset: Offset(2, 3))],
            ),
          ),
        ),
        const Text(
          'GRAVITY\nBLOCKS',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.05,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.kind, required this.label});
  final BlockKind kind;
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: BoardPainter.color(kind),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xffffdfbd),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

class _GameControl extends StatelessWidget {
  const _GameControl({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: const Color(0xff513126),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: double.infinity,
          height: 58,
          child: Icon(icon, color: Colors.white, size: 36),
        ),
      ),
    ),
  );
}

class BoardPainter extends CustomPainter {
  BoardPainter(this.board, this.current, this.ghostY, this.over);
  final List<List<BlockKind?>> board;
  final Piece current;
  final int ghostY;
  final bool over;
  static Color color(BlockKind kind) => switch (kind) {
    BlockKind.wood => const Color(0xffda964d),
    BlockKind.stone => const Color(0xff9aa4a5),
    BlockKind.iron => const Color(0xff60717d),
    BlockKind.awl => const Color(0xffee6331),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / _GamePageState.columns;
    final cellH = size.height / _GamePageState.rows;
    final wood = Paint()..color = const Color(0xff35100b);
    canvas.drawRect(Offset.zero & size, wood);
    final grain = Paint()
      ..color = const Color(0x553f1b12)
      ..strokeWidth = 1.5;
    for (var x = 7.0; x < size.width; x += 19) {
      canvas.drawLine(Offset(x, 0), Offset(x - 5, size.height), grain);
    }
    for (var y = 0; y < _GamePageState.rows; y++) {
      for (var x = 0; x < _GamePageState.columns; x++) {
        final kind = board[y][x];
        if (kind != null) {
          _block(
            canvas,
            Rect.fromLTWH(x * cellW + 1, y * cellH + 1, cellW - 2, cellH - 2),
            kind,
          );
        }
      }
    }
    for (final p in current.cells) {
      final gx = current.x + p.offset.x;
      final gy = ghostY + p.offset.y;
      if (gy >= 0) {
        _block(
          canvas,
          Rect.fromLTWH(gx * cellW + 3, gy * cellH + 3, cellW - 6, cellH - 6),
          p.kind,
          ghost: true,
        );
      }
    }
    for (final p in current.cells) {
      final x = current.x + p.offset.x;
      final y = current.y + p.offset.y;
      if (y >= 0) {
        _block(
          canvas,
          Rect.fromLTWH(x * cellW + 1, y * cellH + 1, cellW - 2, cellH - 2),
          p.kind,
        );
      }
    }
    if (over) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xaa160504),
      );
      final painter = TextPainter(
        text: const TextSpan(
          text: 'GAME OVER',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset((size.width - painter.width) / 2, size.height / 2 - 20),
      );
    }
  }

  void _block(Canvas canvas, Rect rect, BlockKind kind, {bool ghost = false}) {
    final fill = Paint()
      ..color = color(kind).withValues(alpha: ghost ? .28 : 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      fill,
    );
    if (ghost) return;
    final edge = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      edge,
    );
    if (kind == BlockKind.wood) {
      final p = Paint()
        ..color = const Color(0x663e1807)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(rect.left + 3, rect.center.dy),
        Offset(rect.right - 3, rect.center.dy - 2),
        p,
      );
    } else if (kind == BlockKind.awl) {
      // A solid, downward-pointing needle stays readable at small cell sizes.
      // The previous pale triangle looked like a missing centre on mobile.
      final p = Paint()..color = const Color(0xff742510);
      canvas.drawPath(
        Path()
          ..moveTo(rect.left + 4, rect.top + 4)
          ..lineTo(rect.right - 4, rect.top + 4)
          ..lineTo(rect.center.dx, rect.bottom - 3)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter old) => true;
}
