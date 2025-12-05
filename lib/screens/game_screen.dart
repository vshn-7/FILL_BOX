import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/level.dart';
import '../utils/constants.dart';
import '../widgets/grid_painter.dart';
import 'level_complete_screen.dart';
import 'bonus_level_screen.dart';
import '../services/admob_service.dart';

class GameScreen extends StatefulWidget {
  final int currentLevel;
  const GameScreen({super.key, required this.currentLevel});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int currentLevel;
  late Level level;
  late int rows;
  late int cols;
  Set<Point<int>> used = {};
  List<List<Point<int>>> selectedPaths = [];
  List<String> selectedWords = [];
  List<List<Point<int>>> redoPaths = [];
  List<String> redoWords = [];
  List<Point<int>> currentPath = [];
  String currentWord = '';
  int coins = 100;

  // same pastel palette as the menu cards
  final List<Color> wordColors = [
    Colors.blue[100]!,
    Colors.green[100]!,
    Colors.purple[100]!,
    Colors.orange[100]!,
    Colors.pink[100]!,
    Colors.teal[100]!,
  ];

  late int adCoinReward;

  @override
  void initState() {
    super.initState();
    currentLevel = widget.currentLevel;
    adCoinReward = [50, 100, 150, 200][Random().nextInt(4)];
    loadLevel();
    loadCoins();

    // Load first ad
    AdMobService.loadRewardedAd();
  }

  Future<void> loadCoins() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      coins = prefs.getInt('coins') ?? 100;
    });
  }

  Future<void> saveLevel() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('currentLevel', currentLevel);
    await prefs.setInt('coins', coins + 10);
  }

  void loadLevel() {
    if (currentLevel >= levels.length) currentLevel = 1;
    level = levels[currentLevel];
    rows = level.grid.length;
    cols = level.grid[0].length;
    used.clear();
    selectedPaths.clear();
    selectedWords.clear();
    redoPaths.clear();
    redoWords.clear();
    currentPath.clear();
    currentWord = '';
    setState(() {});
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
    if (currentPath.length < 2) {
      clearCurrent();
      return;
    }
    if (level.validWords.contains(currentWord)) {
      selectedPaths.add(List.from(currentPath));
      selectedWords.add(currentWord);
      for (final p in currentPath) used.add(p);
      redoPaths.clear();
      redoWords.clear();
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
    if (used.length != rows * cols) return;

    coins += 10;
    final prefs = await SharedPreferences.getInstance();
    final nextLevel = currentLevel + 1;
    await prefs.setInt('coins', coins);
    await prefs.setInt('currentLevel', nextLevel);

    final isLastLevel = currentLevel >= levels.length - 1;
    final bonusIndex =
        (nextLevel / 3).floor(); // 0 for levels 1-10, 1 for 11-20
    final hasCompletedBonus =
        prefs.getBool('bonus_${bonusIndex}_completed') ?? false;

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LevelCompleteScreen(
          earnedCoins: 10,
          isBonusLevel: false, // Always false for regular levels
          onNext: () {
            Navigator.pop(context); // Remove LevelCompleteScreen
            if ((nextLevel % 3 == 0) && !hasCompletedBonus) {
              // After completing level 10 → go to bonus 0
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BonusLevelScreen(bonusLevelIndex: bonusIndex),
                ),
              );
            } else if (!isLastLevel) {
              // Normal next level
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => GameScreen(currentLevel: nextLevel),
                ),
              );
            } else {
              Navigator.pop(context); // Back to menu
            }
          },
          onHome: () {
            Navigator.of(context)
              ..pop() // LevelCompleteScreen
              ..pop(); // GameScreen → back to MainMenu
          },
        ),
      ),
    );
  }

  void undo() {
    if (selectedPaths.isEmpty) return;
    final path = selectedPaths.removeLast();
    final word = selectedWords.removeLast();
    for (final p in path) used.remove(p);
    redoPaths.add(path);
    redoWords.add(word);
    setState(() {});
  }

  void redo() {
    if (redoPaths.isEmpty) return;
    final path = redoPaths.removeLast();
    final word = redoWords.removeLast();
    for (final p in path) used.add(p);
    selectedPaths.add(path);
    selectedWords.add(word);
    checkWin();
    setState(() {});
  }

  void showHint() {
    final userSet = selectedWords.toSet();

    // 1️⃣ Find the valid path (possibleAnswers) that matches user progress most
    List<String>? bestPath;
    int bestMatchCount = 0;

    for (final path in level.possibleAnswers) {
      final matchCount = path.where(userSet.contains).length;
      if (matchCount > bestMatchCount) {
        bestMatchCount = matchCount;
        bestPath = path;
      }
    }

    String hintMessage;

    // 2️⃣ If user has not selected any correct word from any valid path
    if (bestPath == null || bestMatchCount == 0) {
      final firstValidPath = level.possibleAnswers.first;
      final firstLetter = firstValidPath.first[0].toUpperCase();

      hintMessage =
          "All words are off track.\nRemove all\n\nTry starting with another word beginning with '$firstLetter'.";

      _showSimpleDialog(
        title: 'Hint',
        content: hintMessage,
        action: 'Got it',
      );
      return;
    }

    // 3️⃣ Check if user has wrong selections in the best path
    final wrongSelections =
        userSet.where((word) => !bestPath!.contains(word)).toList();
    final remaining = bestPath.where((w) => !userSet.contains(w)).toList();

    if (wrongSelections.isNotEmpty) {
      hintMessage =
          "Some selected words don’t belong to a valid path.\nRemove: ${wrongSelections.join(', ')}";
    } else if (remaining.isNotEmpty) {
      final nextWord = remaining.first;
      hintMessage =
          "You're on the right track!\nNext word starts with '${nextWord[0].toUpperCase()}'";
    } else {
      hintMessage = "You’ve already completed one valid path! 🎉";
    }

    _showSimpleDialog(
      title: 'Hint',
      content: hintMessage,
      action: 'Got it',
    );
  }

  void watchAd() {
    AdMobService.showRewardedAd((rewardAmount) async {
      // This callback runs ONLY when user watches the ad completely
      coins += adCoinReward;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('coins', coins);

      if (!mounted) return;

      _showSimpleDialog(
        title: 'Ad Completed!',
        content: '+$adCoinReward coins added! 🎉',
        action: 'Awesome!',
        onClose: () => setState(() {}),
      );
    });
  }

  void _showSimpleDialog({
    required String title,
    required String content,
    required String action,
    VoidCallback? onClose,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: Colors.white.withOpacity(0.12),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          content,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onClose?.call();
            },
            child: Text(
              action,
              style: const TextStyle(
                color: Colors.lightBlueAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color? getCellColor(Point<int> pos) {
    for (int i = 0; i < selectedPaths.length; i++) {
      if (selectedPaths[i].contains(pos)) {
        return wordColors[i % wordColors.length];
      }
    }
    if (currentPath.contains(pos)) {
      return AppColors.accent.withOpacity(0.6);
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // final cellSize = min(
    //   (size.width * 0.9) / cols,
    //   (size.height * 0.58) / rows,
    // );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Level ${currentLevel}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on_rounded,
                    color: Colors.amberAccent, size: 28),
                const SizedBox(width: 6),
                Text(
                  '$coins',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // ────── SAME GRADIENT + PATTERN AS MAIN MENU ──────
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
                // Found Words Card - Made flexible so it doesn't push content down
                Flexible(
                  flex: 1, // Takes minimal space
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 8), // Reduced vertical padding
                    child: _buildInfoCard(
                      icon: Icons.lightbulb_rounded,
                      title: 'Found Words',
                      value: '${selectedWords.length}',
                      color: Colors.lightBlueAccent,
                      child: selectedWords.isEmpty
                          ? const Center(
                              child: Text(
                                'Swipe to discover!',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 15,
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: selectedWords
                                    .asMap()
                                    .entries
                                    .map((e) => Chip(
                                          label: Text(
                                            e.value,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          backgroundColor: wordColors[
                                              e.key % wordColors.length],
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                        ).animate().scale(
                                            curve: Curves.easeOut,
                                            duration: 300.ms))
                                    .toList(),
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 30), // Reduced spacing

                // Grid and Action Buttons Section - This stays fixed in position
                Expanded(
                  flex: 4, // Takes most of the space
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Action buttons - keep original position
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildMainButton(
                              icon: Icons.undo_rounded,
                              label: 'UNDO',
                              color: Colors.amberAccent,
                              onTap: undo,
                              enabled: selectedPaths.isNotEmpty,
                            ),
                            Row(
                              children: [
                                _buildMainButton(
                                  icon: Icons.lightbulb_outline_rounded,
                                  label: 'HINT',
                                  color: Colors.cyanAccent,
                                  onTap: showHint,
                                ),
                                const SizedBox(width: 12),
                                _buildMainButton(
                                  icon: Icons.play_circle_fill_rounded,
                                  label: 'AD',
                                  color: Colors.orangeAccent,
                                  onTap: watchAd,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                          height: 16), // Space between buttons and grid

                      // Grid - moved up
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final maxGridWidth = size.width * 0.85;
                          final maxGridHeight = size.height * 0.5;

                          final cellSize = min(
                            maxGridWidth / cols,
                            maxGridHeight / rows,
                          ).clamp(40.0, 80.0);

                          return Center(
                            child: Container(
                              width: cellSize * cols,
                              height: cellSize * rows,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: GestureDetector(
                                  onPanStart: (d) {
                                    final pos = _posFromOffset(
                                        d.localPosition, cellSize);
                                    if (pos != null) startSelection(pos);
                                  },
                                  onPanUpdate: (d) {
                                    final pos = _posFromOffset(
                                        d.localPosition, cellSize);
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
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: cols,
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
                                                  width: 0.5),
                                            ),
                                            child: Center(
                                              child: Text(
                                                level.grid[r][c],
                                                style: TextStyle(
                                                  fontSize: cellSize * 0.4,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      if (currentPath.isNotEmpty)
                                        CustomPaint(
                                          painter: LinePainter(
                                              currentPath, cellSize),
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
                    ],
                  ),
                ),

                const SizedBox(height: 8), // Bottom spacing
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────── RE-USED FROM MAIN MENU ──────
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (child != null) const SizedBox(height: 12),
          if (child != null) child,
        ],
      ),
    );
  }

  Widget _buildMainButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.9),
                color.withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Point<int>? _posFromOffset(Offset offset, double cellSize) {
    final c = (offset.dx / cellSize).floor();
    final r = (offset.dy / cellSize).floor();
    if (r >= 0 && r < rows && c >= 0 && c < cols) {
      return Point(r, c);
    }
    return null;
  }
}
