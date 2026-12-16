import 'package:flutter/material.dart';

enum WaterUnit { ml, oz }

enum AppThemeSetting { auto, light, dark }

enum ReminderMode { interval, customTimes }

class DrinkEntry {
  final String id;
  int ml;
  DateTime timestamp;

  DrinkEntry({required this.id, required this.ml, required this.timestamp});
}

class CustomReminderTime {
  final String id;
  TimeOfDay time;
  bool enabled;

  CustomReminderTime({
    required this.id,
    required this.time,
    this.enabled = true,
  });
}

class DayHistory {
  final DateTime date;
  final int totalMl;
  final int goalMl;
  final TimeOfDay? goalReachedAt;

  DayHistory({
    required this.date,
    required this.totalMl,
    required this.goalMl,
    this.goalReachedAt,
  });
}

class HydroState extends ChangeNotifier {
  static const double mlPerOz = 29.5735;

  // Navigation
  int currentTabIndex = 0; // 0: Today, 1: Insights, 2: Reminders, 3: You

  // Auth & Profile
  bool isAuthenticated = true;
  String displayName = 'Alex Rivera';
  String username = 'alexrivera';

  // Preferences
  WaterUnit unit = WaterUnit.ml;
  AppThemeSetting themeSetting = AppThemeSetting.auto;

  // Goals & Smart Goal (HydroTrack+)
  int baseGoalMl = 2500;
  bool isPlusUnlocked = false;
  bool exerciseEnabled = false;
  int exerciseMinutes = 30;
  bool hotWeatherEnabled = false;

  // Today's Intake & Streaks
  final List<DrinkEntry> todayEntries = [];
  TimeOfDay? todayGoalReachedAt;
  bool celebrationShownToday = false;
  int currentStreak = 4;
  int longestStreak = 12;

  // History
  final List<DayHistory> history = [];

  HydroState() {
    _seedInitialHistory();
  }

  void _seedInitialHistory() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Seed past 29 days (oldest to yesterday) so both Week (7d) and Month (30d) charts work
    const sampleVolumes = [
      2100,
      2600,
      1800,
      2550,
      2900,
      2400,
      1500,
      2650,
      2750,
      2200,
      2500,
      3100,
      1950,
      2550,
      2800,
      2450,
      1700,
      2600,
      2950,
      2500,
      2300,
      2700,
      1600,
      2550,
      2850,
      2600,
      2150,
      2750,
      2400,
    ];
    for (int i = 0; i < sampleVolumes.length; i++) {
      final daysAgo = sampleVolumes.length - i;
      final date = today.subtract(Duration(days: daysAgo));
      final ml = sampleVolumes[i];
      final met = ml >= 2500;
      history.add(
        DayHistory(
          date: date,
          totalMl: ml,
          goalMl: 2500,
          goalReachedAt: met
              ? TimeOfDay(hour: 16 + (i % 5), minute: (i * 13) % 60)
              : null,
        ),
      );
    }
  }

  // Reminders
  bool notificationPermissionGranted = false;
  ReminderMode reminderMode = ReminderMode.interval;
  int intervalHours = 2;
  final List<CustomReminderTime> customTimes = [
    CustomReminderTime(id: 'r1', time: const TimeOfDay(hour: 9, minute: 0)),
    CustomReminderTime(id: 'r2', time: const TimeOfDay(hour: 12, minute: 30)),
    CustomReminderTime(id: 'r3', time: const TimeOfDay(hour: 16, minute: 0)),
    CustomReminderTime(id: 'r4', time: const TimeOfDay(hour: 19, minute: 30)),
  ];
  TimeOfDay activeStart = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay activeEnd = const TimeOfDay(hour: 22, minute: 0);
  bool dailyCheckIn = true;
  bool vibrationOnly = false;
  bool pauseAtGoal = true;

  // Toast / Undo state
  String? toastMessage;
  VoidCallback? toastUndoCallback;
  int toastRevision = 0;

  // Computed Getters
  List<DayHistory> get full30DaySeries {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      ...history,
      DayHistory(
        date: today,
        totalMl: todayTotalMl,
        goalMl: effectiveGoalMl,
        goalReachedAt: todayGoalReachedAt,
      ),
    ];
  }

  int get effectiveGoalMl {
    int bonus = 0;
    if (isPlusUnlocked) {
      if (exerciseEnabled) bonus += ((exerciseMinutes / 30) * 350).round();
      if (hotWeatherEnabled) bonus += 500;
    }
    return (baseGoalMl + bonus).clamp(500, 10000);
  }

  int get todayTotalMl => todayEntries.fold(0, (sum, e) => sum + e.ml);

  double get completionRatio => effectiveGoalMl == 0
      ? 0
      : (todayTotalMl / effectiveGoalMl).clamp(0.0, 2.0);

  ThemeMode get themeMode {
    switch (themeSetting) {
      case AppThemeSetting.light:
        return ThemeMode.light;
      case AppThemeSetting.dark:
        return ThemeMode.dark;
      case AppThemeSetting.auto:
        return ThemeMode.system;
    }
  }

  // Unit Helpers
  String formatVolume(int ml, {bool includeUnit = true}) {
    if (unit == WaterUnit.ml) {
      return includeUnit ? '$ml ml' : '$ml';
    } else {
      final oz = (ml / mlPerOz).round();
      return includeUnit ? '$oz oz' : '$oz';
    }
  }

  int toMl(double inputValue) {
    if (unit == WaterUnit.ml) return inputValue.round();
    return (inputValue * mlPerOz).round();
  }

  int fromMlForInput(int ml) {
    if (unit == WaterUnit.ml) return ml;
    return (ml / mlPerOz).round();
  }

  // Actions
  void setTab(int index) {
    currentTabIndex = index;
    notifyListeners();
  }

  void setUnit(WaterUnit newUnit) {
    unit = newUnit;
    notifyListeners();
  }

  void setTheme(AppThemeSetting setting) {
    themeSetting = setting;
    notifyListeners();
  }

  void showToast(String message, {VoidCallback? onUndo}) {
    toastMessage = message;
    toastUndoCallback = onUndo;
    toastRevision++;
    notifyListeners();
  }

  void clearToast() {
    toastMessage = null;
    toastUndoCallback = null;
    notifyListeners();
  }

  void addDrink(int ml, {DateTime? at}) {
    if (ml <= 0) return;
    final wasBelowGoal = todayTotalMl < effectiveGoalMl;
    final entry = DrinkEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      ml: ml,
      timestamp: at ?? DateTime.now(),
    );
    todayEntries.insert(0, entry);

    if (wasBelowGoal && todayTotalMl >= effectiveGoalMl) {
      todayGoalReachedAt ??= TimeOfDay.now();
    }
    showToast('Added ${formatVolume(ml)}');
    notifyListeners();
  }

  void deleteDrinkWithUndo(DrinkEntry entry) {
    final index = todayEntries.indexOf(entry);
    if (index == -1) return;
    todayEntries.removeAt(index);
    if (todayTotalMl < effectiveGoalMl) {
      todayGoalReachedAt = null;
    }
    showToast(
      'Removed ${formatVolume(entry.ml)}',
      onUndo: () {
        todayEntries.insert(index.clamp(0, todayEntries.length), entry);
        if (todayTotalMl >= effectiveGoalMl) {
          todayGoalReachedAt ??= TimeOfDay.now();
        }
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void updateDrink(DrinkEntry entry, int newMl, DateTime newTimestamp) {
    if (newMl <= 0) return;
    final wasBelowGoal = todayTotalMl < effectiveGoalMl;
    entry.ml = newMl;
    entry.timestamp = newTimestamp;
    todayEntries.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (todayTotalMl >= effectiveGoalMl) {
      if (wasBelowGoal) todayGoalReachedAt ??= TimeOfDay.now();
    } else {
      todayGoalReachedAt = null;
    }
    showToast('Updated entry to ${formatVolume(newMl)}');
    notifyListeners();
  }

  void unlockPlus() {
    isPlusUnlocked = true;
    showToast('HydroTrack+ unlocked!');
    notifyListeners();
  }

  void setSmartGoal({
    required bool exercise,
    required int minutes,
    required bool hotWeather,
  }) {
    exerciseEnabled = exercise;
    exerciseMinutes = minutes.clamp(10, 300);
    hotWeatherEnabled = hotWeather;
    if (todayTotalMl < effectiveGoalMl) {
      todayGoalReachedAt = null;
    }
    showToast('Smart Goal updated (${formatVolume(effectiveGoalMl)})');
    notifyListeners();
  }

  void markCelebrationShown() {
    celebrationShownToday = true;
  }
}
