import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:my_fish/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final List<String> _farmerImages = const [
    'assets/images/Farm3.jpg',
    'assets/images/Farm4.jpg',
    'assets/images/Farm5.jpg',
  ];

  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  // Animations
  late final AnimationController _introController;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;

  late final AnimationController _bgMotionController; // for moving gradient + slight zoom
  late final Animation<double> _bgMotion;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();

    _pageController = PageController();

    // Intro animation
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic),
    );

    // Background motion (gradient movement + subtle zoom)
    _bgMotionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);

    _bgMotion = CurvedAnimation(parent: _bgMotionController, curve: Curves.easeInOut);

    // Start intro
    _introController.forward();

    // Slideshow timer
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (!mounted) return;
      _currentPage = (_currentPage + 1) % _farmerImages.length;

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _introController.dispose();
    _bgMotionController.dispose();
    super.dispose();
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background slideshow (with slight zoom to feel alive)
          PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _farmerImages.length,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _bgMotion,
                builder: (context, child) {
                  // Ken Burns-ish: subtle zoom in/out
                  final scale = 1.05 + (_bgMotion.value * 0.05);
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Image.asset(
                  _farmerImages[index],
                  fit: BoxFit.cover,
                ),
              );
            },
          ),

          // Animated gradient overlay (moves slightly)
          AnimatedBuilder(
            animation: _bgMotion,
            builder: (context, _) {
              final t = _bgMotion.value;
              // Move gradient endpoints to create dynamic feel
              final begin = Alignment(-1.0 + (t * 0.6), -1.0);
              final end = Alignment(1.0, 1.0 - (t * 0.6));

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.withOpacity(0.62),
                      Colors.red.withOpacity(0.58),
                    ],
                    begin: begin,
                    end: end,
                  ),
                ),
              );
            },
          ),

          // Subtle dark vignette for readability
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                colors: [Colors.transparent, Colors.black54],
                radius: 1.2,
                center: Alignment(0, -0.2),
              ),
            ),
          ),

          // UI
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 14),

                  // Top small brand line
                  Row(
                    children: [
                      _miniPill("বাংলা", icon: Icons.translate),
                      const SizedBox(width: 10),
                      _miniPill("কৃষক সহায়তা", icon: Icons.eco_outlined),
                    ],
                  ),

                  const Spacer(),

                  // Center content with intro animation
                  SlideTransition(
                    position: _titleSlide,
                    child: FadeTransition(
                      opacity: _titleFade,
                      child: Column(
                        children: [
                          // App title
                          Text(
                            'মাছ সনাক্তকরণ',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                              shadows: const [
                                Shadow(
                                  blurRadius: 16,
                                  color: Colors.black54,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Subtitle glass-ish card
                          _glassCard(
                            child: Text(
                              'ছবি তুলে বা গ্যালারি থেকে আপলোড করে\nমাছের ধরন শনাক্ত করুন',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white.withOpacity(0.95),
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Button
                          _buildStylishButton(context),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Bottom helper text
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Text(
                      'শুরু করতে “অতিথি হিসেবে প্রবেশ করুন” চাপুন',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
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

  Widget _miniPill(String text, {required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white.withOpacity(0.95)),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.95),
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildStylishButton(BuildContext context) {
    // Animated press effect
    final scale = _pressed ? 0.98 : 1.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: _goNext,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.98),
                Colors.grey.shade200.withOpacity(0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.login_rounded, color: Colors.green.shade800, size: 22),
              const SizedBox(width: 10),
              Text(
                'অতিথি হিসেবে প্রবেশ করুন',
                style: TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.green.shade800,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
