// lib/screens/daily_reward_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class DailyRewardScreen extends StatefulWidget {
  const DailyRewardScreen({super.key});

  @override
  State<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends State<DailyRewardScreen>
    with TickerProviderStateMixin {
  final List<int> baseRewards = [10, 15, 20, 25, 30, 35, 40, 45, 50];
  late List<int> rewards;

  late List<bool> isOpen;
  late List<AnimationController> flipControllers;
  late List<Animation<double>> flipAnimations;

  int coins = 0;
  bool watchAdEnabled = false;

  late AnimationController bigCoinController;
  late Animation<double> bigCoinTranslate;
  late Animation<double> bigCoinRotation;
  late Animation<double> bigCoinOpacity;

  late AnimationController coinRevealFlipController;
  late Animation<double> coinRevealRotation;

  bool overlayShowing = false;
  int overlayTotalReward = 0;

  final Random _rnd = Random();
  bool isAnimating = false;

  @override
  void initState() {
    super.initState();
    rewards = List.from(baseRewards);
    rewards.shuffle(_rnd);

    isOpen = List.generate(rewards.length, (_) => false);

    flipControllers = List.generate(
      rewards.length,
      (_) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 420)),
    );
    flipAnimations = flipControllers
        .map((c) => Tween<double>(begin: 0.0, end: pi).animate(
              CurvedAnimation(parent: c, curve: Curves.easeInOutBack),
            ))
        .toList();

    bigCoinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    bigCoinTranslate = Tween<double>(begin: 40, end: -140).animate(
      CurvedAnimation(parent: bigCoinController, curve: Curves.easeOutCubic),
    );
    bigCoinRotation = Tween<double>(begin: 0, end: pi * 2.25).animate(
      CurvedAnimation(parent: bigCoinController, curve: Curves.easeOut),
    );
    bigCoinOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
          parent: bigCoinController,
          curve: Interval(0.4, 1.0, curve: Curves.easeIn)),
    );

    coinRevealFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    coinRevealRotation = Tween<double>(begin: 0.0, end: pi).animate(
      CurvedAnimation(
          parent: coinRevealFlipController, curve: Curves.easeInOut),
    );

    _loadCoins();
  }

  @override
  void dispose() {
    for (final c in flipControllers) {
      c.dispose();
    }
    bigCoinController.dispose();
    coinRevealFlipController.dispose();
    super.dispose();
  }

  Future<void> _loadCoins() async {
    final prefs = await SharedPreferences.getInstance();
    coins = prefs.getInt('coins') ?? 0;
    setState(() {});
  }

  Future<void> _saveCoins() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coins', coins);
  }

  Future<void> _onCardTap(int idx) async {
    if (isAnimating || isOpen[idx]) return;

    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No internet!'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    isAnimating = true;
    await flipControllers[idx].forward();
    isOpen[idx] = true;
    watchAdEnabled = isOpen.contains(true);
    setState(() {});
    isAnimating = false;
  }

  Future<void> _onWatchAdPressed() async {
    if (!watchAdEnabled || overlayShowing) return;

    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No internet!'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final int totalReward =
        List.generate(rewards.length, (i) => isOpen[i] ? rewards[i] : 0)
            .fold(0, (a, b) => a + b);
    if (totalReward == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Open a card first to enable reward'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Watching ad...'),
          duration: Duration(milliseconds: 900)),
    );
    await Future.delayed(const Duration(milliseconds: 900));

    overlayShowing = true;
    overlayTotalReward = totalReward;
    setState(() {});

    bigCoinController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    await coinRevealFlipController.forward();

    coins += totalReward;
    await _saveCoins();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Awarded +$totalReward coins! Total: $coins'),
        backgroundColor: Colors.green.shade700,
        duration: const Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 600));
    coinRevealFlipController.reset();
    bigCoinController.reset();

    // Only reset overlay, cards remain open
    overlayShowing = false;
    setState(() {});
  }

  Future<bool> _onWillPop() async {
    return true;
  }

  Widget _cardFront() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFFFD385)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 6,
              offset: const Offset(0, 4)),
          BoxShadow(
              color: Colors.white.withOpacity(0.06),
              blurRadius: 1,
              offset: const Offset(-2, -2)),
        ],
        border: Border.all(color: Colors.orange.shade800.withOpacity(0.18)),
      ),
      child: const Center(
        child: Text(
          'Pick Me',
          style: TextStyle(
              color: Colors.brown, fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
    );
  }

  Widget _cardBack(int idx) {
    final int val = rewards[idx];
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFFFE0A4), Color(0xFFFFC36B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 6,
              offset: const Offset(0, 4))
        ],
        border: Border.all(color: Colors.orange.shade900.withOpacity(0.22)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('+${val}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Coins',
                style: TextStyle(fontSize: 12, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildFlippingCard(int idx, double size) {
    final anim = flipAnimations[idx];
    return GestureDetector(
      onTap: () => _onCardTap(idx),
      child: AnimatedBuilder(
        animation: anim,
        builder: (context, child) {
          final double value = anim.value;
          final bool showFront = value <= pi / 2;
          final Matrix4 transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(value);
          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: SizedBox(
              width: size,
              height: size * 1.05,
              child: showFront
                  ? _cardFront()
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(pi),
                      child: _cardBack(idx)),
            ),
          );
        },
      ),
    );
  }

  Widget _bigCoinOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: true,
        child: AnimatedBuilder(
          animation:
              Listenable.merge([bigCoinController, coinRevealFlipController]),
          builder: (context, child) {
            final double translateY = bigCoinTranslate.value;
            final double spin = bigCoinRotation.value;
            final double opacity = bigCoinOpacity.value;
            final bool showCoinFace = coinRevealRotation.value < pi / 2;

            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, translateY),
                child: Center(
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(coinRevealRotation.value),
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFFD54A), Color(0xFFFFA726)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ],
                        border: Border.all(
                            color: Colors.orange.shade900.withOpacity(0.2),
                            width: 1.2),
                      ),
                      child: Center(
                        child: showCoinFace
                            ? Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.rotationY(spin),
                                child: const Text('₹',
                                    style: TextStyle(
                                        fontSize: 64,
                                        fontWeight: FontWeight.w900)))
                            : Text('+${overlayTotalReward}',
                                style: const TextStyle(
                                    fontSize: 34, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double cardSize = (screenW - 72) / 3;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D10),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  const Expanded(
                      child: Text('Daily Reward',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold))),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      const Icon(Icons.monetization_on,
                          color: Colors.amberAccent, size: 18),
                      const SizedBox(width: 8),
                      Text('$coins',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold))
                    ]),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.close, color: Colors.white)),
                  ),
                ],
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 56),
                  const Text(
                      'Tap any card to open. Open many. Press WATCH AD to claim opened rewards.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: cardSize * 3 + 24,
                    height: cardSize * 3 + 24,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: cardSize / (cardSize * 1.05),
                      ),
                      itemCount: rewards.length,
                      itemBuilder: (context, i) =>
                          _buildFlippingCard(i, cardSize),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: watchAdEnabled ? _onWatchAdPressed : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: watchAdEnabled
                          ? Colors.cyanAccent.shade200
                          : Colors.grey.shade700,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('WATCH AD',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: watchAdEnabled
                                ? Colors.black87
                                : Colors.white54)),
                  ),
                ],
              ),
            ),
            if (overlayShowing) _bigCoinOverlay(),
          ],
        ),
      ),
    );
  }
}
