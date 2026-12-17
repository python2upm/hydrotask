import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/hydro_enums.dart';
import '../viewmodels/hydro_viewmodel.dart';
import '../widgets/add_water_sheet.dart';
import '../widgets/plus_modal.dart';
import '../widgets/quick_add_pill.dart';
import '../widgets/slim_bottle_widget.dart';
import '../widgets/today_sheets.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  Timer? _pourTimer;
  int _pouringMl = 0;

  void _startPouring(HydroViewModel vm) {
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

  void _stopPouring(HydroViewModel vm) {
    if (_pourTimer == null && _pouringMl == 0) return;
    _pourTimer?.cancel();
    _pourTimer = null;
    final amount = _pouringMl;
    setState(() => _pouringMl = 0);
    if (amount > 0) {
      HapticFeedback.mediumImpact();
      vm.addDrink(amount);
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
    final vm = context.watch<HydroViewModel>();
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final displayTotalMl = vm.todayTotalMl + _pouringMl;
    final goalMl = vm.effectiveGoalMl;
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

    final displayNumberText = vm.unit == WaterUnit.ml
        ? _formatCommas(displayTotalMl)
        : vm.formatVolume(displayTotalMl, includeUnit: false);
    final unitSuffix = vm.unit == WaterUnit.ml ? 'ml' : 'oz';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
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
                      '${vm.effectiveCurrentStreak}-day streak · best ${vm.longestStreak}',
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SlimBottleWidget(
                fillRatio: fillRatio,
                isPouring: _pouringMl > 0,
                onPourStart: () => _startPouring(vm),
                onPourEnd: () => _stopPouring(vm),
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
                            text: vm.formatVolume(goalMl),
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
                        TinyDropMoodIcon(color: moodColor, happy: pct >= 50),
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
                          ? '${vm.formatVolume(remainingMl)} to go'
                          : 'Daily goal reached!',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _pouringMl > 0
                          ? 'Pouring +${vm.formatVolume(_pouringMl)}...'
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
          Row(
            children: [
              Expanded(
                child: QuickAddPill(
                  label: '+${vm.formatVolume(100)}',
                  onTap: () => vm.addDrink(100),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: QuickAddPill(
                  label: '+${vm.formatVolume(250)}',
                  onTap: () => vm.addDrink(250),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: QuickAddPill(
                  label: '+${vm.formatVolume(500)}',
                  onTap: () => vm.addDrink(500),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: QuickAddPill(
                  label: 'Custom',
                  highlighted: true,
                  onTap: () => showAddWaterSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                      ? 'Streak at risk. Reach today\'s goal to make it ${vm.currentStreak + 1} days.'
                      : 'Streak extended! You\'re on a ${vm.effectiveCurrentStreak}-day roll.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                      vm.isPlusUnlocked
                          ? Icons.auto_awesome_rounded
                          : Icons.lock_outline_rounded,
                      size: 18,
                      color: vm.isPlusUnlocked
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
                          vm.isPlusUnlocked
                              ? 'Active · Target ${vm.formatVolume(goalMl)}'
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
                    vm.isPlusUnlocked ? 'Edit' : 'Try HydroTrack+',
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
          Text(
            'Today\'s log',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          if (vm.todayEntries.isEmpty)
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
            ...vm.todayEntries.map((entry) {
              return Column(
                children: [
                  InkWell(
                    onTap: () => showEditDrinkSheet(context, entry),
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
                                  vm.formatVolume(entry.ml),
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
