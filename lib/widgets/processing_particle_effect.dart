import 'dart:math';
import 'package:flutter/material.dart';

class ProcessingParticleEffect extends StatefulWidget {
  const ProcessingParticleEffect({super.key});

  @override
  State<ProcessingParticleEffect> createState() =>
      _ProcessingParticleEffectState();
}

class _ProcessingParticleEffectState extends State<ProcessingParticleEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(50, (_) => _generateParticle());
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  _Particle _generateParticle() {
    return _Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: _random.nextDouble() * 3 + 1,
      speed: _random.nextDouble() * 0.3 + 0.1,
      opacity: _random.nextDouble() * 0.5 + 0.1,
      angle: _random.nextDouble() * pi * 2,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            progress: _controller.value,
            color: Theme.of(context).primaryColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x, y, size, speed, opacity, angle;
  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.angle,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Color color;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final dx = size.width *
          ((particle.x + cos(particle.angle) * progress * particle.speed) % 1.0);
      final dy = size.height *
          ((particle.y + sin(particle.angle) * progress * particle.speed) % 1.0);

      final paint = Paint()
        ..color = color.withValues(alpha: particle.opacity * (0.5 + 0.5 * sin(progress * pi * 2 + particle.angle)))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, particle.size * 2);

      canvas.drawCircle(Offset(dx, dy), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}