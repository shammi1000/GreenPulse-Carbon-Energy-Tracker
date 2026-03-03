import 'dart:convert';

enum ActivityCategory {
  electricity,
  gas,
  transport,
  cloud,
  device,
}

class ActivityLog {
  final String id;
  final DateTime timestamp;
  final ActivityCategory category;

  /// kWh for electricity/gas/device; km for transport; hours for cloud.
  final double amount;

  /// Estimated kgCO2e.
  final double carbonKg;

  final String note;

  const ActivityLog({
    required this.id,
    required this.timestamp,
    required this.category,
    required this.amount,
    required this.carbonKg,
    required this.note,
  });

  ActivityLog copyWith({
    String? id,
    DateTime? timestamp,
    ActivityCategory? category,
    double? amount,
    double? carbonKg,
    String? note,
  }) {
    return ActivityLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      carbonKg: carbonKg ?? this.carbonKg,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'category': category.name,
        'amount': amount,
        'carbonKg': carbonKg,
        'note': note,
      };

  static ActivityLog fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      category:
          ActivityCategory.values.firstWhere((e) => e.name == map['category']),
      amount: (map['amount'] as num).toDouble(),
      carbonKg: (map['carbonKg'] as num).toDouble(),
      note: (map['note'] as String?) ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  static ActivityLog fromJson(String json) =>
      fromMap(jsonDecode(json) as Map<String, dynamic>);
}
