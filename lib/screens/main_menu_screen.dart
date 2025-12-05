import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';
import 'daily_reward_screen.dart';
import 'bonus_level_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int currentLevel = 0;
  String playerName = 'Player';
  int coins = 100;
  bool hasUnclaimedReward = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
    _checkDailyReward();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentLevel = prefs.getInt('currentLevel') ?? 1;
      playerName = prefs.getString('playerName') ?? 'Player';
      coins = prefs.getInt('coins') ?? 100;
    });
  }

  Future<void> _checkDailyReward() async {
    final prefs = await SharedPreferences.getInstance();
    final lastClaimTime = prefs.getInt('last_claim_time') ?? 0;
    //final claimed = prefs.getBool('claimed_reward') ?? false;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Reset every 24 hours
    if (now - lastClaimTime >= 24 * 60 * 60 * 1000) {
      await prefs.setBool('claimed_reward', false);
    }

    final updatedClaimed = prefs.getBool('claimed_reward') ?? false;
    setState(() {
      hasUnclaimedReward = !updatedClaimed;
    });
  }

  Future<bool> _isBonusAvailable() async {
    final bonusIndex = (currentLevel / 3).floor();
    final prefs = await SharedPreferences.getInstance();
    return (bonusIndex != 0 && currentLevel != 0) &&
        !(prefs.getBool('bonus_${bonusIndex}_completed') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Fill Box',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.card_giftcard_rounded,
                    color: Colors.white, size: 28),
                tooltip: 'Daily Reward',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DailyRewardScreen()),
                  );
                  _checkDailyReward(); // Refresh after returning
                },
              ),
              if (hasUnclaimedReward)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            tooltip: 'Profile',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Stack(
        children: [
          // 🖼 Gradient background with subtle animated overlay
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

          // 🌟 Foreground content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 👋 Greeting
                    Text(
                      'Welcome, $playerName!',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2),

                    const SizedBox(height: 30),

                    // 🏅 Level Card
                    _buildInfoCard(
                      icon: Icons.flag_rounded,
                      title: 'Current Level',
                      value: 'Level ${currentLevel}',
                      color: Colors.greenAccent,
                    ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.2),

                    const SizedBox(height: 16),

                    // 💰 Coins Card
                    _buildInfoCard(
                      icon: Icons.monetization_on_rounded,
                      title: 'Your Coins',
                      value: '$coins',
                      color: Colors.amberAccent,
                    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3),

                    const SizedBox(height: 40),

                    _buildMainButton(
                      icon: Icons.play_arrow_rounded,
                      label: 'PLAY',
                      color: Colors.cyanAccent,
                      isPlay: true, // This makes it floating 3D text
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                GameScreen(currentLevel: currentLevel)),
                      ),
                    ),

                    const SizedBox(height: 20),

                    FutureBuilder<bool>(
                      future: _isBonusAvailable(),
                      builder: (context, snapshot) {
                        final bool available = snapshot.data ?? false;
                        return _buildMainButton(
                          icon: Icons.bolt_rounded,
                          label: 'BONUS LEVEL',
                          color: available
                              ? Colors.purpleAccent
                              : const Color.fromARGB(255, 223, 141, 248),
                          isActive: available,
                          onTap: available
                              ? () {
                                  final bonusIndex = (currentLevel / 3).floor();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BonusLevelScreen(
                                          bonusLevelIndex: bonusIndex),
                                    ),
                                  );
                                }
                              : () =>
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Unlocks at 100%'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  ),
                        );
                      },
                    ),

                    const SizedBox(height: 40),

                    // 📈 Progress Bar
                    Column(
                      children: [
                        LinearProgressIndicator(
                          value: (currentLevel % 10) / 10,
                          backgroundColor: Colors.white24,
                          valueColor: AlwaysStoppedAnimation(
                            Colors.lightBlueAccent,
                          ),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Progress ${(currentLevel % 10) * 10}%',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 1100.ms),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🌈 Info Card
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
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
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 16),
          Column(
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
        ],
      ),
    );
  }

  // CLEAN: Floating "PLAY" + Simple Bonus Level
  Widget _buildMainButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isPlay = false,
    bool isActive = true,
  }) {
    if (isPlay) {
      // SIMPLE FLOATING "PLAY" – NO OUTER GLOW
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF00D4FF), // Bright cyan
                Color(0xFF0099CC), // Deep blue
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              // Only inner shadow + small lift
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack);
    } else {
      // BONUS LEVEL: Grey → Purple only when unlocked
      final bool isUnlocked = isActive;
      final gradientColors = isUnlocked
          ? [
              const Color(0xFF9C27B0), // Purple
              const Color(0xFF6A1B9A), // Deep Purple
            ]
          : [
              Colors.grey[700]!,
              Colors.grey[800]!,
            ];

      return Opacity(
        opacity: isActive ? 1.0 : 0.5,
        child: InkWell(
          onTap: isActive ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 26),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(duration: 300.ms);
    }
  }
}
