import 'package:flutter/material.dart';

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
