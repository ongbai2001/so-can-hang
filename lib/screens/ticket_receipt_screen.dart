import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';
import '../models/weighing_ticket.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class TicketReceiptScreen extends StatelessWidget {
  const TicketReceiptScreen({
    super.key,
    required this.ticket,
    required this.settings,
  });

  final WeighingTicket ticket;
  final AppSettings settings;

  Future<void> _copyReceipt(BuildContext context) async {
    final text = AppFormatters.buildPlainTextReceipt(ticket, settings);
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép phiếu cân — có thể dán gửi Zalo/SMS ngay!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = ticket.entryRowsOfFive;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phiếu cân hàng'),
        actions: [
          TextButton.icon(
            onPressed: () => _copyReceipt(context),
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Sao chép'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D0F172A),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  settings.shopName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                    letterSpacing: 0.4,
                  ),
                ),
                if (settings.shopPhone.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'SĐT: ${settings.shopPhone.trim()}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                if (settings.shopAddress.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    settings.shopAddress.trim(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PHIẾU CÂN ${ticket.code}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      AppFormatters.formatDateTime(ticket.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MetaRow('Khách hàng', ticket.customerName),
                if (ticket.customerPhone.trim().isNotEmpty)
                  _MetaRow('Số điện thoại', ticket.customerPhone),
                _MetaRow('Mặt hàng', ticket.itemName),
                _MetaRow(
                  'Số lượng',
                  '${ticket.entryCount} mã cân (${ticket.totalBags} bao/rổ)',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                const Text(
                  'CHI TIẾT BẢNG CÂN (ĐƠN VỊ: KG)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Chưa có mã cân nào.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        for (var r = 0; r < rows.length; r++)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: r.isOdd
                                  ? const Color(0xFFF8FAFC)
                                  : Colors.white,
                              border: r == 0
                                  ? null
                                  : const Border(
                                      top: BorderSide(color: AppTheme.border),
                                    ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    'H${r + 1}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                for (var c = 0; c < 5; c++)
                                  Expanded(
                                    child: Text(
                                      c < rows[r].length
                                          ? AppFormatters.formatWeight(
                                              rows[r][c].grossWeight,
                                              showUnit: false,
                                            )
                                          : '',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                SizedBox(
                                  width: 56,
                                  child: Text(
                                    AppFormatters.formatWeight(
                                      rows[r].fold(
                                        0.0,
                                        (s, e) => s + e.grossWeight,
                                      ),
                                      showUnit: false,
                                    ),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryDark,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1),
                ),
                _TotalLine(
                  'Tổng khối lượng thô',
                  AppFormatters.formatWeight(ticket.totalGrossWeight),
                ),
                _TotalLine(
                  'Trừ bì (${ticket.tareMode.shortLabel})',
                  '-${AppFormatters.formatWeight(ticket.totalTareWeight)}',
                  valueColor: AppTheme.accent,
                ),
                if (ticket.impurityPercent > 0)
                  _TotalLine(
                    'Trừ tạp chất (${AppFormatters.formatPercent(ticket.impurityPercent)})',
                    '-${AppFormatters.formatWeight(ticket.impurityWeight)}',
                    valueColor: AppTheme.accent,
                  ),
                const SizedBox(height: 4),
                _TotalLine(
                  'Khối lượng thực tính',
                  AppFormatters.formatWeight(ticket.netWeight),
                  isEmphasis: true,
                  valueColor: AppTheme.primaryDark,
                ),
                _TotalLine(
                  'Đơn giá',
                  '${AppFormatters.formatCurrency(ticket.unitPrice)} / kg',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'THÀNH TIỀN',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(ticket.totalAmount),
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primaryDark,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bằng chữ: ${AppFormatters.numberToVietnameseWords(ticket.totalAmount)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      if (ticket.depositAmount > 0) ...[
                        const Divider(height: 16),
                        _TotalLine(
                          'Đã ứng / đặt cọc',
                          '-${AppFormatters.formatCurrency(ticket.depositAmount)}',
                        ),
                        _TotalLine(
                          'CÒN THANH TOÁN',
                          AppFormatters.formatCurrency(ticket.remainingAmount),
                          isEmphasis: true,
                          valueColor: AppTheme.danger,
                        ),
                      ],
                    ],
                  ),
                ),
                if (ticket.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Ghi chú: ${ticket.note.trim()}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _copyReceipt(context),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Sao chép phiếu cân (Gửi Zalo / SMS)'),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine(
    this.label,
    this.value, {
    this.isEmphasis = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isEmphasis;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isEmphasis ? 14 : 13,
              fontWeight: isEmphasis ? FontWeight.w800 : FontWeight.w500,
              color: isEmphasis ? AppTheme.textPrimary : AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isEmphasis ? 15.5 : 13.5,
              fontWeight: isEmphasis ? FontWeight.w800 : FontWeight.w700,
              color: valueColor ?? AppTheme.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
