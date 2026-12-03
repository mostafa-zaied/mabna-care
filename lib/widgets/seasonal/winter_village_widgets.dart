import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Lightweight, non-blocking snowfall overlay with soft flakes and crystalline
/// snowflakes drifting gently across the interface.
class SnowfallOverlay extends StatefulWidget {
  final bool isDark;
  final int flakeCount;

  const SnowfallOverlay({
    super.key,
    required this.isDark,
    this.flakeCount = 56,
  });

  @override
  State<SnowfallOverlay> createState() => _SnowfallOverlayState();
}

class _SnowfallOverlayState extends State<SnowfallOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(2027);
    _flakes = List.generate(widget.flakeCount, (i) {
      final isCrystal = i % 4 == 0;
      return _Snowflake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: isCrystal
            ? (4.0 + rng.nextDouble() * 3.2)
            : (1.8 + rng.nextDouble() * 2.8),
        speed: 0.045 + rng.nextDouble() * 0.095,
        drift: (rng.nextDouble() - 0.5) * 0.03,
        phase: rng.nextDouble() * math.pi * 2,
        opacity: 0.45 + rng.nextDouble() * 0.48,
        isCrystal: isCrystal,
        spinSpeed: (rng.nextDouble() - 0.5) * 2.4,
      );
    });
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, _) => CustomPaint(
            painter: _SnowfallPainter(
              flakes: _flakes,
              t: _ctrl.value,
              isDark: widget.isDark,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;
  final double phase;
  final double opacity;
  final bool isCrystal;
  final double spinSpeed;

  const _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.phase,
    required this.opacity,
    required this.isCrystal,
    required this.spinSpeed,
  });
}

class _SnowfallPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double t;
  final bool isDark;

  const _SnowfallPainter({
    required this.flakes,
    required this.t,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final crystalPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.25;

    final primaryFlake = isDark ? const Color(0xFFFFFFFF) : AppColors.primary;
    final softFlake = isDark ? const Color(0xFFB8E0FF) : AppColors.primaryLight;

    for (final f in flakes) {
      final yNorm = (f.y + t * f.speed * 10.0) % 1.0;
      final sway = math.sin(t * math.pi * 4 + f.phase) * 0.018;
      final xNorm = (f.x + sway + t * f.drift) % 1.0;
      final dx = (xNorm < 0 ? xNorm + 1.0 : xNorm) * size.width;
      final dy = yNorm * size.height;
      final center = Offset(dx, dy);

      final alpha = (isDark ? f.opacity * 0.92 : f.opacity * 0.56).clamp(0.0, 1.0);

      if (f.isCrystal) {
        final angle = f.phase + t * math.pi * 4 * f.spinSpeed;
        crystalPaint.color = primaryFlake.withValues(alpha: alpha);
        _drawCrystal(canvas, center, f.radius, angle, crystalPaint);
      } else {
        // Subtle frosty halo for larger flakes
        if (f.radius > 3.0) {
          glowPaint.color = softFlake.withValues(alpha: alpha * 0.45);
          canvas.drawCircle(center, f.radius * 1.65, glowPaint);
        }
        fillPaint.color = primaryFlake.withValues(alpha: alpha);
        canvas.drawCircle(center, f.radius, fillPaint);
      }
    }
  }

  void _drawCrystal(
    Canvas canvas,
    Offset center,
    double r,
    double angle,
    Paint paint,
  ) {
    for (int i = 0; i < 3; i++) {
      final a = angle + i * (math.pi / 3);
      final cosA = math.cos(a);
      final sinA = math.sin(a);
      canvas.drawLine(
        Offset(center.dx - cosA * r, center.dy - sinA * r),
        Offset(center.dx + cosA * r, center.dy + sinA * r),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.isDark != isDark;
}

/// Delicate glowing icy winter fairy-light garland for top framing accents.
class ChristmasLightsGarland extends StatefulWidget {
  final bool isDark;
  final double height;

  const ChristmasLightsGarland({
    super.key,
    required this.isDark,
    this.height = 18,
  });

  @override
  State<ChristmasLightsGarland> createState() => _ChristmasLightsGarlandState();
}

class _ChristmasLightsGarlandState extends State<ChristmasLightsGarland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, _) => CustomPaint(
              painter: _GarlandPainter(
                phase: _ctrl.value * math.pi * 2,
                isDark: widget.isDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GarlandPainter extends CustomPainter {
  final double phase;
  final bool isDark;

  const _GarlandPainter({required this.phase, required this.isDark});

  static const _bulbColors = [
    Color(0xFFFFFFFF), // Snow White
    Color(0xFF7CC4FF), // Ice Blue
    Color(0xFFD8E8FA), // Silver Frost
    Color(0xFF56A3F5), // Sky Blue
    AppColors.santaRedLight, // Small Santa Red Accent
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;

    final wirePaint = Paint()
      ..color = (isDark ? AppColors.silverFrost : AppColors.primary)
          .withValues(alpha: isDark ? 0.30 : 0.24)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final count = (size.width / 54).clamp(6, 22).round();
    final step = size.width / count;

    final path = Path()..moveTo(0, 3);
    for (int i = 0; i < count; i++) {
      final x1 = i * step;
      final x2 = (i + 1) * step;
      final midX = (x1 + x2) / 2;
      path.quadraticBezierTo(midX, size.height * 0.72, x2, 3);
    }
    canvas.drawPath(path, wirePaint);

    for (int i = 0; i < count; i++) {
      final midX = (i + 0.5) * step;
      final midY = size.height * 0.48;
      final color = _bulbColors[i % _bulbColors.length];
      final twinkle = 0.55 + 0.45 * math.sin(phase + i * 1.15);

      // Soft icy glow
      canvas.drawCircle(
        Offset(midX, midY),
        6.5 * twinkle,
        Paint()
          ..color = color.withValues(alpha: (isDark ? 0.34 : 0.24) * twinkle)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      // Bulb core
      canvas.drawCircle(
        Offset(midX, midY),
        2.6,
        Paint()..color = color.withValues(alpha: 0.74 + 0.26 * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GarlandPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.isDark != isDark;
}

/// Small, refined Santa-hat winter emblem in Deep Navy, Ice Blue, Silver & Santa Red accent.
class SantaNotificationBadge extends StatelessWidget {
  final double size;

  const SantaNotificationBadge({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SantaBadgePainter()),
    );
  }
}

class _SantaBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Deep Navy to Ice Blue circular medallion
    canvas.drawCircle(
      center,
      w / 2,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.deepNavy, AppColors.primary],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawCircle(
      center,
      w / 2 - 0.8,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.silverFrostLight.withValues(alpha: 0.80),
    );

    // Minimal Santa hat silhouette (Santa Red accent)
    final hatPath = Path()
      ..moveTo(w * 0.24, h * 0.66)
      ..quadraticBezierTo(w * 0.42, h * 0.22, w * 0.74, h * 0.34)
      ..quadraticBezierTo(w * 0.64, h * 0.44, w * 0.70, h * 0.66)
      ..close();
    canvas.drawPath(hatPath, Paint()..color = AppColors.santaRedLight);

    // Snow-white fur trim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.62, w * 0.56, h * 0.14),
        Radius.circular(h * 0.07),
      ),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    // Snow-white pom-pom
    canvas.drawCircle(
      Offset(w * 0.76, h * 0.36),
      w * 0.085,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Icy rotating snowflake & Ice Blue ring spinner for loading states.
class FestiveLoadingSpinner extends StatefulWidget {
  final double size;

  const FestiveLoadingSpinner({super.key, this.size = 34});

  @override
  State<FestiveLoadingSpinner> createState() => _FestiveLoadingSpinnerState();
}

class _FestiveLoadingSpinnerState extends State<FestiveLoadingSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.primaryLight,
            ),
            backgroundColor: AppColors.primary.withValues(alpha: 0.18),
          ),
          RotationTransition(
            turns: _ctrl,
            child: Icon(
              Icons.ac_unit_rounded,
              size: widget.size * 0.52,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
