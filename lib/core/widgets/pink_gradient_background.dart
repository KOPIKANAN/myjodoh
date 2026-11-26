import 'package:flutter/material.dart';

class PinkGradientBackground extends StatelessWidget {
  final Widget child;

  const PinkGradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.55, 1.0],
          colors: [Colors.white, Color(0xFFFFE5EC), Color(0xFFFFCCD5)],
        ),
      ),
      child: child,
    );
  }
}
