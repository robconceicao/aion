import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';

class CinematicBackground extends StatelessWidget {
  final Widget child;
  const CinematicBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: AionTheme.darkVoid),
        const Positioned.fill(child: _FilmGrain()),
        child,
      ],
    );
  }
}

class _FilmGrain extends StatelessWidget {
  const _FilmGrain();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.035,
        child: CustomPaint(painter: _GrainPainter()),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random();
    final paint = Paint()..color = Colors.white;
    for (var i = 0; i < 1200; i++) {
      canvas.drawRect(Rect.fromLTWH(random.nextDouble() * size.width, random.nextDouble() * size.height, 1, 1), paint);
    }
  }
  @override
  bool shouldRepaint(CustomPainter old) => false;
}
