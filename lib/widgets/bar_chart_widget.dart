import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/statistics_summary.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class StatsBarChart extends StatelessWidget {
  const StatsBarChart({
    super.key,
    required this.buckets,
    required this.metric,
    required this.selectedKey,
    required this.onSelectBucket,
  });

  final List<StatsBucket> buckets;
  final StatsMetric metric;
  final String? selectedKey;
  final ValueChanged<StatsBucket> onSelectBucket;

  @override
  Widget build(BuildContext context) {
    final maxValue = buckets.fold<double>(
      0.0,
      (prev, b) => math.max(prev, b.valueFor(metric)),
    );

    if (buckets.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('Chưa có dữ liệu biểu đồ.')),
      );
    }

    final barColor = metric == StatsMetric.revenue
        ? AppTheme.primary
        : AppTheme.accent;

    return SizedBox(
      height: 210,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minSlotWidth = buckets.length > 12 ? 42.0 : 48.0;
          final totalWidth = math.max(
            constraints.maxWidth,
            buckets.length * minSlotWidth,
          );
          final slotWidth = totalWidth / buckets.length;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: buckets.length > 12,
            child: SizedBox(
              width: totalWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final bucket in buckets)
                    _BarSlot(
                      bucket: bucket,
                      metric: metric,
                      maxValue: maxValue,
                      width: slotWidth,
                      barColor: barColor,
                      isSelected: bucket.key == selectedKey,
                      onTap: () => onSelectBucket(bucket),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BarSlot extends StatelessWidget {
  const _BarSlot({
    required this.bucket,
    required this.metric,
    required this.maxValue,
    required this.width,
    required this.barColor,
    required this.isSelected,
    required this.onTap,
  });

  final StatsBucket bucket;
  final StatsMetric metric;
  final double maxValue;
  final double width;
  final Color barColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = bucket.valueFor(metric);
    final ratio = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
    const maxBarHeight = 132.0;
    final barHeight = value > 0 ? math.max(8.0, maxBarHeight * ratio) : 4.0;
    final compactLabel = value <= 0
        ? ''
        : metric == StatsMetric.revenue
            ? AppFormatters.formatCurrencyCompact(bucket.revenue)
            : AppFormatters.formatWeightCompact(bucket.netWeight);

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 18,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    compactLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isSelected
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: math.min(28, width - 12),
                height: barHeight,
                decoration: BoxDecoration(
                  color: value <= 0
                      ? const Color(0xFFE2E8F0)
                      : isSelected
                          ? barColor
                          : barColor.withValues(alpha: 0.55),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(7),
                    bottom: Radius.circular(3),
                  ),
                  border: isSelected
                      ? Border.all(color: AppTheme.textPrimary, width: 1.4)
                      : null,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                bucket.shortLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
