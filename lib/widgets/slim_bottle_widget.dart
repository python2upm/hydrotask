import 'package:flutter/material.dart';

class SlimBottleWidget extends StatelessWidget {
  final double fillRatio;
  final bool isPouring;
  final VoidCallback onPourStart;
  final VoidCallback onPourEnd;

  const SlimBottleWidget({
    super.key,
    required this.fillRatio,
    required this.isPouring,
    required this.onPourStart,
    required this.onPourEnd,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onLongPressStart: (_) => onPourStart(),
      onLongPressEnd: (_) => onPourEnd(),
      onLongPressCancel: onPourEnd,
      child: SizedBox(
        width: 96,
        height: 178,
        child: CustomPaint(
          painter: _SlimBottlePainter(
            fillRatio: fillRatio,
            waterColor: primary,
            outlineColor: onSurface.withValues(alpha: 0.18),
            isPouring: isPouring,
          ),
        ),
      ),
    );
  }
}

class TinyDropMoodIcon extends StatelessWidget {
  final Color color;
  final bool happy;

  const TinyDropMoodIcon({super.key, required this.color, required this.happy});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 25,
      child: CustomPaint(
        painter: _TinyDropMoodPainter(color: color, happy: happy),
      ),
    );
  }
}

class _SlimBottlePainter extends CustomPainter {
  final double fillRatio;
  final Color waterColor;
  final Color outlineColor;
  final bool isPouring;

  _SlimBottlePainter({
    required this.fillRatio,
    required this.waterColor,
    required this.outlineColor,
    required this.isPouring,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.33, 2, w * 0.34, 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(capRect, Paint()..color = waterColor);

    final bodyPath = Path()
      ..moveTo(w * 0.36, 18)
      ..lineTo(w * 0.64, 18)
      ..lineTo(w * 0.64, 30)
      ..quadraticBezierTo(w * 0.90, 42, w * 0.90, 62)
      ..lineTo(w * 0.90, h - 14)
      ..quadraticBezierTo(w * 0.90, h - 2, w * 0.76, h - 2)
      ..lineTo(w * 0.24, h - 2)
      ..quadraticBezierTo(w * 0.10, h - 2, w * 0.10, h - 14)
      ..lineTo(w * 0.10, 62)
      ..quadraticBezierTo(w * 0.10, 42, w * 0.36, 30)
      ..close();

    canvas.drawPath(
      bodyPath,
      Paint()..color = waterColor.withValues(alpha: 0.05),
    );

    if (fillRatio > 0) {
      canvas.save();
      canvas.clipPath(bodyPath);
      final waterTop = (h - 2) - ((h - 24) * fillRatio);
      canvas.drawRect(
        Rect.fromLTRB(0, waterTop, w, h),
        Paint()..color = waterColor,
      );
      canvas.restore();
    }

    canvas.drawLine(
      Offset(w * 0.21, 66),
      Offset(w * 0.21, h - 22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    final tickPaint = Paint()
      ..color = outlineColor
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final yFrac in [0.40, 0.60, 0.80]) {
      canvas.drawLine(
        Offset(w * 0.76, h * yFrac),
        Offset(w * 0.86, h * yFrac),
        tickPaint,
      );
    }

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = isPouring ? waterColor : outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isPouring ? 2.2 : 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _SlimBottlePainter oldDelegate) =>
      oldDelegate.fillRatio != fillRatio ||
      oldDelegate.isPouring != isPouring ||
      oldDelegate.waterColor != waterColor;
}

class _TinyDropMoodPainter extends CustomPainter {
  final Color color;
  final bool happy;

  _TinyDropMoodPainter({required this.color, required this.happy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final drop = Path()
      ..moveTo(w / 2, 1)
      ..cubicTo(w * 0.92, h * 0.44, w * 0.95, h * 0.95, w / 2, h * 0.95)
      ..cubicTo(w * 0.05, h * 0.95, w * 0.08, h * 0.44, w / 2, 1)
      ..close();
    canvas.drawPath(drop, Paint()..color = color);

    final facePaint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = const Color(0xFF0F172A);

    canvas.drawCircle(Offset(w * 0.37, h * 0.56), 1.5, dotPaint);
    canvas.drawCircle(Offset(w * 0.63, h * 0.56), 1.5, dotPaint);

    if (happy) {
      final smile = Path()
        ..moveTo(w * 0.36, h * 0.70)
        ..quadraticBezierTo(w * 0.50, h * 0.80, w * 0.64, h * 0.70);
      canvas.drawPath(smile, facePaint);
    } else {
      canvas.drawLine(
        Offset(w * 0.38, h * 0.72),
        Offset(w * 0.62, h * 0.72),
        facePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TinyDropMoodPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.happy != happy;
}
