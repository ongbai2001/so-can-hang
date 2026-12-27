import 'package:material_ui/material_ui.dart';

import '../models/weighing_ticket.dart';
import '../models/weight_entry.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class WeightGrid extends StatelessWidget {
  const WeightGrid({
    super.key,
    required this.ticket,
    required this.onTapEntry,
  });

  final WeighingTicket ticket;
  final void Function(WeightEntry entry, int index) onTapEntry;

  @override
  Widget build(BuildContext context) {
    final rows = ticket.entryRowsOfFive;
    if (rows.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppTheme.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.scale_outlined,
                color: AppTheme.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Chưa có mã cân nào',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Nhập số kg bằng bàn phím bên dưới để ghi mã cân liên tiếp theo hàng 5 bao.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 30,
                  child: Text(
                    'H',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                for (var c = 1; c <= 5; c++)
                  Expanded(
                    child: Text(
                      'Mã $c',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                const SizedBox(
                  width: 58,
                  child: Text(
                    'Tổng',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (var rowIdx = 0; rowIdx < rows.length; rowIdx++)
            _buildRow(rows[rowIdx], rowIdx),
        ],
      ),
    );
  }

  Widget _buildRow(List<WeightEntry> row, int rowIdx) {
    final rowGross = row.fold(0.0, (sum, e) => sum + e.grossWeight);
    final isAlt = rowIdx.isOdd;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isAlt ? const Color(0xFFFAFCFC) : Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${rowIdx + 1}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          for (var col = 0; col < 5; col++)
            Expanded(
              child: col < row.length
                  ? _WeightCell(
                      entry: row[col],
                      globalIndex: rowIdx * 5 + col,
                      showPerEntryTare: ticket.tareMode == TareMode.perEntry,
                      onTap: () => onTapEntry(row[col], rowIdx * 5 + col),
                    )
                  : const SizedBox.shrink(),
            ),
          SizedBox(
            width: 58,
            child: Text(
              AppFormatters.formatWeight(rowGross, showUnit: false),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightCell extends StatelessWidget {
  const _WeightCell({
    required this.entry,
    required this.globalIndex,
    required this.showPerEntryTare,
    required this.onTap,
  });

  final WeightEntry entry;
  final int globalIndex;
  final bool showPerEntryTare;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppFormatters.formatWeight(entry.grossWeight, showUnit: false),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              if (showPerEntryTare && entry.tareWeight > 0)
                Text(
                  '-${AppFormatters.formatWeight(entry.tareWeight, showUnit: false)}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                  ),
                )
              else if (entry.bagCount > 1)
                Text(
                  '×${entry.bagCount}b',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
