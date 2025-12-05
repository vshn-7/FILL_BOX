import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // 0 = bg image, 1 = lottie splash, 2 = main menu
  int _phase = 1;

  @override
  void initState() {
    super.initState();

    // 1. Show background image for 1.5 s
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _phase = 1);

      // 2. After another 2 s → go to main menu
      Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainMenuScreen(),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, a, __, c) =>
                FadeTransition(opacity: a, child: c),
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ──────────────────────
          // 2. LOTTIE SPLASH
          // ──────────────────────
          if (_phase == 1)
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 31, 75, 156),
                    Color.fromARGB(255, 66, 104, 161)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Fill Box',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Lottie.asset(
                      'assets/animations/splash_animation.json',
                      width: 220,
                      height: 220,
                      fit: BoxFit.contain,
                      // Auto-stop after 2 s (Lottie duration = 120 frames @ 60fps)
                      frameRate: FrameRate.max,
                    ),
                  ],
                ),
              ),
            ),

          // ──────────────────────
          // OPTIONAL: Fade overlay for smooth feel
          // ──────────────────────
          if (_phase < 2)
            AnimatedOpacity(
              opacity: _phase == 0 ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 600),
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
        ],
      ),
    );
  }
}
