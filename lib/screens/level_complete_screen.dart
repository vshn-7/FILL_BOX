import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelCompleteScreen extends StatefulWidget {
  final int earnedCoins;
  final bool isBonusLevel;
  final VoidCallback onNext;
  final VoidCallback onHome;

  const LevelCompleteScreen({
    super.key,
    required this.earnedCoins,
    required this.isBonusLevel,
    required this.onNext,
    required this.onHome,
  });

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen> {
  late Future<int> _totalCoinsFuture;
  int _currentLevel = 0;

  @override
  void initState() {
    super.initState();
    _totalCoinsFuture = _loadTotalCoins();
    _loadCurrentLevel();
  }

  Future<int> _loadTotalCoins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('coins') ?? 0;
  }

  Future<void> _loadCurrentLevel() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLevel = prefs.getInt('currentLevel') ?? 1;
    });
  }

  Future<bool> _isBonusNext() async {
    final prefs = await SharedPreferences.getInstance();
    final currentLevel = prefs.getInt('currentLevel') ?? 1;
    final bonusIndex = (currentLevel / 3).floor();
    final remainder = currentLevel % 3;
    return (bonusIndex != 0 && currentLevel != 0 && remainder == 0) &&
        !(prefs.getBool('bonus_${bonusIndex}_completed') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.home_rounded, color: Colors.white, size: 28),
          onPressed: widget.onHome,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FutureBuilder<int>(
              future: _totalCoinsFuture,
              builder: (context, snapshot) {
                final total = snapshot.data ?? 0;
                return Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: Colors.amberAccent, size: 28),
                    const SizedBox(width: 6),
                    Text(
                      total.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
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
            child: AnimatedOpacity(
              opacity: 0.15,
              duration: const Duration(seconds: 2),
              child: Image.asset(
                'assets/backgrounds/menu_pattern.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // ────── MAIN CONTENT ──────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isBonusLevel)
                  const Icon(Icons.emoji_events_rounded,
                          color: Colors.amberAccent, size: 100)
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.easeOutBack)
                      .fadeIn()
                else
                  const Icon(Icons.check_circle_rounded,
                          color: Colors.lightGreenAccent, size: 100)
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.easeOutBack)
                      .fadeIn(),

                const SizedBox(height: 24),

                Text(
                  widget.isBonusLevel ? 'Bonus Level' : 'Level Completed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

                const SizedBox(height: 12),

                if (widget.isBonusLevel)
                  const Text(
                    "You’ve reached a milestone level!",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3),

                const SizedBox(height: 36),

                // ────── COINS EARNED ──────
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFFD700),
                        Color(0xFFFFC107),
                        Color(0xFFFFA000)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          color: Colors.white, size: 36),
                      const SizedBox(width: 12),
                      Text(
                        '+${widget.earnedCoins}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              blurRadius: 6,
                              color: Colors.black26,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scale(curve: Curves.easeOutBack),

                const SizedBox(height: 48),

// ────── NEXT / BONUS BUTTON ──────
                FutureBuilder<bool>(
                  future: _isBonusNext(),
                  builder: (context, snapshot) {
                    final bool showBonus = snapshot.data ?? false;

                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: showBonus
                              ? [
                                  const Color(0xFF9C27B0),
                                  const Color(0xFF6A1B9A)
                                ] // Purple
                              : [
                                  Colors.blueAccent,
                                  Colors.lightBlueAccent
                                ], // Blue
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: (showBonus
                                    ? Colors.purpleAccent
                                    : Colors.blueAccent)
                                .withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: widget.onNext,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 44, vertical: 18),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  showBonus
                                      ? Icons.star_rounded
                                      : Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  showBonus ? "Play Bonus Level" : "Next Level",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 500.ms)
                        .scale(curve: Curves.easeOutBack);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
