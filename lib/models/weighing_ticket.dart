import 'weight_entry.dart';

enum TareMode {
  perBag,
  perEntry,
  fixed;

  String get label {
    switch (this) {
      case TareMode.perBag:
        return 'Theo số bao/rổ';
      case TareMode.perEntry:
        return 'Theo từng mã cân';
      case TareMode.fixed:
        return 'Cố định cả phiếu';
    }
  }

  String get shortLabel {
    switch (this) {
      case TareMode.perBag:
        return 'Theo bao/rổ';
      case TareMode.perEntry:
        return 'Từng mã cân';
      case TareMode.fixed:
        return 'Trừ cố định';
    }
  }

  String get description {
    switch (this) {
      case TareMode.perBag:
        return 'Tự động nhân tổng số bao/rổ với khối lượng bì mỗi bao.';
      case TareMode.perEntry:
        return 'Nhập khối lượng bì riêng cho từng lần cân (rổ, sọt, thùng khác nhau).';
      case TareMode.fixed:
        return 'Nhập tổng số kg bì trừ trực tiếp cho toàn bộ phiếu cân.';
    }
  }

  static TareMode fromName(String? value) {
    return TareMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => TareMode.perBag,
    );
  }
}

enum TicketStatus {
  draft,
  completed;

  String get label {
    switch (this) {
      case TicketStatus.draft:
        return 'Đang cân';
      case TicketStatus.completed:
        return 'Đã chốt';
    }
  }

  static TicketStatus fromName(String? value) {
    return TicketStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TicketStatus.draft,
    );
  }
}

class WeighingTicket {
  const WeighingTicket({
    required this.id,
    required this.code,
    required this.customerName,
    this.customerPhone = '',
    required this.itemName,
    this.unitPrice = 0,
    this.entries = const [],
    this.tareMode = TareMode.perBag,
    this.tarePerBag = 0.0,
    this.fixedTare = 0.0,
    this.impurityPercent = 0.0,
    this.depositAmount = 0,
    this.note = '',
    this.status = TicketStatus.draft,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String code;
  final String customerName;
  final String customerPhone;
  final String itemName;
  final int unitPrice;
  final List<WeightEntry> entries;
  final TareMode tareMode;
  final double tarePerBag;
  final double fixedTare;
  final double impurityPercent;
  final int depositAmount;
  final String note;
  final TicketStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get entryCount => entries.length;

  int get totalBags => entries.fold(0, (sum, entry) => sum + entry.bagCount);

  double get totalGrossWeight =>
      _round3(entries.fold(0.0, (sum, entry) => sum + entry.grossWeight));

  double get totalTareWeight {
    double raw;
    switch (tareMode) {
      case TareMode.perBag:
        raw = totalBags * tarePerBag;
      case TareMode.perEntry:
        raw = entries.fold(0.0, (sum, entry) => sum + entry.tareWeight);
      case TareMode.fixed:
        raw = fixedTare;
    }
    return _round3(raw < 0 ? 0.0 : raw);
  }

  double get weightAfterTare {
    final diff = totalGrossWeight - totalTareWeight;
    return _round3(diff < 0 ? 0.0 : diff);
  }

  double get clampedImpurityPercent => impurityPercent.clamp(0.0, 100.0);

  double get impurityWeight =>
      _round3(weightAfterTare * (clampedImpurityPercent / 100.0));

  double get netWeight {
    final net = weightAfterTare - impurityWeight;
    return _round3(net < 0 ? 0.0 : net);
  }

  int get totalAmount => (netWeight * unitPrice).round();

  int get remainingAmount => totalAmount - depositAmount;

  List<List<WeightEntry>> get entryRowsOfFive {
    final rows = <List<WeightEntry>>[];
    for (var i = 0; i < entries.length; i += 5) {
      final end = (i + 5 < entries.length) ? i + 5 : entries.length;
      rows.add(entries.sublist(i, end));
    }
    return rows;
  }

  WeighingTicket copyWith({
    String? id,
    String? code,
    String? customerName,
    String? customerPhone,
    String? itemName,
    int? unitPrice,
    List<WeightEntry>? entries,
    TareMode? tareMode,
    double? tarePerBag,
    double? fixedTare,
    double? impurityPercent,
    int? depositAmount,
    String? note,
    TicketStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeighingTicket(
      id: id ?? this.id,
      code: code ?? this.code,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      itemName: itemName ?? this.itemName,
      unitPrice: unitPrice ?? this.unitPrice,
      entries: entries ?? this.entries,
      tareMode: tareMode ?? this.tareMode,
      tarePerBag: tarePerBag ?? this.tarePerBag,
      fixedTare: fixedTare ?? this.fixedTare,
      impurityPercent: impurityPercent ?? this.impurityPercent,
      depositAmount: depositAmount ?? this.depositAmount,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'itemName': itemName,
      'unitPrice': unitPrice,
      'entries': entries.map((e) => e.toJson()).toList(),
      'tareMode': tareMode.name,
      'tarePerBag': tarePerBag,
      'fixedTare': fixedTare,
      'impurityPercent': impurityPercent,
      'depositAmount': depositAmount,
      'note': note,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WeighingTicket.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] as List<dynamic>? ?? const [];
    return WeighingTicket(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      customerName: json['customerName'] as String? ?? 'Khách lẻ',
      customerPhone: json['customerPhone'] as String? ?? '',
      itemName: json['itemName'] as String? ?? 'Hàng hóa',
      unitPrice: (json['unitPrice'] as num?)?.toInt() ?? 0,
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(WeightEntry.fromJson)
          .toList(),
      tareMode: TareMode.fromName(json['tareMode'] as String?),
      tarePerBag: (json['tarePerBag'] as num?)?.toDouble() ?? 0.0,
      fixedTare: (json['fixedTare'] as num?)?.toDouble() ?? 0.0,
      impurityPercent: (json['impurityPercent'] as num?)?.toDouble() ?? 0.0,
      depositAmount: (json['depositAmount'] as num?)?.toInt() ?? 0,
      note: json['note'] as String? ?? '',
      status: TicketStatus.fromName(json['status'] as String?),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static double _round3(double value) => (value * 1000).roundToDouble() / 1000;
}
