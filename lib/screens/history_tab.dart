import 'package:flutter/material.dart';

class HistoryTab extends StatelessWidget {
  final int todayIntakeMl;
  final int dailyGoalMl;

  const HistoryTab({
    super.key,
    required this.todayIntakeMl,
    required this.dailyGoalMl,
  });

  // Mock past 6 days + live Today data (structured for easy SQLite replacement in BE-01)
  List _getWeeklyHistory() {
    return [
      {'day': 'Wed', 'date': 'Dec 9', 'intakeMl': 2100},
      {'day': 'Thu', 'date': 'Dec 10', 'intakeMl': 1750},
      {'day': 'Fri', 'date': 'Dec 11', 'intakeMl': 2000},
      {'day': 'Sat', 'date': 'Dec 12', 'intakeMl': 1500},
      {'day': 'Sun', 'date': 'Dec 13', 'intakeMl': 2250},
      {'day': 'Mon', 'date': 'Dec 14', 'intakeMl': 1900},
      {'day': 'Today', 'date': 'Dec 15', 'intakeMl': todayIntakeMl},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final historyData = _getWeeklyHistory();

    // Calculate 7 day summary metrics dynamically from the list
    final int totalWeeklyMl = historyData.fold(
      0,
      (sum, item) => sum + (item['intakeMl'] as int),
    );
    final int dailyAverageMl = (totalWeeklyMl / historyData.length).round();
    final int goalsHitCount = historyData
        .where((item) => (item['intakeMl'] as int) >= dailyGoalMl)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //7 day Summary Stats Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '7-Day Overview',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        label: 'Daily Avg',
                        value: '$dailyAverageMl ml',
                        icon: Icons.water_drop_rounded,
                        iconColor: const Color(0xFF0A58F6),
                        bgColor: const Color(0xFFE7F0FF),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatItem(
                        label: 'Goals Hit',
                        value: '$goalsHitCount / 7 days',
                        icon: Icons.check_circle_rounded,
                        iconColor: const Color(0xFF16A34A),
                        bgColor: const Color(0xFFDCFCE7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          //Weekly bar chart card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Weekly Hydration',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Goal: $dailyGoalMl ml',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 165,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: historyData.map((entry) {
                      final int intake = entry['intakeMl'] as int;
                      final String dayLabel = entry['day'] as String;
                      final bool isGoalMet = intake >= dailyGoalMl;
                      final bool isToday = dayLabel == 'Today';

                      // Cap bar height at 100% of track height (120px)
                      final double fillRatio = (intake / dailyGoalMl).clamp(
                        0.0,
                        1.0,
                      );

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${(intake / 1000).toStringAsFixed(1)}L',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isToday
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isToday
                                      ? const Color(0xFF0A58F6)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Background bar track + filled bar
                              Container(
                                height: 115,
                                width: 22,
                                alignment: Alignment.bottomCenter,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: 115 * fillRatio,
                                  width: 22,
                                  decoration: BoxDecoration(
                                    color: isGoalMet
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF0A58F6),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                dayLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isToday
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isToday
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Daily Breakdown Header
          const Text(
            'Daily Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          //Daily Breakdown List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: historyData.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              // Reverse order so today is top
              final entry = historyData[historyData.length - 1 - index];
              final int intake = entry['intakeMl'] as int;
              final bool isGoalMet = intake >= dailyGoalMl;
              final int percent = ((intake / dailyGoalMl) * 100).round();

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isGoalMet
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFE7F0FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isGoalMet
                            ? Icons.check_circle_rounded
                            : Icons.water_drop_rounded,
                        color: isGoalMet
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF0A58F6),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry['day']} • ${entry['date']}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$intake / $dailyGoalMl ml',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isGoalMet
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isGoalMet
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Reusable stat inside the 7-Day Overview card
  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
