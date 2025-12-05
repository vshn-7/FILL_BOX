import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String playerName = 'Player';
  int coins = 100;
  int currentLevel = 0;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      playerName = prefs.getString('playerName') ?? 'Player';
      coins = prefs.getInt('coins') ?? 100;
      currentLevel = prefs.getInt('currentLevel') ?? 0;
      _nameController.text = playerName;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', _nameController.text.trim());
    setState(() {
      playerName = _nameController.text.trim();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Your Profile',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // 🌈 Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E335A), Color(0xFF1C1B33)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // ✨ Subtle overlay
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: 0.1,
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
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🧑 Profile avatar
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white.withOpacity(0.15),
                    child: const Icon(Icons.person_rounded,
                        size: 65, color: Colors.white70),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(begin: const Offset(0.8, 0.8)),

                  const SizedBox(height: 18),

                  // 🖋 Editable name
                  TextField(
                    controller: _nameController,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      hintText: 'Enter your name',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _saveData(),
                  ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.2),

                  const SizedBox(height: 25),

                  // 🌟 Info cards (coins & level)
                  _buildInfoCard(
                    icon: Icons.monetization_on_rounded,
                    title: 'Your Coins',
                    value: '$coins',
                    color: Colors.amberAccent,
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2),

                  const SizedBox(height: 16),

                  _buildInfoCard(
                    icon: Icons.flag_rounded,
                    title: 'Current Level',
                    value: 'Level ${currentLevel + 1}',
                    color: Colors.greenAccent,
                  ).animate().fadeIn(duration: 850.ms).slideY(begin: 0.3),

                  const SizedBox(height: 28),

                  // 🏆 Achievements section
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Achievements',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildAchievementTile(
                    title: 'Word Master',
                    subtitle: 'Complete 5 levels',
                    achieved: currentLevel >= 5,
                    color: Colors.lightBlueAccent,
                  ),
                  _buildAchievementTile(
                    title: 'Quick Thinker',
                    subtitle: 'Solve a puzzle under 30s',
                    achieved: false,
                    color: Colors.purpleAccent,
                  ),
                  _buildAchievementTile(
                    title: 'Treasure Collector',
                    subtitle: 'Earn 500 coins',
                    achieved: coins >= 500,
                    color: Colors.orangeAccent,
                  ),

                  const SizedBox(height: 40),

                  // 💾 Save button
                  _buildMainButton(
                    icon: Icons.save_rounded,
                    label: 'SAVE CHANGES',
                    color: Colors.blueAccent,
                    onTap: _saveData,
                  ).animate().fadeIn(duration: 1000.ms).slideY(begin: 0.4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🌈 Info Card (coins, level)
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
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 14),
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

  // 🏆 Achievement Tile
  Widget _buildAchievementTile({
    required String title,
    required String subtitle,
    required bool achieved,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: achieved ? color.withOpacity(0.6) : Colors.white10,
        ),
      ),
      child: ListTile(
        leading: Icon(
          achieved ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: achieved ? color : Colors.white54,
          size: 30,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: achieved ? color : Colors.white70,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54),
        ),
        trailing: achieved
            ? const Icon(Icons.star_rounded, color: Colors.amberAccent)
            : null,
      ),
    );
  }

  // 💾 Main Button
  Widget _buildMainButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      splashColor: color.withOpacity(0.3),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.9), color.withOpacity(0.7)],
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                letterSpacing: 1.1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
