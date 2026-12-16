import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/hydro_state.dart';
import '../widgets/add_water_sheet.dart';
import '../widgets/plus_modal.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  Timer? _pourTimer;
  int _pouringMl = 0;

  void _startPouring(HydroState state) {
    HapticFeedback.lightImpact();
    _pourTimer?.cancel();
    setState(() => _pouringMl = 25);
    _pourTimer = Timer.periodic(const Duration(milliseconds: 110), (_) {
      HapticFeedback.selectionClick();
      setState(() {
        _pouringMl = (_pouringMl + 25).clamp(25, 1000);
      });
    });
  }

  void _stopPouring(HydroState state) {
    if (_pourTimer == null && _pouringMl == 0) return;
    _pourTimer?.cancel();
    _pourTimer = null;
    final amount = _pouringMl;
    setState(() => _pouringMl = 0);
    if (amount > 0) {
      HapticFeedback.mediumImpact();
      state.addDrink(amount);
    }
  }

  String _formatCommas(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String _formatHeaderDate(DateTime dt) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[dt.weekday - 1]} ${dt.day} ${months[dt.month - 1]}';
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $period';
  }

  @override
  void dispose() {
    _pourTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HydroState>();
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final displayTotalMl = state.todayTotalMl + _pouringMl;
    final goalMl = state.effectiveGoalMl;
    final remainingMl = (goalMl - displayTotalMl).clamp(0, 10000);
    final fillRatio = goalMl == 0
        ? 0.0
        : (displayTotalMl / goalMl).clamp(0.0, 1.0);
    final pct = (fillRatio * 100).round();

    final String moodLabel;
    final Color moodColor;
    if (pct == 0) {
      moodLabel = 'Thirsty';
      moodColor = const Color(0xFFF59E0B);
    } else if (pct < 50) {
      moodLabel = 'Warming up';
      moodColor = primary;
    } else if (pct < 100) {
      moodLabel = 'Okay';
      moodColor = primary;
    } else {
      moodLabel = 'Hydrated!';
      moodColor = const Color(0xFF10B981);
    }

    final displayNumberText = state.unit == WaterUnit.ml
        ? _formatCommas(displayTotalMl)
        : state.formatVolume(displayTotalMl, includeUnit: false);
    final unitSuffix = state.unit == WaterUnit.ml ? 'ml' : 'oz';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          // Top Date + Streak Pill Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatHeaderDate(DateTime.now()),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Today',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_outlined,
                      size: 15,
                      color: primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${state.effectiveCurrentStreak}-day streak · best ${state.longestStreak}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Side-by-Side Bottle + Readout Hero (Compact above-the-fold)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onLongPressStart: (_) => _startPouring(state),
                onLongPressEnd: (_) => _stopPouring(state),
                onLongPressCancel: () => _stopPouring(state),
                child: SizedBox(
                  width: 96,
                  height: 178,
                  child: CustomPaint(
                    painter: _SlimBottlePainter(
                      fillRatio: fillRatio,
                      waterColor: primary,
                      outlineColor: onSurface.withValues(alpha: 0.18),
                      isPouring: _pouringMl > 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          displayNumberText,
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          unitSuffix,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14,
                          color: onSurface.withValues(alpha: 0.65),
                        ),
                        children: [
                          const TextSpan(text: 'of '),
                          TextSpan(
                            text: state.formatVolume(goalMl),
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: ' goal'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 22,
                          height: 25,
                          child: CustomPaint(
                            painter: _TinyDropMoodPainter(
                              color: moodColor,
                              happy: pct >= 50,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          moodLabel,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      remainingMl > 0
                          ? '${state.formatVolume(remainingMl)} to go'
                          : 'Daily goal reached!',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pouringMl > 0
                          ? 'Pouring +${state.formatVolume(_pouringMl)}...'
                          : 'Press and hold the bottle to fill',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: _pouringMl > 0
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _pouringMl > 0
                            ? primary
                            : onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Quick-Add Buttons Row (+100 ml | +250 ml | +500 ml | Custom)
          Row(
            children: [
              Expanded(
                child: _QuickAddPill(
                  label: '+${state.formatVolume(100)}',
                  onTap: () => state.addDrink(100),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAddPill(
                  label: '+${state.formatVolume(250)}',
                  onTap: () => state.addDrink(250),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAddPill(
                  label: '+${state.formatVolume(500)}',
                  onTap: () => state.addDrink(500),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAddPill(
                  label: 'Custom',
                  highlighted: true,
                  onTap: () => showAddWaterSheet(context),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Streak Status Line
          Row(
            children: [
              Icon(
                Icons.local_fire_department_outlined,
                size: 16,
                color: onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  remainingMl > 0
                      ? 'Streak at risk. Reach today\'s goal to make it ${state.currentStreak + 1} days.'
                      : 'Streak extended! You\'re on a ${state.effectiveCurrentStreak}-day roll.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Smart Goal Compact Banner
          InkWell(
            onTap: () => showPlusModal(context),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: onSurface.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      state.isPlusUnlocked
                          ? Icons.auto_awesome_rounded
                          : Icons.lock_outline_rounded,
                      size: 18,
                      color: state.isPlusUnlocked
                          ? primary
                          : onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Smart Goal',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.isPlusUnlocked
                              ? 'Active · Target ${state.formatVolume(goalMl)}'
                              : 'Adjust your target for exercise and heat',
                          style: TextStyle(
                            fontSize: 12,
                            color: onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    state.isPlusUnlocked ? 'Edit' : 'Try HydroTrack+',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Today's Log List
          Text(
            'Today\'s log',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          if (state.todayEntries.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(
                'No drinks logged yet today. Hold the bottle or tap a quick-add button above.',
                style: TextStyle(
                  fontSize: 13,
                  color: onSurface.withValues(alpha: 0.6),
                ),
              ),
            )
          else
            ...state.todayEntries.map((entry) {
              return Column(
                children: [
                  InkWell(
                    onTap: () => showAddWaterSheet(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              Icons.water_drop_outlined,
                              color: primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.formatVolume(entry.ml),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatTime(entry.timestamp),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: onSurface.withValues(alpha: 0.55),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: onSurface.withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Theme.of(context).dividerColor),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _QuickAddPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  const _QuickAddPill({
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: highlighted
              ? primary.withValues(alpha: 0.18)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlighted
                ? primary.withValues(alpha: 0.35)
                : Theme.of(context).dividerColor,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: highlighted
                ? primary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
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
