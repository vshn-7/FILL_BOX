import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundOn = true;
  bool notificationsOn = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      soundOn = prefs.getBool('soundOn') ?? true;
      notificationsOn = prefs.getBool('notificationsOn') ?? true;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundOn', soundOn);
    await prefs.setBool('notificationsOn', notificationsOn);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 🌈 Gradient background (same as MainMenu)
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

          // ⚙️ Foreground Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ListView(
                children: [
                  const SizedBox(height: 20),

                  // 🎚 Sound Toggle
                  _buildToggleCard(
                    icon: Icons.volume_up_rounded,
                    title: 'Sound',
                    value: soundOn,
                    onChanged: (val) {
                      setState(() => soundOn = val);
                      saveData();
                    },
                    color: Colors.blueAccent,
                  ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),

                  const SizedBox(height: 16),

                  // 🔔 Notifications Toggle
                  _buildToggleCard(
                    icon: Icons.notifications_active_rounded,
                    title: 'Notifications',
                    value: notificationsOn,
                    onChanged: (val) {
                      setState(() => notificationsOn = val);
                      saveData();
                    },
                    color: Colors.orangeAccent,
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.25),

                  const SizedBox(height: 16),

                  // ❓ FAQ
                  _buildInfoCard(
                    icon: Icons.help_outline_rounded,
                    title: 'FAQ',
                    subtitle: 'Learn how to play and progress faster',
                    color: Colors.purpleAccent,
                    onTap: () => _showDialog(
                      context,
                      'FAQ',
                      'HOW TO PLAY \n\n- Swipe letters to form words and fill the box.\n\n- Earn coins and unlock new levels as you progress!',
                    ),
                  ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.3),

                  const SizedBox(height: 16),

                  // 🧑‍💻 Support
                  _buildInfoCard(
                    icon: Icons.support_agent_rounded,
                    title: 'Support',
                    subtitle: 'Need help? We’re just an email away.',
                    color: Colors.greenAccent,
                    onTap: () => _showDialog(
                      context,
                      'Support',
                      'Contact us at\n\nsupport@fillbox.com',
                    ),
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.35),

                  const SizedBox(height: 40),

                  // 🏁 Version Info
                  Center(
                    child: Text(
                      'Fill Box v1.0.0',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white54,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🎚 Toggle Setting Card
  Widget _buildToggleCard({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
    required Color color,
  }) {
    return Container(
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
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }

  // 📋 Info / Navigation Card
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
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
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }

  // 🪄 Show Dialog
  void _showDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2E335A),
        title: Text(title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(message,
            style: const TextStyle(color: Colors.white70, height: 1.4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
          ),
        ],
      ),
    );
  }
}
