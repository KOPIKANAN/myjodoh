import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late AnimationController _rainController;
  late List<_HeartParticle> _particles;

  @override
  void initState() {
    super.initState();

    // 1. Animasi denyut halus untuk logo utama
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 2. Animasi latar belakang ringan (12 partikel saja)
    final random = Random();
    _particles = List.generate(12, (_) {
      return _HeartParticle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 10 + 12,
        speed: random.nextDouble() * 0.5 + 0.5,
        opacity: random.nextDouble() * 0.25 + 0.1,
      );
    });

    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // LAYER 1: CustomPainter (Sangat ringan karena menggambar langsung ke GPU)
          Positioned.fill(
            child: CustomPaint(
              painter: _HeartRainPainter(
                particles: _particles,
                animation: _rainController,
              ),
            ),
          ),

          // LAYER 2: Logo & Nama Aplikasi (Diisolasi dengan RepaintBoundary)
          Center(
            child: RepaintBoundary(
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
          ),
        ],
      ),
    );
  }
}

class _HeartParticle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;

  _HeartParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class _HeartRainPainter extends CustomPainter {
  final List<_HeartParticle> particles;
  final Animation<double> animation;

  _HeartRainPainter({required this.particles, required this.animation})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final progress = (p.y + animation.value * p.speed) % 1.0;
      final dx =
          p.x * size.width + sin(progress * 2 * pi) * 15; // Goyang lembut
      final dy = progress * (size.height + 40) - 20;

      paint.color = const Color(0xFFFF4D6D).withValues(alpha: p.opacity);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(sin(progress * 2 * pi) * 0.4); // Miring kanan-kiri halus

      // Gambar bentuk hati menggunakan Path kanvas (jauh lebih ringan dari Widget Icon)
      final s = p.size;
      final path = Path()
        ..moveTo(0, s * 0.3)
        ..cubicTo(-s * 0.5, -s * 0.3, -s, s * 0.1, 0, s * 0.8)
        ..cubicTo(s, s * 0.1, s * 0.5, -s * 0.3, 0, s * 0.3);

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _HeartRainPainter oldDelegate) => false;
}
