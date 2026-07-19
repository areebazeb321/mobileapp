import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _progressController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _progressAnimation;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // Scale animation controller
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60),
    );

    // Progress bar animation controller (10-second duration)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_progressController);

    // Start animations
    _scaleController.forward();
    _progressController.forward().then((_) {
      _navigateToLogin();
    });
  }

  Timer(
  const Duration(seconds: 2),
  () {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  },
);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFFAF4EB);
    const Color rustOrange = Color(0xFFD65A31);
    const Color darkPlum = Color(0xFF6B2A5B);
    const Color deepTeal = Color(0xFF006666);
    const Color textColor = Color(0xFF141311);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: GestureDetector(
        onTap: _navigateToLogin, // Tapping anywhere skips the screen
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Stack(
            children: [
              // Center Illustration and App Branding
              Center(
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Main Logo Container Stack
                      SizedBox(
                        width: 200,
                        height: 180,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // 1. Main Orange Rounded Card
                            Align(
                              alignment: Alignment.center,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: rustOrange,
                                  borderRadius: BorderRadius.circular(36),
                                  boxShadow: [
                                    BoxShadow(
                                      color: rustOrange.withOpacity(0.25),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.search_rounded,
                                  size: 55,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            // 2. Small Purple Book Icon
                            Positioned(
                              right: 15,
                              bottom: 50,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: darkPlum,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: backgroundColor,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            // 3. "CAMPUS" Badge
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 18,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: backgroundColor,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    "CAMPUS",
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      // "Findora" Title
                      const Text(
                        "Findora",
                        style: TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 5),

                      // "LOST & FOUND" Subtitle Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: deepTeal,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.backpack_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "LOST & FOUND",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2,
                              color: Color(0xFF7A756C),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: rustOrange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.headphones_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 35),

                      // Animated progress bar
                      AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 180,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 180 * _progressAnimation.value,
                              height: 5,
                              decoration: BoxDecoration(
                                color: rustOrange,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Skip Info Text
                      Text(
                        "TAP ANYWHERE TO SKIP",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Colors.black.withOpacity(0.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Absolute Footer Text
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Text(
                  "REUNITE WITH YOUR STUFF",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                    color: Colors.black.withOpacity(0.3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
