import 'weighing_ticket.dart';

enum StatsPeriod {
  daily,
  monthly;

  String get label {
    switch (this) {
      case StatsPeriod.daily:
        return 'Theo ngày';
      case StatsPeriod.monthly:
        return 'Theo tháng';
    }
  }
}

enum StatsMetric {
  revenue,
  weight;

  String get label {
    switch (this) {
      case StatsMetric.revenue:
        return 'Doanh thu';
      case StatsMetric.weight:
        return 'Sản lượng (kg)';
    }
  }
}

class StatsBucket {
  const StatsBucket({
    required this.key,
    required this.shortLabel,
    required this.fullLabel,
    required this.anchorDate,
    required this.revenue,
    required this.netWeight,
    required this.grossWeight,
    required this.ticketCount,
    required this.bagCount,
    required this.tickets,
  });

  final String key;
  final String shortLabel;
  final String fullLabel;
  final DateTime anchorDate;
  final int revenue;
  final double netWeight;
  final double grossWeight;
  final int ticketCount;
  final int bagCount;
  final List<WeighingTicket> tickets;

  double valueFor(StatsMetric metric) {
    switch (metric) {
      case StatsMetric.revenue:
        return revenue.toDouble();
      case StatsMetric.weight:
        return netWeight;
    }
  }
}

class ItemBreakdown {
  const ItemBreakdown({
    required this.itemName,
    required this.revenue,
    required this.netWeight,
    required this.ticketCount,
    required this.revenueShare,
    required this.weightShare,
  });

  final String itemName;
  final int revenue;
  final double netWeight;
  final int ticketCount;
  final double revenueShare;
  final double weightShare;
}

class StatisticsOverview {
  const StatisticsOverview({
    required this.buckets,
    required this.itemBreakdowns,
    required this.totalRevenue,
    required this.totalNetWeight,
    required this.totalGrossWeight,
    required this.totalTareWeight,
    required this.totalImpurityWeight,
    required this.totalTickets,
    required this.totalBags,
  });

  final List<StatsBucket> buckets;
  final List<ItemBreakdown> itemBreakdowns;
  final int totalRevenue;
  final double totalNetWeight;
  final double totalGrossWeight;
  final double totalTareWeight;
  final double totalImpurityWeight;
  final int totalTickets;
  final int totalBags;

  int get averagePricePerKg {
    if (totalNetWeight <= 0) return 0;
    return (totalRevenue / totalNetWeight).round();
  }
}

class StatisticsAggregator {
  const StatisticsAggregator._();

  static StatisticsOverview buildDaily(
    List<WeighingTicket> allTickets, {
    int days = 7,
    DateTime? referenceDate,
    bool completedOnly = false,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = today.subtract(Duration(days: days - 1));

    final filtered = allTickets.where((ticket) {
      if (completedOnly && ticket.status != TicketStatus.completed) {
        return false;
      }
      final day = DateTime(
        ticket.createdAt.year,
        ticket.createdAt.month,
        ticket.createdAt.day,
      );
      return !day.isBefore(startDate) && !day.isAfter(today);
    }).toList();

    final grouped = <String, List<WeighingTicket>>{};
    for (final ticket in filtered) {
      final key = _dayKey(ticket.createdAt);
      grouped.putIfAbsent(key, () => []).add(ticket);
    }

    final buckets = <StatsBucket>[];
    for (var i = 0; i < days; i++) {
      final date = startDate.add(Duration(days: i));
      final key = _dayKey(date);
      final dayTickets = grouped[key] ?? const [];
      buckets.add(
        _buildBucket(
          key: key,
          shortLabel: '${date.day}/${date.month}',
          fullLabel:
              '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
          anchorDate: date,
          tickets: dayTickets,
        ),
      );
    }

    return _buildOverview(buckets, filtered);
  }

  static StatisticsOverview buildMonthly(
    List<WeighingTicket> allTickets, {
    required int year,
    bool completedOnly = false,
  }) {
    final filtered = allTickets.where((ticket) {
      if (completedOnly && ticket.status != TicketStatus.completed) {
        return false;
      }
      return ticket.createdAt.year == year;
    }).toList();

    final grouped = <int, List<WeighingTicket>>{};
    for (final ticket in filtered) {
      grouped.putIfAbsent(ticket.createdAt.month, () => []).add(ticket);
    }

    final buckets = <StatsBucket>[];
    for (var month = 1; month <= 12; month++) {
      final date = DateTime(year, month, 1);
      final monthTickets = grouped[month] ?? const [];
      buckets.add(
        _buildBucket(
          key: '$year-${month.toString().padLeft(2, '0')}',
          shortLabel: 'T$month',
          fullLabel: 'Tháng ${month.toString().padLeft(2, '0')}/$year',
          anchorDate: date,
          tickets: monthTickets,
        ),
      );
    }

    return _buildOverview(buckets, filtered);
  }

  static List<int> availableYears(
    List<WeighingTicket> tickets, {
    DateTime? referenceDate,
  }) {
    final currentYear = (referenceDate ?? DateTime.now()).year;
    final years = <int>{currentYear};
    for (final ticket in tickets) {
      years.add(ticket.createdAt.year);
    }
    final sorted = years.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  static StatsBucket _buildBucket({
    required String key,
    required String shortLabel,
    required String fullLabel,
    required DateTime anchorDate,
    required List<WeighingTicket> tickets,
  }) {
    final revenue = tickets.fold(0, (sum, t) => sum + t.totalAmount);
    final netWeight = _round3(
      tickets.fold(0.0, (sum, t) => sum + t.netWeight),
    );
    final grossWeight = _round3(
      tickets.fold(0.0, (sum, t) => sum + t.totalGrossWeight),
    );
    final bagCount = tickets.fold(0, (sum, t) => sum + t.totalBags);

    return StatsBucket(
      key: key,
      shortLabel: shortLabel,
      fullLabel: fullLabel,
      anchorDate: anchorDate,
      revenue: revenue,
      netWeight: netWeight,
      grossWeight: grossWeight,
      ticketCount: tickets.length,
      bagCount: bagCount,
      tickets: tickets,
    );
  }

  static StatisticsOverview _buildOverview(
    List<StatsBucket> buckets,
    List<WeighingTicket> filtered,
  ) {
    final totalRevenue = filtered.fold(0, (sum, t) => sum + t.totalAmount);
    final totalNetWeight = _round3(
      filtered.fold(0.0, (sum, t) => sum + t.netWeight),
    );
    final totalGrossWeight = _round3(
      filtered.fold(0.0, (sum, t) => sum + t.totalGrossWeight),
    );
    final totalTareWeight = _round3(
      filtered.fold(0.0, (sum, t) => sum + t.totalTareWeight),
    );
    final totalImpurityWeight = _round3(
      filtered.fold(0.0, (sum, t) => sum + t.impurityWeight),
    );
    final totalBags = filtered.fold(0, (sum, t) => sum + t.totalBags);

    final byItem = <String, List<WeighingTicket>>{};
    for (final ticket in filtered) {
      final name = ticket.itemName.trim().isEmpty
          ? 'Khác'
          : ticket.itemName.trim();
      byItem.putIfAbsent(name, () => []).add(ticket);
    }

    final breakdowns = byItem.entries.map((entry) {
      final rev = entry.value.fold(0, (sum, t) => sum + t.totalAmount);
      final net = _round3(
        entry.value.fold(0.0, (sum, t) => sum + t.netWeight),
      );
      return ItemBreakdown(
        itemName: entry.key,
        revenue: rev,
        netWeight: net,
        ticketCount: entry.value.length,
        revenueShare: totalRevenue > 0 ? rev / totalRevenue : 0.0,
        weightShare: totalNetWeight > 0 ? net / totalNetWeight : 0.0,
      );
    }).toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return StatisticsOverview(
      buckets: buckets,
      itemBreakdowns: breakdowns,
      totalRevenue: totalRevenue,
      totalNetWeight: totalNetWeight,
      totalGrossWeight: totalGrossWeight,
      totalTareWeight: totalTareWeight,
      totalImpurityWeight: totalImpurityWeight,
      totalTickets: filtered.length,
      totalBags: totalBags,
    );
  }

  static String _dayKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static double _round3(double value) => (value * 1000).roundToDouble() / 1000;
}
