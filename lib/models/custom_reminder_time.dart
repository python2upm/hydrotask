import 'package:flutter/material.dart';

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
