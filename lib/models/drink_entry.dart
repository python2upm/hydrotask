class DrinkEntry {
  final String id;
  int ml;
  DateTime timestamp;

  DrinkEntry({required this.id, required this.ml, required this.timestamp});

  Map<String, dynamic> toMap() {
    return {'id': id, 'ml': ml, 'timestamp': timestamp.toIso8601String()};
  }

  factory DrinkEntry.fromMap(Map<String, dynamic> map) {
    return DrinkEntry(
      id: map['id'] as String,
      ml: map['ml'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
