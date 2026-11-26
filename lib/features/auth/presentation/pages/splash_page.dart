import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late List<_ScatteredHeart> _hearts;

  @override
  void initState() {
    super.initState();

    // Animasi denyut halus HANYA untuk logo utama di tengah
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Generate 18 hati diam dengan posisi, ukuran, dan kemiringan acak
    final random = Random(42); // Seed tetap agar komposisinya selalu estetik
    _hearts = [];
    while (_hearts.length < 18) {
      final x = random.nextDouble() * 0.9 + 0.05; // Margin 5% dari tepi
      final y = random.nextDouble() * 0.9 + 0.05;

      // Hindari area tengah tempat logo & teks "MyJodoh" berada
      final isNearCenter = (x > 0.22 && x < 0.78) && (y > 0.40 && y < 0.60);
      if (isNearCenter) continue;

      _hearts.add(
        _ScatteredHeart(
          x: x,
          y: y,
          size: random.nextDouble() * 14 + 12, // Ukuran bervariasi 12 - 26
          angle: (random.nextDouble() - 0.5) * 1.4, // Miring acak kiri/kanan
          opacity: random.nextDouble() * 0.16 + 0.08, // Soft & tidak norak
        ),
      );
    }

    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Color(0xFFFFF0F3), // Gradasi pink lembut
            ],
          ),
        ),
        child: Stack(
          children: [
            // LAYER 1: Pattern hati diam tersebar acak (Statis)
            Positioned.fill(
              child: CustomPaint(
                painter: _StaticHeartsPainter(hearts: _hearts),
              ),
            ),

            // LAYER 2: Logo utama berdenyut + teks estetik di tengah
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 48,
                      color: Color(0xFFFF4D6D),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'MyJodoh',
                    style: GoogleFonts.pacifico(
                      fontSize: 38,
                      color: const Color(0xFFFF4D6D),
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScatteredHeart {
  final double x;
  final double y;
  final double size;
  final double angle;
  final double opacity;

  _ScatteredHeart({
    required this.x,
    required this.y,
    required this.size,
    required this.angle,
    required this.opacity,
  });
}

class _StaticHeartsPainter extends CustomPainter {
  final List<_ScatteredHeart> hearts;

  _StaticHeartsPainter({required this.hearts});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final h in hearts) {
      final dx = h.x * size.width;
      final dy = h.y * size.height;

      paint.color = const Color(0xFFFF4D6D).withValues(alpha: h.opacity);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(h.angle);

      final s = h.size;
      final path = Path()
        ..moveTo(0, s * 0.3)
        ..cubicTo(-s * 0.5, -s * 0.3, -s, s * 0.1, 0, s * 0.8)
        ..cubicTo(s, s * 0.1, s * 0.5, -s * 0.3, 0, s * 0.3);

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _StaticHeartsPainter oldDelegate) => false;
}
