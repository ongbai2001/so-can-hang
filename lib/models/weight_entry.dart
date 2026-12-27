class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.grossWeight,
    this.tareWeight = 0.0,
    this.bagCount = 1,
    this.note = '',
    required this.recordedAt,
  });

  final String id;
  final double grossWeight;
  final double tareWeight;
  final int bagCount;
  final String note;
  final DateTime recordedAt;

  double get netAfterEntryTare =>
      (grossWeight - tareWeight).clamp(0.0, double.infinity);

  WeightEntry copyWith({
    String? id,
    double? grossWeight,
    double? tareWeight,
    int? bagCount,
    String? note,
    DateTime? recordedAt,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      grossWeight: grossWeight ?? this.grossWeight,
      tareWeight: tareWeight ?? this.tareWeight,
      bagCount: bagCount ?? this.bagCount,
      note: note ?? this.note,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grossWeight': grossWeight,
      'tareWeight': tareWeight,
      'bagCount': bagCount,
      'note': note,
      'recordedAt': recordedAt.toIso8601String(),
    };
  }

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      id: json['id'] as String? ?? '',
      grossWeight: (json['grossWeight'] as num?)?.toDouble() ?? 0.0,
      tareWeight: (json['tareWeight'] as num?)?.toDouble() ?? 0.0,
      bagCount: (json['bagCount'] as num?)?.toInt() ?? 1,
      note: json['note'] as String? ?? '',
      recordedAt:
          DateTime.tryParse(json['recordedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
