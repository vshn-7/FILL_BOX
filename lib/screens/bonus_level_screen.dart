// lib/screens/bonus_level_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bonus_level.dart';
import '../widgets/grid_painter.dart';
import 'level_complete_screen.dart';
import 'game_screen.dart';

class BonusLevelScreen extends StatefulWidget {
  final int bonusLevelIndex;
  const BonusLevelScreen({super.key, required this.bonusLevelIndex});
  @override
  State<BonusLevelScreen> createState() => _BonusLevelScreenState();
}

class _BonusLevelScreenState extends State<BonusLevelScreen> {
  late BonusLevel level;
  late int rows = 4;
  late int cols = 4;
  Set<Point<int>> used = {};
  List<List<Point<int>>> selectedPaths = [];
  List<String> selectedWords = [];
  List<Point<int>> currentPath = [];
  String currentWord = '';
  // BONUS: Clean, simple colors
  final List<Color> wordColors = [
    const Color.fromARGB(255, 164, 243, 111), // Gold 1
    Colors.amber[200]!, // Gold 2
    const Color.fromARGB(255, 225, 151, 240), // Orange 1
    const Color.fromARGB(255, 120, 231, 198), // Orange 2
  ];
  String? hintWord;

  @override
  void initState() {
    super.initState();
    level = bonusLevels[widget.bonusLevelIndex];
  }

  bool isAdjacent(Point<int> a, Point<int> b) =>
      (a.x - b.x).abs() + (a.y - b.y).abs() == 1;
  void startSelection(Point<int> pos) {
    if (used.contains(pos) || currentPath.isNotEmpty) return;
    currentPath = [pos];
    currentWord = level.grid[pos.x][pos.y];
    setState(() {});
  }

  void updateSelection(Point<int> pos) {
    if (currentPath.isEmpty) return;
    int idx = currentPath.indexOf(pos);
    if (idx != -1) {
      currentPath = currentPath.sublist(0, idx + 1);
      currentWord = currentPath.map((p) => level.grid[p.x][p.y]).join();
      setState(() {});
      return;
    }
    final last = currentPath.last;
    if (isAdjacent(last, pos) &&
        !used.contains(pos) &&
        !currentPath.contains(pos)) {
      currentPath.add(pos);
      currentWord += level.grid[pos.x][pos.y];
      setState(() {});
    }
  }

  void endSelection() {
    if (currentWord.length < 2) {
      clearCurrent();
      return;
    }
    if (level.targetWords.contains(currentWord)) {
      selectedPaths.add(List.from(currentPath));
      selectedWords.add(currentWord);
      for (final p in currentPath) used.add(p);
      checkWin();
    }
    clearCurrent();
  }

  void clearCurrent() {
    currentPath.clear();
    currentWord = '';
    setState(() {});
  }

  void checkWin() async {
    if (selectedWords.length != level.targetWords.length) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bonus_${widget.bonusLevelIndex}_completed', true);
    final newCoins = (prefs.getInt('coins') ?? 0) + 100;
    await prefs.setInt('coins', newCoins);
    int currentLevel = prefs.getInt('currentLevel') ?? 1;
    int nextLevel = currentLevel;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (newContext) => LevelCompleteScreen(
          earnedCoins: 100,
          isBonusLevel: true,
          // 🟣 Use the newContext from the LevelCompleteScreen builder!
          onNext: () {
            Navigator.pushReplacement(
              newContext,
              MaterialPageRoute(
                builder: (_) => GameScreen(currentLevel: nextLevel),
              ),
            );
          },
          onHome: () {
            Navigator.popUntil(newContext, (route) => route.isFirst);
          },
        ),
      ),
    );
  }

  void showHint() {
    // Find the first unselected word
    final remainingWords =
        level.targetWords.where((w) => !selectedWords.contains(w)).toList();

    if (remainingWords.isEmpty) return;

    // Pick the first unselected word and reveal its first 2 letters
    final word = remainingWords.first;
    setState(() {
      hintWord = 'Hint: $word';
    });
  }

  Color? getCellColor(Point<int> pos) {
    for (int i = 0; i < selectedPaths.length; i++) {
      if (selectedPaths[i].contains(pos)) {
        return wordColors[i % wordColors.length];
      }
    }
    if (currentPath.contains(pos)) {
      return Colors.amberAccent.withOpacity(0.6); // Gold highlight
    }
    return Colors.white;
  }

  Point<int>? _posFromOffset(Offset offset, double cellSize) {
    final c = (offset.dx / cellSize).floor();
    final r = (offset.dy / cellSize).floor();
    if (r >= 0 && r < rows && c >= 0 && c < cols) {
      return Point(r, c);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '⭐ BONUS LEVEL ${widget.bonusLevelIndex}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.amberAccent,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ),
      body: Stack(
        children: [
          // SAME GRADIENT AS GAME SCREEN + GOLD ACCENT
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E335A), Color(0xFF1C1B33)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: 0.15,
                duration: const Duration(seconds: 3),
                child: Image.asset(
                  'assets/backgrounds/menu_pattern.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // ─── TOP 2 WORDS ───
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 8),
                  child: _buildWordRow([0, 1]),
                ),
                const SizedBox(height: 12),
                // ─── BOTTOM 2 WORDS ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: _buildWordRow([2, 3]),
                ),
                const SizedBox(height: 24),
                // ─── GRID (BIG & CENTERED) ───
                if (hintWord != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      hintWord!,
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ElevatedButton(
                  onPressed: showHint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amberAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                  ),
                  child: const Text('Hint'),
                ),
                const SizedBox(height: 10),

                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxGridWidth = size.width * 0.9;
                      final maxGridHeight = size.height * 0.5;
                      final cellSize = min(
                        maxGridWidth / cols,
                        maxGridHeight / rows,
                      ).clamp(60.0, 95.0);
                      return Center(
                        child: Container(
                          width: cellSize * cols,
                          height: cellSize * rows,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 12),
                              ),
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: GestureDetector(
                              onPanStart: (d) {
                                final pos =
                                    _posFromOffset(d.localPosition, cellSize);
                                if (pos != null) startSelection(pos);
                              },
                              onPanUpdate: (d) {
                                final pos =
                                    _posFromOffset(d.localPosition, cellSize);
                                if (pos != null) updateSelection(pos);
                              },
                              onPanEnd: (_) => endSelection(),
                              child: Stack(
                                children: [
                                  GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      childAspectRatio: 1,
                                    ),
                                    itemCount: rows * cols,
                                    itemBuilder: (ctx, idx) {
                                      final r = idx ~/ cols;
                                      final c = idx % cols;
                                      final pos = Point(r, c);
                                      return AnimatedContainer(
                                        duration: 200.ms,
                                        decoration: BoxDecoration(
                                          color: getCellColor(pos),
                                          border: Border.all(
                                              color: Colors.grey[300]!,
                                              width: 1),
                                        ),
                                        child: Center(
                                          child: Text(
                                            level.grid[r][c],
                                            style: TextStyle(
                                              fontSize: cellSize * 0.42,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  if (currentPath.isNotEmpty)
                                    CustomPaint(
                                      painter:
                                          LinePainter(currentPath, cellSize),
                                      size: Size(
                                          cellSize * cols, cellSize * rows),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordRow(List<int> wordIndices) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: wordIndices.map((index) {
        final word = level.targetWords[index];
        final found = selectedWords.contains(word);
        final displayText =
            found ? word : '${word[0]}${' _' * (word.length - 1)}';
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: found
                    ? [wordColors[index % wordColors.length], Colors.white]
                    : [
                        Colors.white.withOpacity(0.12),
                        Colors.white.withOpacity(0.05)
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                displayText,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: found ? FontWeight.bold : FontWeight.w600,
                  color: found ? Colors.black87 : Colors.white70,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ).animate().scale(duration: 300.ms);
      }).toList(),
    );
  }
}
