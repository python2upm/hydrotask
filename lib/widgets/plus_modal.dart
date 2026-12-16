import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/hydro_viewmodel.dart';

void showPlusModal(BuildContext context) {
  final state = context.read<HydroViewModel>();
  bool draftExercise = state.exerciseEnabled;
  int draftMinutes = state.exerciseMinutes;
  bool draftHotWeather = state.hotWeatherEnabled;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          final primary = Theme.of(ctx).colorScheme.primary;
          final onSurface = Theme.of(ctx).colorScheme.onSurface;

          int previewBonusMl = 0;
          if (draftExercise) {
            previewBonusMl += ((draftMinutes / 30) * 350).round();
          }
          if (draftHotWeather) {
            previewBonusMl += 500;
          }
          final previewTotalMl = (state.baseGoalMl + previewBonusMl).clamp(
            500,
            10000,
          );

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'HydroTrack+ Smart Goal',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Adapts your daily target to workouts and heat',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: onSurface.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Live Preview Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Adjusted daily target',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.formatVolume(previewTotalMl),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      if (previewBonusMl > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '+${state.formatVolume(previewBonusMl)} boost',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Workout Toggle & Duration
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(ctx).dividerColor),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'Workout activity',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text('Adds ~350 ml per 30 min'),
                        value: draftExercise,
                        onChanged: (v) =>
                            setModalState(() => draftExercise = v),
                      ),
                      if (draftExercise) ...[
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Duration: $draftMinutes min',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Slider(
                                value: draftMinutes.toDouble(),
                                min: 15,
                                max: 180,
                                divisions: 11,
                                label: '$draftMinutes min',
                                onChanged: (val) => setModalState(
                                  () => draftMinutes = val.round(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text(
                          'Hot or humid weather',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Adds +${state.formatVolume(500)} for heat loss',
                        ),
                        value: draftHotWeather,
                        onChanged: (v) =>
                            setModalState(() => draftHotWeather = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                FilledButton(
                  onPressed: () {
                    if (!state.isPlusUnlocked) {
                      state.unlockPlus();
                    }
                    state.setSmartGoal(
                      exercise: draftExercise,
                      minutes: draftMinutes,
                      hotWeather: draftHotWeather,
                    );
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    state.isPlusUnlocked
                        ? 'Apply Smart Goal'
                        : 'Unlock HydroTrack+ & Apply',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
