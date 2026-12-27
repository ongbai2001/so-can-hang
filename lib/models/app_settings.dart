import 'weighing_ticket.dart';

class AppSettings {
  const AppSettings({
    this.shopName = 'Sổ Cân Hàng',
    this.shopPhone = '',
    this.shopAddress = '',
    this.defaultTareMode = TareMode.perBag,
    this.defaultTarePerBag = 0.2,
    this.quickDecimalMode = false,
    this.quickItems = defaultQuickItems,
  });

  static const List<String> defaultQuickItems = [
    'Lúa tươi',
    'Sầu riêng',
    'Cà phê tươi',
    'Tiêu đen',
    'Mít Thái',
    'Hải sản',
    'Sắt phế liệu',
    'Nhựa tái chế',
  ];

  final String shopName;
  final String shopPhone;
  final String shopAddress;
  final TareMode defaultTareMode;
  final double defaultTarePerBag;
  final bool quickDecimalMode;
  final List<String> quickItems;

  AppSettings copyWith({
    String? shopName,
    String? shopPhone,
    String? shopAddress,
    TareMode? defaultTareMode,
    double? defaultTarePerBag,
    bool? quickDecimalMode,
    List<String>? quickItems,
  }) {
    return AppSettings(
      shopName: shopName ?? this.shopName,
      shopPhone: shopPhone ?? this.shopPhone,
      shopAddress: shopAddress ?? this.shopAddress,
      defaultTareMode: defaultTareMode ?? this.defaultTareMode,
      defaultTarePerBag: defaultTarePerBag ?? this.defaultTarePerBag,
      quickDecimalMode: quickDecimalMode ?? this.quickDecimalMode,
      quickItems: quickItems ?? this.quickItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopName': shopName,
      'shopPhone': shopPhone,
      'shopAddress': shopAddress,
      'defaultTareMode': defaultTareMode.name,
      'defaultTarePerBag': defaultTarePerBag,
      'quickDecimalMode': quickDecimalMode,
      'quickItems': quickItems,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawItems = json['quickItems'] as List<dynamic>?;
    final items = rawItems?.whereType<String>().where((s) => s.trim().isNotEmpty).toList();
    return AppSettings(
      shopName: json['shopName'] as String? ?? 'Sổ Cân Hàng',
      shopPhone: json['shopPhone'] as String? ?? '',
      shopAddress: json['shopAddress'] as String? ?? '',
      defaultTareMode: TareMode.fromName(json['defaultTareMode'] as String?),
      defaultTarePerBag: (json['defaultTarePerBag'] as num?)?.toDouble() ?? 0.2,
      quickDecimalMode: json['quickDecimalMode'] as bool? ?? false,
      quickItems: (items == null || items.isEmpty) ? defaultQuickItems : items,
    );
  }
}
