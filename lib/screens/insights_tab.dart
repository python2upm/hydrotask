import 'dart:math' as math;

import 'insights_tab.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/hydro_state.dart';

enum InsightsRange { week, month }

class InsightsTab extends StatefulWidget {
  const InsightsTab({super.key});

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  InsightsRange _range = InsightsRange.week;
  int? _selectedIndex;

  String _shortDay(DateTime dt) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[dt.weekday - 1];
  }

  String _shortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HydroState>();
    final primary = Theme.of(context).colorScheme.primary;
    final allDays = state.full30DaySeries;
    final data = _range == InsightsRange.week
        ? allDays.sublist(math.max(0, allDays.length - 7))
        : allDays;

    // Default selection to the most recent day (Today)
    final activeIndex =
        (_selectedIndex != null && _selectedIndex! < data.length)
        ? _selectedIndex!
        : data.length - 1;
    final selectedDay = data[activeIndex];

    // Summary Metrics
    final totalMl = data.fold<int>(0, (s, d) => s + d.totalMl);
    final avgMl = data.isEmpty ? 0 : (totalMl / data.length).round();
    final daysGoalMet = data.where((d) => d.totalMl >= d.goalMl).length;
    final bestDay = data.reduce((a, b) => a.totalMl >= b.totalMl ? a : b);

    // Chart Y-axis ceiling (at least 1.2x goal or max bar)
    final maxBarMl = data.fold<int>(
      state.effectiveGoalMl,
      (prev, d) => math.max(prev, math.max(d.totalMl, d.goalMl)),
    );
    final chartMaxMl = (maxBarMl * 1.15).ceil();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          // Header + Week / Month Segmented Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Insights',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  children: [
                    _RangePill(
                      label: 'Week',
                      selected: _range == InsightsRange.week,
                      onTap: () => setState(() {
                        _range = InsightsRange.week;
                        _selectedIndex = null;
                      }),
                    ),
                    _RangePill(
                      label: 'Month',
                      selected: _range == InsightsRange.month,
                      onTap: () => setState(() {
                        _range = InsightsRange.month;
                        _selectedIndex = null;
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Selected Day Detail Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeIndex == data.length - 1
                            ? 'Today · ${_shortDate(selectedDay.date)}'
                            : '${_shortDay(selectedDay.date)} · ${_shortDate(selectedDay.date)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            state.formatVolume(selectedDay.totalMl),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '/ ${state.formatVolume(selectedDay.goalMl)}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (selectedDay.totalMl >= selectedDay.goalMl
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B))
                            .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    selectedDay.totalMl >= selectedDay.goalMl
                        ? (selectedDay.goalReachedAt != null
                              ? 'Met at ${selectedDay.goalReachedAt!.format(context)}'
                              : 'Goal met')
                        : '${((selectedDay.totalMl / selectedDay.goalMl) * 100).round()}% of goal',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selectedDay.totalMl >= selectedDay.goalMl
                          ? const Color(0xFF10B981)
                          : const Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Interactive Bar Chart Card with Dashed Goal Line
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _range == InsightsRange.week
                          ? 'Last 7 days'
                          : 'Last 30 days',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 14,
                          height: 2,
                          color: const Color(0xFF10B981),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Goal (${state.formatVolume(state.effectiveGoalMl)})',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 195,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const chartHeight = 165.0;
                      final goalY =
                          chartHeight *
                          (1 -
                              (state.effectiveGoalMl / chartMaxMl).clamp(
                                0.0,
                                1.0,
                              ));

                      return Stack(
                        children: [
                          // Dashed Goal Reference Line
                          Positioned(
                            top: goalY,
                            left: 0,
                            right: 0,
                            child: CustomPaint(
                              size: Size(constraints.maxWidth, 2),
                              painter: _DashedLinePainter(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.75),
                              ),
                            ),
                          ),
                          // Interactive Bars
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(data.length, (i) {
                              final item = data[i];
                              final isSelected = i == activeIndex;
                              final met = item.totalMl >= item.goalMl;
                              final barHeight =
                                  (chartHeight *
                                          (item.totalMl / chartMaxMl).clamp(
                                            0.03,
                                            1.0,
                                          ))
                                      .toDouble();

                              return Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      setState(() => _selectedIndex = i),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        height: barHeight,
                                        margin: EdgeInsets.symmetric(
                                          horizontal:
                                              _range == InsightsRange.week
                                              ? 6
                                              : 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? primary
                                              : (met
                                                    ? const Color(
                                                        0xFF10B981,
                                                      ).withValues(alpha: 0.75)
                                                    : primary.withValues(
                                                        alpha: 0.28,
                                                      )),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 18,
                                        child:
                                            _range == InsightsRange.week ||
                                                i % 5 == 0 ||
                                                i == data.length - 1
                                            ? Text(
                                                _range == InsightsRange.week
                                                    ? _shortDay(item.date)
                                                    : '${item.date.day}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w800
                                                      : FontWeight.w500,
                                                  color: isSelected
                                                      ? primary
                                                      : Theme.of(context)
                                                            .colorScheme
                                                            .onSurface
                                                            .withValues(
                                                              alpha: 0.55,
                                                            ),
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Tap any bar to inspect daily intake & goal timestamp',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3-Column Summary Stats Row
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Avg per day',
                  value: state.formatVolume(avgMl),
                  icon: Icons.water_drop_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Days goal met',
                  value: '$daysGoalMet / ${data.length}',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Best day',
                  value: state.formatVolume(bestDay.totalMl),
                  icon: Icons.emoji_events_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: 0.65),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(math.min(startX + dashWidth, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
