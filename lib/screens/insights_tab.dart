import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/hydro_state.dart';

enum InsightsRange { week, month }

class _ChartBucket {
  final String label;
  final String headerTitle;
  final int totalMl;
  final int goalMl;
  final bool metGoal;
  final String statusBadge;

  const _ChartBucket({
    required this.label,
    required this.headerTitle,
    required this.totalMl,
    required this.goalMl,
    required this.metGoal,
    required this.statusBadge,
  });
}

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

  String _fullDay(DateTime dt) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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
    final isWeek = _range == InsightsRange.week;

    // Active daily series for summary stats (7 days for Week, 28 days for Month)
    final dailySeries = isWeek
        ? allDays.sublist(math.max(0, allDays.length - 7))
        : allDays.sublist(math.max(0, allDays.length - 28));

    // Build chart buckets: 7 daily bars for Week, 4 weekly bars (W1..W4) for Month
    final List<_ChartBucket> buckets;
    if (isWeek) {
      buckets = List.generate(dailySeries.length, (i) {
        final d = dailySeries[i];
        final isToday = i == dailySeries.length - 1;
        final met = d.totalMl >= d.goalMl;
        final pct = d.goalMl == 0 ? 0 : ((d.totalMl / d.goalMl) * 100).round();
        return _ChartBucket(
          label: _shortDay(d.date),
          headerTitle: isToday
              ? 'Today · ${_shortDate(d.date)}'
              : '${_shortDay(d.date)} · ${_shortDate(d.date)}',
          totalMl: d.totalMl,
          goalMl: d.goalMl,
          metGoal: met,
          statusBadge: met
              ? (d.goalReachedAt != null
                    ? 'Met at ${d.goalReachedAt!.format(context)}'
                    : 'Goal met')
              : '$pct% of goal',
        );
      });
    } else {
      buckets = List.generate(4, (wIndex) {
        final start = wIndex * 7;
        final end = math.min(start + 7, dailySeries.length);
        final slice = start < dailySeries.length
            ? dailySeries.sublist(start, end)
            : <DayHistory>[];

        final avgTotalMl = slice.isEmpty
            ? 0
            : (slice.fold<int>(0, (s, d) => s + d.totalMl) / slice.length)
                  .round();
        final avgGoalMl = slice.isEmpty
            ? state.effectiveGoalMl
            : (slice.fold<int>(0, (s, d) => s + d.goalMl) / slice.length)
                  .round();
        final metDays = slice.where((d) => d.totalMl >= d.goalMl).length;
        final rangeText = slice.isNotEmpty
            ? '${_shortDate(slice.first.date)} – ${_shortDate(slice.last.date)}'
            : '';

        return _ChartBucket(
          label: 'W${wIndex + 1}',
          headerTitle: 'Week ${wIndex + 1} · $rangeText (Daily avg)',
          totalMl: avgTotalMl,
          goalMl: avgGoalMl,
          metGoal: avgTotalMl >= avgGoalMl,
          statusBadge: '$metDays / ${slice.length} days met',
        );
      });
    }

    // Default selection to the most recent bar (Today or W4)
    final activeIndex =
        (_selectedIndex != null && _selectedIndex! < buckets.length)
        ? _selectedIndex!
        : buckets.length - 1;
    final selectedBucket = buckets[activeIndex];

    // Summary Metrics
    final totalMl = dailySeries.fold<int>(0, (s, d) => s + d.totalMl);
    final avgMl = dailySeries.isEmpty
        ? 0
        : (totalMl / dailySeries.length).round();
    final daysGoalMet = dailySeries.where((d) => d.totalMl >= d.goalMl).length;
    final bestDay = dailySeries.reduce(
      (a, b) => a.totalMl >= b.totalMl ? a : b,
    );
    final bestDayValue = bestDay.totalMl > 0
        ? (isWeek ? _fullDay(bestDay.date) : _shortDate(bestDay.date))
        : '—';

    // Chart Y-axis ceiling
    final maxBarMl = buckets.fold<int>(
      state.effectiveGoalMl,
      (prev, b) => math.max(prev, math.max(b.totalMl, b.goalMl)),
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
                      selected: isWeek,
                      onTap: () => setState(() {
                        _range = InsightsRange.week;
                        _selectedIndex = null;
                      }),
                    ),
                    _RangePill(
                      label: 'Month',
                      selected: !isWeek,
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

          // Selected Day / Week Detail Banner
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
                        selectedBucket.headerTitle,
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
                            state.formatVolume(selectedBucket.totalMl),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '/ ${state.formatVolume(selectedBucket.goalMl)}',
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
                        (selectedBucket.metGoal
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B))
                            .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    selectedBucket.statusBadge,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selectedBucket.metGoal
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
                      isWeek ? 'Last 7 days' : 'Last 4 weeks',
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
                            children: List.generate(buckets.length, (i) {
                              final item = buckets[i];
                              final isSelected = i == activeIndex;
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
                                          horizontal: isWeek ? 6 : 14,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? primary
                                              : (item.metGoal
                                                    ? const Color(
                                                        0xFF10B981,
                                                      ).withValues(alpha: 0.75)
                                                    : primary.withValues(
                                                        alpha: 0.28,
                                                      )),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 18,
                                        child: Text(
                                          item.label,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? primary
                                                : Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withValues(alpha: 0.6),
                                          ),
                                        ),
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
                    isWeek
                        ? 'Tap any bar to inspect daily intake & goal timestamp'
                        : 'Tap any week (W1–W4) to inspect weekly average',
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
                  value: '$daysGoalMet / ${dailySeries.length}',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Best day',
                  value: bestDayValue,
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
