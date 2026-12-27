import 'package:material_ui/material_ui.dart';

import '../models/statistics_summary.dart';
import '../services/formatters.dart';
import '../state/ledger_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/bar_chart_widget.dart';
import 'weighing_screen.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.controller});

  final LedgerController controller;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  StatsPeriod _period = StatsPeriod.daily;
  StatsMetric _metric = StatsMetric.revenue;
  int _dailyRangeDays = 7;
  int _selectedYear = DateTime.now().year;
  bool _completedOnly = false;
  String? _selectedBucketKey;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final tickets = widget.controller.tickets;
        final years = StatisticsAggregator.availableYears(tickets);
        if (!years.contains(_selectedYear)) {
          _selectedYear = years.first;
        }

        final overview = _period == StatsPeriod.daily
            ? StatisticsAggregator.buildDaily(
                tickets,
                days: _dailyRangeDays,
                completedOnly: _completedOnly,
              )
            : StatisticsAggregator.buildMonthly(
                tickets,
                year: _selectedYear,
                completedOnly: _completedOnly,
              );

        StatsBucket? selectedBucket;
        if (_selectedBucketKey != null) {
          for (final b in overview.buckets) {
            if (b.key == _selectedBucketKey) {
              selectedBucket = b;
              break;
            }
          }
        }
        selectedBucket ??= overview.buckets.lastWhere(
          (b) => b.ticketCount > 0,
          orElse: () => overview.buckets.last,
        );

        final activeBuckets = overview.buckets
            .where((b) => b.ticketCount > 0)
            .toList()
            .reversed
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Thống kê sản lượng & doanh thu'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<StatsPeriod>(
                      segments: const [
                        ButtonSegment(
                          value: StatsPeriod.daily,
                          icon: Icon(Icons.calendar_view_day_outlined, size: 16),
                          label: Text('Theo ngày'),
                        ),
                        ButtonSegment(
                          value: StatsPeriod.monthly,
                          icon: Icon(Icons.calendar_month_outlined, size: 16),
                          label: Text('Theo tháng'),
                        ),
                      ],
                      selected: {_period},
                      onSelectionChanged: (sel) {
                        setState(() {
                          _period = sel.first;
                          _selectedBucketKey = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_period == StatsPeriod.daily)
                    ...[7, 14, 30].map((days) {
                      return ChoiceChip(
                        label: Text('$days ngày'),
                        selected: _dailyRangeDays == days,
                        onSelected: (_) => setState(() {
                          _dailyRangeDays = days;
                          _selectedBucketKey = null;
                        }),
                      );
                    })
                  else
                    DropdownButtonHideUnderline(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: DropdownButton<int>(
                          value: _selectedYear,
                          items: years
                              .map(
                                (y) => DropdownMenuItem(
                                  value: y,
                                  child: Text(
                                    'Năm $y',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              _selectedYear = val;
                              _selectedBucketKey = null;
                            });
                          },
                        ),
                      ),
                    ),
                  FilterChip(
                    label: const Text('Chỉ đã chốt'),
                    selected: _completedOnly,
                    onSelected: (v) => setState(() => _completedOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Tổng doanh thu',
                      value: AppFormatters.formatCurrency(overview.totalRevenue),
                      subtitle:
                          'TB ${AppFormatters.formatCurrency(overview.averagePricePerKg)}/kg',
                      icon: Icons.payments_outlined,
                      accentColor: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiCard(
                      label: 'Sản lượng thực tính',
                      value: AppFormatters.formatWeightSmart(
                        overview.totalNetWeight,
                      ),
                      subtitle:
                          'Thô ${AppFormatters.formatWeightSmart(overview.totalGrossWeight)}',
                      icon: Icons.scale_outlined,
                      accentColor: AppTheme.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Phiếu cân / Bao',
                      value:
                          '${overview.totalTickets} phiếu • ${overview.totalBags} bao',
                      subtitle: 'Tổng lượt ghi nhận',
                      icon: Icons.receipt_long_outlined,
                      accentColor: const Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiCard(
                      label: 'Tổng trừ bì & TC',
                      value: AppFormatters.formatWeight(
                        overview.totalTareWeight + overview.totalImpurityWeight,
                      ),
                      subtitle:
                          'Bì ${AppFormatters.formatWeight(overview.totalTareWeight, showUnit: false)} • TC ${AppFormatters.formatWeight(overview.totalImpurityWeight, showUnit: false)}',
                      icon: Icons.filter_alt_outlined,
                      accentColor: const Color(0xFF7C3AED),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _period == StatsPeriod.daily
                                  ? 'Biểu đồ $_dailyRangeDays ngày gần nhất'
                                  : 'Biểu đồ 12 tháng năm $_selectedYear',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('VNĐ', style: TextStyle(fontSize: 12)),
                            selected: _metric == StatsMetric.revenue,
                            onSelected: (_) =>
                                setState(() => _metric = StatsMetric.revenue),
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('kg', style: TextStyle(fontSize: 12)),
                            selected: _metric == StatsMetric.weight,
                            onSelected: (_) =>
                                setState(() => _metric = StatsMetric.weight),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      StatsBarChart(
                        buckets: overview.buckets,
                        metric: _metric,
                        selectedKey: selectedBucket.key,
                        onSelectBucket: (bucket) {
                          setState(() => _selectedBucketKey = bucket.key);
                        },
                      ),
                      const Divider(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedBucket.fullLabel,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selectedBucket.ticketCount} phiếu • ${selectedBucket.bagCount} bao',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  AppFormatters.formatCurrency(
                                    selectedBucket.revenue,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryDark,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.formatWeight(
                                    selectedBucket.netWeight,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cơ cấu theo mặt hàng',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (overview.itemBreakdowns.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Chưa có dữ liệu trong khoảng thời gian này.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      else
                        for (final item in overview.itemBreakdowns)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.itemName} (${item.ticketCount} phiếu)',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.formatCurrency(
                                        item.revenue,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: item.revenueShare.clamp(
                                            0.0,
                                            1.0,
                                          ),
                                          minHeight: 7,
                                          backgroundColor: const Color(
                                            0xFFE2E8F0,
                                          ),
                                          valueColor:
                                              const AlwaysStoppedAnimation(
                                                AppTheme.primary,
                                              ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '${AppFormatters.formatWeightSmart(item.netWeight)} (${AppFormatters.formatPercent(item.revenueShare * 100)})',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _period == StatsPeriod.daily
                            ? 'Bảng tổng hợp từng ngày'
                            : 'Bảng tổng hợp từng tháng',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (activeBuckets.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Chưa có giao dịch phát sinh trong kỳ đã chọn.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      else
                        for (final bucket in activeBuckets)
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text(
                              bucket.fullLabel,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${bucket.ticketCount} phiếu • ${AppFormatters.formatWeight(bucket.netWeight)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            trailing: Text(
                              AppFormatters.formatCurrency(bucket.revenue),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            children: [
                              for (final ticket in bucket.tickets)
                                ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.only(
                                    left: 8,
                                    right: 4,
                                  ),
                                  title: Text(
                                    '${ticket.customerName} — ${ticket.itemName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${ticket.code} • ${AppFormatters.formatWeight(ticket.netWeight)}',
                                  ),
                                  trailing: Text(
                                    AppFormatters.formatCurrency(
                                      ticket.totalAmount,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => WeighingScreen(
                                          controller: widget.controller,
                                          ticketId: ticket.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: accentColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
