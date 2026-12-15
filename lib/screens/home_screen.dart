import 'package:flutter/material.dart';

import 'history_tab.dart';
import 'settings_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Track active nav tab: 0 = Today, 1 = History, 2 = Settings (starts at Today)
  int _selectedIndex = 0;

  // Hydration default state
  int _dailyGoalMl = 2000;
  int _currentIntakeMl = 0;

  // Store logged drink entries
  final _todayLogs = List.empty(growable: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      // Flat clean top bar
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FB),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.water_drop_rounded, color: Color(0xFF0A58F6), size: 26),
            SizedBox(width: 8),
            Text(
              'HydroTrack',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(child: _buildCurrentTab()),
      // Bottom Navigation Bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE7F0FF),
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(
              Icons.water_drop_rounded,
              color: Color(0xFF0A58F6),
            ),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFF0A58F6),
            ),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(
              Icons.settings_rounded,
              color: Color(0xFF0A58F6),
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // Bottom Navigation Tab using Switch Case
  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 0:
        return _buildTodayTab();
      case 1:
        return HistoryTab(
          todayIntakeMl: _currentIntakeMl,
          dailyGoalMl: _dailyGoalMl,
        );
      case 2:
        return SettingsTab(
          dailyGoalMl: _dailyGoalMl,
          onGoalChanged: (newGoal) {
            setState(() {
              _dailyGoalMl = newGoal;
            });
          },
          onResetTodayLogs: () {
            setState(() {
              _currentIntakeMl = 0;
              _todayLogs.clear();
            });
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // Adds a water intake entry and updates today's total
  void _addWaterIntake(int amountMl, {String label = 'Water'}) {
    final now = TimeOfDay.now();
    final formattedTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _currentIntakeMl += amountMl;
      //Insert new drink amount at index 0
      _todayLogs.insert(0, {
        'amountMl': amountMl,
        'label': label,
        'time': formattedTime,
      });
    });
  }

  //Remove logged drink and subtract volume from today total
  void _removeWaterIntake(int index) {
    final int removedAmount = _todayLogs[index]['amountMl'] as int;
    setState(() {
      //0 for prevent dip below 0
      _currentIntakeMl = (_currentIntakeMl - removedAmount).clamp(0, 100000);
      _todayLogs.removeAt(index);
    });
  }

  //Popup dialog for custom water intake (50 - 3000 ml)
  Future<void> _showCustomIntakeDialog() async {
    final TextEditingController customController = TextEditingController();
    String? dialogError;

    await showDialog(
      context: context,
      builder: (context) {
        //Give popup dialog own callback
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Custom Water Intake',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: customController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Amount (ml)',
                      hintText: 'e.g. 350',
                      suffixText: 'ml',
                      errorText: dialogError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amount = int.tryParse(customController.text.trim());
                    if (amount == null || amount < 50 || amount > 3000) {
                      setDialogState(() {
                        dialogError = 'Enter between 50 and 3,000 ml.';
                      });
                      return;
                    }
                    _addWaterIntake(amount, label: 'Custom');
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A58F6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Builds the Today Hydration Dashboard view
  Widget _buildTodayTab() {
    //Ensure the ring is cap at 100% rather than surpassing it while progress precent still display , e.g.: 110%
    final double progressRatio = (_currentIntakeMl / _dailyGoalMl).clamp(
      0.0,
      1.0,
    );
    final int progressPercent = ((_currentIntakeMl / _dailyGoalMl) * 100)
        .round();
    final int remainingMl = (_dailyGoalMl - _currentIntakeMl).clamp(
      0,
      _dailyGoalMl,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hydration Progress Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 28),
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
              children: [
                const Text(
                  "Today's Hydration",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 190,
                  height: 190,
                  //
                  child: Stack(
                    //Force bottom layer stretch and fit the box
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progressRatio,
                        strokeWidth: 14,
                        backgroundColor: const Color(0xFFE7F0FF),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF0A58F6),
                        ),
                        //Control shape of two end of progress bar line
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$progressPercent%',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$_currentIntakeMl / $_dailyGoalMl ml',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  remainingMl > 0
                      ? '$remainingMl ml left to reach your daily goal'
                      : 'Daily hydration goal reached!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: remainingMl > 0
                        ? const Color(0xFF64748B)
                        : const Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          //Quick Add
          const Text(
            'Quick Add',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              //Split 3 quick add button into equal width column in any screen size
              Expanded(
                child: _buildQuickAddButton(
                  label: '+250ml',
                  subtitle: 'Cup',
                  icon: Icons.local_drink_outlined,
                  onTap: () => _addWaterIntake(250, label: 'Cup (250ml)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAddButton(
                  label: '+500ml',
                  subtitle: 'Bottle',
                  icon: Icons.water_drop_outlined,
                  onTap: () => _addWaterIntake(500, label: 'Bottle (500ml)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAddButton(
                  label: 'Custom',
                  subtitle: 'Any ml',
                  icon: Icons.add_circle_outline_outlined,
                  onTap: _showCustomIntakeDialog,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          //Today intake log header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Logs",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                '${_todayLogs.length} entries',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Empty State OR List of Logged Drinks
          if (_todayLogs.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.water_drop_outlined,
                    size: 36,
                    color: Color(0xFF94A3B8),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No water logged yet today',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF475569),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap a quick-add button above to start tracking.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _todayLogs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final entry = _todayLogs[index];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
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
                          color: const Color(0xFFE7F0FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.water_drop_rounded,
                          color: Color(0xFF0A58F6),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry['amountMl']} ml',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${entry['label']} • ${entry['time']}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete entry',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFF94A3B8),
                          size: 20,
                        ),
                        onPressed: () => _removeWaterIntake(index),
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

  // Reusable card button for Quick Add option
  Widget _buildQuickAddButton({
    required String label,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    // Ripple inside round borders instead of spilling out as rectangle
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF0A58F6), size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}
