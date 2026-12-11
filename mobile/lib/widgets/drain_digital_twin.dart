
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class DrainDigitalTwin extends StatefulWidget {
  final double upperLevel;
  final double lowerLevel;
  final bool valveOpen;
  final bool critical;

  const DrainDigitalTwin({
    super.key,
    required this.upperLevel,
    required this.lowerLevel,
    required this.valveOpen,
    this.critical = false,
  });

  @override
  State<DrainDigitalTwin> createState() =>
      _DrainDigitalTwinState();
}

class _DrainDigitalTwinState
    extends State<DrainDigitalTwin>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF081F19),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.border,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.view_in_ar_outlined,
                color: AppTheme.primary,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'JUMEAU NUMÉRIQUE',
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 2,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            'Supervision hydraulique • Coupe isométrique',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              end: widget.upperLevel,
            ),
            duration: const Duration(milliseconds: 800),
            builder: (context, upper, child) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  end: widget.lowerLevel,
                ),
                duration:
                    const Duration(milliseconds: 800),
                builder: (context, lower, child) {
                  return AspectRatio(
                    aspectRatio: 0.95,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: DrainPainter(
                            upper: upper,
                            lower: lower,
                            valveOpen: widget.valveOpen,
                            critical: widget.critical,
                            phase: _controller.value,
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),

          const Divider(),

          Row(
            children: [
              Expanded(
                child: measurement(
                  'Drain principal',
                  widget.upperLevel,
                ),
              ),
              Expanded(
                child: measurement(
                  'Bassin de réserve',
                  widget.lowerLevel,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  widget.valveOpen
                      ? Icons.water_drop
                      : Icons.lock_outline,
                  color: widget.valveOpen
                      ? AppTheme.primary
                      : AppTheme.warning,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Commande de la vanne'),
                ),
                Text(
                  widget.valveOpen
                      ? 'OUVERTE'
                      : 'FERMÉE',
                  style: TextStyle(
                    color: widget.valveOpen
                        ? AppTheme.primary
                        : AppTheme.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Modèle schématique • Non à l’échelle',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget measurement(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${value.toStringAsFixed(1)} cm',
          style: const TextStyle(
            color: AppTheme.primary,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class DrainPainter extends CustomPainter {
  final double upper;
  final double lower;
  final bool valveOpen;
  final bool critical;
  final double phase;

  DrainPainter({
    required this.upper,
    required this.lower,
    required this.valveOpen,
    required this.critical,
    required this.phase,
  });

  final Color metal = const Color(0xFF91A99D);
  final Color aqua = const Color(0xFF73DEC3);
  final Color darkWater = const Color(0xFF167B68);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    final scale = math.min(
      size.width / 340,
      size.height / 360,
    );

    canvas.translate(
      (size.width - 340 * scale) / 2,
      (size.height - 360 * scale) / 2,
    );

    canvas.scale(scale);

    drawGrid(canvas);
    drawFoundation(canvas);
    drawRoad(canvas);

    // Upper drainage chamber
    drawTank(
      canvas,
      x: 45,
      y: 100,
      width: 125,
      depth: 50,
      height: 82,
      level: upper,
      capacity: 8,
      threshold: 5,
    );

    drawPipe(canvas);

    // Lower reserve chamber
    drawTank(
      canvas,
      x: 65,
      y: 249,
      width: 160,
      depth: 55,
      height: 65,
      level: lower,
      capacity: 4,
      threshold: 3,
    );

    drawSensor(canvas, 111, 88);
    drawSensor(canvas, 191, 237);

    drawValve(canvas);

    drawLabel(canvas, 'CHAUSSÉE', 12, 10, 10);
    drawLabel(canvas, 'DRAIN', 247, 111, 10);

    drawLabel(
      canvas,
      '${upper.toStringAsFixed(1)} cm',
      247,
      126,
      17,
      color: aqua,
    );

    drawLabel(
      canvas,
      'SERVOMOTEUR',
      207,
      202,
      9,
    );

    drawLabel(
      canvas,
      valveOpen ? 'OUVERT' : 'FERMÉ',
      207,
      216,
      11,
      color: valveOpen
          ? AppTheme.primary
          : AppTheme.warning,
    );

    drawLabel(
      canvas,
      'RÉSERVE',
      255,
      307,
      9,
    );

    drawLabel(
      canvas,
      '${lower.toStringAsFixed(1)} cm',
      255,
      320,
      15,
      color: aqua,
    );

    if (critical) {
      final pulse =
          0.4 + 0.6 * math.sin(phase * math.pi).abs();

      canvas.drawCircle(
        const Offset(310, 25),
        9,
        Paint()
          ..color = AppTheme.critical.withValues(
            alpha: pulse,
          ),
      );

      drawLabel(
        canvas,
        'CRITIQUE',
        240,
        10,
        11,
        color: AppTheme.critical,
      );
    }

    canvas.restore();
  }

  void drawGrid(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFF29483B)
      ..strokeWidth = 0.4;

    for (double x = 0; x < 340; x += 17) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, 360),
        paint,
      );
    }

    for (double y = 0; y < 360; y += 17) {
      canvas.drawLine(
        Offset(0, y),
        Offset(340, y),
        paint,
      );
    }
  }

  void drawFoundation(Canvas canvas) {
    polygon(
      canvas,
      [
        const Offset(20, 309),
        const Offset(150, 355),
        const Offset(325, 292),
        const Offset(190, 248),
      ],
      const Color(0xFF163C2D),
      stroke: AppTheme.border,
    );
  }

  void drawRoad(Canvas canvas) {
    polygon(
      canvas,
      [
        const Offset(20, 48),
        const Offset(170, 100),
        const Offset(320, 35),
        const Offset(170, 0),
      ],
      const Color(0xFF485950),
      stroke: metal,
    );

    polygon(
      canvas,
      [
        const Offset(20, 48),
        const Offset(170, 100),
        const Offset(170, 111),
        const Offset(20, 59),
      ],
      const Color(0xFF34483F),
    );

    polygon(
      canvas,
      [
        const Offset(170, 100),
        const Offset(320, 35),
        const Offset(320, 46),
        const Offset(170, 111),
      ],
      const Color(0xFF253B31),
    );

    // Metal drainage grate
    polygon(
      canvas,
      [
        const Offset(88, 46),
        const Offset(171, 73),
        const Offset(237, 45),
        const Offset(154, 18),
      ],
      const Color(0xFF10251C),
      stroke: metal,
    );

    for (int i = 0; i < 9; i++) {
      final x = 92.0 + i * 8;

      canvas.drawLine(
        Offset(x, 46 + i * 2.6),
        Offset(x + 65, 19 + i * 2.6),
        Paint()
          ..color = metal
          ..strokeWidth = 3.5,
      );
    }
  }

  void drawTank(
    Canvas canvas, {
    required double x,
    required double y,
    required double width,
    required double depth,
    required double height,
    required double level,
    required double capacity,
    required double threshold,
  }) {
    final a = Offset(x, y);
    final b = Offset(x + width, y + width * 0.32);
    final c = Offset(
      b.dx + depth,
      b.dy - depth * 0.55,
    );
    final d = Offset(
      a.dx + depth,
      a.dy - depth * 0.55,
    );

    final down = Offset(0, height);

    final fraction =
        (level / capacity).clamp(0.0, 1.0).toDouble();

    final waterOffset =
        Offset(0, height * (1 - fraction));

    final border = level >= threshold
        ? AppTheme.warning
        : metal;

    // Dark chamber interior
    polygon(
      canvas,
      [a, b, c, d],
      const Color(0xFF12372B),
    );

    // Chamber walls
    polygon(
      canvas,
      [a, b, b + down, a + down],
      const Color(0xFF294E40),
    );

    polygon(
      canvas,
      [b, c, c + down, b + down],
      const Color(0xFF19382E),
    );

    if (fraction > 0) {
      // Front water face
      polygon(
        canvas,
        [
          a + waterOffset,
          b + waterOffset,
          b + down,
          a + down,
        ],
        darkWater,
      );

      // Side water face
      polygon(
        canvas,
        [
          b + waterOffset,
          c + waterOffset,
          c + down,
          b + down,
        ],
        const Color(0xFF238F7C),
      );

      // Top water surface
      final surface = [
        a + waterOffset,
        b + waterOffset,
        c + waterOffset,
        d + waterOffset,
      ];

      polygon(canvas, surface, aqua);

      // Animated water ripples
      canvas.save();
      canvas.clipPath(makePath(surface));

      for (int i = 0; i < 6; i++) {
        final ripple = Path();

        final baseY =
            a.dy + waterOffset.dy - 30 + i * 12;

        for (double dx = 0;
            dx <= width + depth;
            dx += 2) {
          final wave = math.sin(
                dx * 0.09 +
                    phase * 2 * math.pi +
                    i,
              ) *
              1.8;

          final py = baseY + dx * 0.22 + wave;

          if (dx == 0) {
            ripple.moveTo(x + dx, py);
          } else {
            ripple.lineTo(x + dx, py);
          }
        }

        canvas.drawPath(
          ripple,
          Paint()
            ..color = const Color(0xFFCCFFF0)
                .withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }

      canvas.restore();
    }

    // Transparent glass effect
    polygon(
      canvas,
      [a, b, b + down, a + down],
      const Color(0xFFB4E5D0).withValues(alpha: 0.08),
      stroke: border,
    );

    polygon(
      canvas,
      [b, c, c + down, b + down],
      const Color(0xFFB4E5D0).withValues(alpha: 0.05),
      stroke: border,
    );

    // Tank opening
    polygon(
      canvas,
      [a, b, c, d],
      const Color(0x00000000),
      stroke: metal,
    );

    // Threshold line
    final thresholdOffset = Offset(
      0,
      height * (1 - threshold / capacity),
    );

    final start = a + thresholdOffset;
    final end = b + thresholdOffset;

    for (int i = 0; i < 12; i++) {
      canvas.drawLine(
        Offset.lerp(start, end, i / 12)!,
        Offset.lerp(start, end, (i + 0.6) / 12)!,
        Paint()
          ..color = AppTheme.warning
          ..strokeWidth = 1.5,
      );
    }
  }

  Path pipePath() {
    return Path()
      ..moveTo(145, 208)
      ..lineTo(145, 232)
      ..quadraticBezierTo(145, 248, 163, 253)
      ..lineTo(181, 260);
  }

  void drawPipe(Canvas canvas) {
    final path = pipePath();

    canvas.drawPath(
      path,
      Paint()
        ..color = metal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF34594A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );

    if (valveOpen) {
      for (final metric in path.computeMetrics()) {
        for (int i = 0; i < 7; i++) {
          final distance =
              ((i / 7 + phase) % 1) * metric.length;

          final position =
              metric.getTangentForOffset(distance);

          if (position != null) {
            canvas.drawCircle(
              position.position,
              3.5,
              Paint()..color = aqua,
            );
          }
        }
      }
    }
  }

  void drawValve(Canvas canvas) {
    const center = Offset(145, 230);

    canvas.drawCircle(
      center,
      13,
      Paint()..color = const Color(0xFF173A2C),
    );

    canvas.drawCircle(
      center,
      13,
      Paint()
        ..color = valveOpen
            ? AppTheme.primary
            : AppTheme.warning
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    canvas.drawLine(
      valveOpen
          ? const Offset(145, 222)
          : const Offset(137, 230),
      valveOpen
          ? const Offset(145, 238)
          : const Offset(153, 230),
      Paint()
        ..color = AppTheme.textPrimary
        ..strokeWidth = 3,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(116, 202, 25, 19),
        const Radius.circular(3),
      ),
      Paint()..color = AppTheme.primary,
    );

    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(120, 207 + i * 4.0),
        Offset(137, 207 + i * 4.0),
        Paint()
          ..color = AppTheme.background
          ..strokeWidth = 1,
      );
    }
  }

  void drawSensor(
    Canvas canvas,
    double x,
    double y,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 12, y, 24, 8),
        const Radius.circular(2),
      ),
      Paint()..color = AppTheme.primary,
    );

    for (double offset in [-6.0, 6.0]) {
      canvas.drawCircle(
        Offset(x + offset, y + 4),
        3,
        Paint()..color = AppTheme.background,
      );
    }

    final radius = 5 + phase * 15;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(x, y + 9),
        radius: radius,
      ),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      Paint()
        ..color = AppTheme.primary.withValues(
          alpha: 1 - phase,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  Path makePath(List<Offset> points) {
    final path = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    return path..close();
  }

  void polygon(
    Canvas canvas,
    List<Offset> points,
    Color color, {
    Color? stroke,
  }) {
    final path = makePath(points);

    canvas.drawPath(
      path,
      Paint()..color = color,
    );

    if (stroke != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  void drawLabel(
    Canvas canvas,
    String text,
    double x,
    double y,
    double fontSize, {
    Color color = const Color(0xFFA6BCAD),
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(x, y));
  }

  @override
  bool shouldRepaint(covariant DrainPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.upper != upper ||
        oldDelegate.lower != lower ||
        oldDelegate.valveOpen != valveOpen ||
        oldDelegate.critical != critical;
  }
}
