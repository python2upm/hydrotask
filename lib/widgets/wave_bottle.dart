import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HoldToFillBottle extends StatefulWidget {
  final double progress; // 0.0 to 1.0+
  final String displayAmount;
  final String displayGoal;
  final int percent;
  final bool isHolding;
  final int holdingAddedMl;
  final String Function(int ml) formatVolume;
  final VoidCallback onHoldStart;
  final ValueChanged<int> onHoldTick;
  final ValueChanged<int> onHoldEnd;

  const HoldToFillBottle({
    super.key,
    required this.progress,
    required this.displayAmount,
    required this.displayGoal,
    required this.percent,
    required this.isHolding,
    required this.holdingAddedMl,
    required this.formatVolume,
    required this.onHoldStart,
    required this.onHoldTick,
    required this.onHoldEnd,
  });

  @override
  State<HoldToFillBottle> createState() => _HoldToFillBottleState();
}

class _HoldToFillBottleState extends State<HoldToFillBottle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  Timer? _fillTimer;
  int _sessionAddedMl = 0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _fillTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  void _startHold() {
    HapticFeedback.lightImpact();
    _sessionAddedMl = 0;
    widget.onHoldStart();
    _fillTimer?.cancel();
    _fillTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_sessionAddedMl >= 1500) return;
      _sessionAddedMl += 10;
      if (_sessionAddedMl % 100 == 0) {
        HapticFeedback.selectionClick();
      }
      widget.onHoldTick(_sessionAddedMl);
    });
  }

  void _endHold() {
    if (_fillTimer == null) return;
    _fillTimer?.cancel();
    _fillTimer = null;
    if (_sessionAddedMl > 0) {
      HapticFeedback.mediumImpact();
    }
    widget.onHoldEnd(_sessionAddedMl);
    _sessionAddedMl = 0;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onLongPressStart: (_) => _startHold(),
      onLongPressEnd: (_) => _endHold(),
      onLongPressCancel: _endHold,
      child: AnimatedScale(
        scale: widget.isHolding ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: Column(
          children: [
            SizedBox(
              width: 170,
              height: 245,
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _BottlePainter(
                      fillFraction: widget.progress.clamp(0.0, 1.0),
                      wavePhase: _waveController.value * 2 * math.pi,
                      primaryColor: primary,
                      isDark: isDark,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.isHolding
                                  ? '+${widget.formatVolume(widget.holdingAddedMl)}'
                                  : '${widget.percent}%',
                              style: TextStyle(
                                fontSize: widget.isHolding ? 24 : 30,
                                fontWeight: FontWeight.w800,
                                color: widget.progress > 0.52
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.displayAmount,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: widget.progress > 0.46
                                    ? Colors.white.withValues(alpha: 0.92)
                                    : Theme.of(context).colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.isHolding
                  ? 'Release to log water'
                  : 'Hold bottle to pour · Goal ${widget.displayGoal}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: widget.isHolding
                    ? primary
                    : Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottlePainter extends CustomPainter {
  final double fillFraction;
  final double wavePhase;
  final Color primaryColor;
  final bool isDark;

  _BottlePainter({
    required this.fillFraction,
    required this.wavePhase,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bottle Cap
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, 4, w * 0.32, 18),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      capRect,
      Paint()..color = primaryColor.withValues(alpha: 0.85),
    );

    // Bottle Neck + Body Path
    final bodyTop = 26.0;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(16, bodyTop, w - 32, h - bodyTop - 6),
      const Radius.circular(32),
    );
    final bodyPath = Path()..addRRect(bodyRect);

    // Bottle background
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = isDark ? const Color(0xFF1E2533) : const Color(0xFFE8EFFB),
    );

    // Clipped Wave Water Fill
    canvas.save();
    canvas.clipPath(bodyPath);

    final innerHeight = h - bodyTop - 6;
    final waterSurfaceY = (h - 6) - (innerHeight * fillFraction);

    if (fillFraction > 0.005) {
      // Back wave
      final backWave = Path()..moveTo(16, h);
      for (double x = 16; x <= w - 16; x += 4) {
        final y =
            waterSurfaceY +
            math.sin((x / w * 2 * math.pi) + wavePhase + 1.4) * 5;
        backWave.lineTo(x, y);
      }
      backWave
        ..lineTo(w - 16, h)
        ..close();
      canvas.drawPath(
        backWave,
        Paint()..color = primaryColor.withValues(alpha: 0.45),
      );

      // Front wave
      final frontWave = Path()..moveTo(16, h);
      for (double x = 16; x <= w - 16; x += 4) {
        final y =
            waterSurfaceY + math.sin((x / w * 2 * math.pi) + wavePhase) * 6;
        frontWave.lineTo(x, y);
      }
      frontWave
        ..lineTo(w - 16, h)
        ..close();
      canvas.drawPath(frontWave, Paint()..color = primaryColor);
    }

    // Measurement ticks (75%, 50%, 25%)
    final tickPaint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF0F172A)).withValues(
        alpha: 0.22,
      )
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (final ratio in [0.25, 0.50, 0.75]) {
      final ty = (h - 6) - (innerHeight * ratio);
      canvas.drawLine(Offset(26, ty), Offset(40, ty), tickPaint);
    }

    canvas.restore();

    // Bottle Outline Border
    canvas.drawPath(
      bodyPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = primaryColor.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _BottlePainter oldDelegate) => true;
}
