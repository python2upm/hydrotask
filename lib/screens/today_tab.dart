import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/hydro_state.dart';
import '../widgets/add_water_sheet.dart';
import '../widgets/drop_mascot.dart';
import '../widgets/today_sheets.dart';
import '../widgets/wave_bottle.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  bool _isHolding = false;
  int _holdingAddedMl = 0;
  bool _showCelebration = false;

  String _formattedDate(DateTime dt) {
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
    return '${weekdays[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }

  void _checkGoalCelebration(HydroState state) {
    if (state.todayTotalMl >= state.effectiveGoalMl &&
        !state.celebrationShownToday) {
      state.markCelebrationShown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _showCelebration = true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HydroState>();
    _checkGoalCelebration(state);

    final liveTotalMl = state.todayTotalMl + _holdingAddedMl;
    final liveRatio = state.effectiveGoalMl == 0
        ? 0.0
        : liveTotalMl / state.effectiveGoalMl;
    final livePercent = (liveRatio * 100).round();
    final isEveningRisk =
        DateTime.now().hour >= 18 && state.todayTotalMl < state.effectiveGoalMl;
    final goalMet = state.todayTotalMl >= state.effectiveGoalMl;

    return Stack(
      children: [
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              // Header: Date + Streak Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _formattedDate(DateTime.now()),
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => state.setTab(3), // Navigate to You tab
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFF59E0B),
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${state.currentStreak}-day streak · best ${state.longestStreak}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Dynamic Drop Mascot Card
              DropMascotCard(ratio: liveRatio),

              const SizedBox(height: 18),

              // Interactive Hold-to-Fill Wave Bottle
              Center(
                child: HoldToFillBottle(
                  progress: liveRatio,
                  displayAmount: state.formatVolume(liveTotalMl),
                  displayGoal: state.formatVolume(state.effectiveGoalMl),
                  percent: livePercent,
                  isHolding: _isHolding,
                  holdingAddedMl: _holdingAddedMl,
                  formatVolume: (ml) => state.formatVolume(ml),
                  onHoldStart: () => setState(() {
                    _isHolding = true;
                    _holdingAddedMl = 0;
                  }),
                  onHoldTick: (added) =>
                      setState(() => _holdingAddedMl = added),
                  onHoldEnd: (added) {
                    setState(() {
                      _isHolding = false;
                      _holdingAddedMl = 0;
                    });
                    if (added > 0) {
                      state.addDrink(added);
                    }
                  },
                ),
              ),

              const SizedBox(height: 18),

              // 4-Button Quick-Add Grid (+100, +250, +500, Custom)
              Row(
                children: [
                  for (final ml in [100, 250, 500]) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => state.addDrink(ml),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          '+${state.formatVolume(ml)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => showAddWaterSheet(context),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Custom',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Streak Risk / Streak Earned Status Line
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    goalMet
                        ? Icons.check_circle_rounded
                        : (isEveningRisk
                              ? Icons.warning_amber_rounded
                              : Icons.info_outline_rounded),
                    size: 15,
                    color: goalMet
                        ? const Color(0xFF10B981)
                        : (isEveningRisk
                              ? const Color(0xFFF59E0B)
                              : Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.55)),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    goalMet
                        ? 'Today counts toward your streak'
                        : (isEveningRisk
                              ? 'Streak at risk — reach your goal before midnight'
                              : 'Reach ${state.formatVolume(state.effectiveGoalMl)} to extend your streak'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: goalMet
                          ? const Color(0xFF10B981)
                          : (isEveningRisk
                                ? const Color(0xFFD97706)
                                : Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.6)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Smart Goal (HydroTrack+) Card
              InkWell(
                onTap: () => state.isPlusUnlocked
                    ? showSmartGoalSheet(context)
                    : showPlusUpsellSheet(context),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Smart Goal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    state.isPlusUnlocked ? 'PLUS' : 'PRO',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.isPlusUnlocked
                                  ? 'Adjust for exercise or hot weather'
                                  : 'Unlock dynamic exercise & weather goals',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Today's Drink Log List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Today\'s drinks',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${state.todayEntries.length} logged',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (state.todayEntries.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: const Center(
                    child: Text(
                      'No drinks logged yet today. Hold the bottle or tap +250 ml!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                )
              else
                ...state.todayEntries.map((entry) {
                  final tod = TimeOfDay.fromDateTime(entry.timestamp);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => showEditDrinkSheet(context, entry),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.water_drop_rounded,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              state.formatVolume(entry.ml),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              tod.format(context),
                              style: TextStyle(
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurface
                                  .withValues(alpha: 0.45),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        if (_showCelebration)
          GoalCelebrationOverlay(
            goalText: state.formatVolume(state.effectiveGoalMl),
            onDismiss: () => setState(() => _showCelebration = false),
          ),
      ],
    );
  }
}
