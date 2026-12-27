import 'package:material_ui/material_ui.dart';

import '../models/weighing_ticket.dart';
import '../models/weight_entry.dart';
import '../services/formatters.dart';
import '../state/ledger_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/tare_impurity_sheet.dart';
import '../widgets/weight_grid.dart';
import '../widgets/weight_keypad.dart';
import 'ticket_receipt_screen.dart';

class WeighingScreen extends StatefulWidget {
  const WeighingScreen({
    super.key,
    required this.controller,
    required this.ticketId,
  });

  final LedgerController controller;
  final String ticketId;

  @override
  State<WeighingScreen> createState() => _WeighingScreenState();
}

class _WeighingScreenState extends State<WeighingScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showKeypad = true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openTareImpuritySheet(WeighingTicket ticket) async {
    final result = await showTareImpuritySheet(context, ticket: ticket);
    if (result == null) return;
    await widget.controller.updateTicket(
      ticket.copyWith(
        tareMode: result.tareMode,
        tarePerBag: result.tarePerBag,
        fixedTare: result.fixedTare,
        impurityPercent: result.impurityPercent,
      ),
    );
  }

  Future<void> _editPriceAndDepositDialog(WeighingTicket ticket) async {
    final priceCtrl = TextEditingController(
      text: ticket.unitPrice > 0 ? '${ticket.unitPrice}' : '',
    );
    final depositCtrl = TextEditingController(
      text: ticket.depositAmount > 0 ? '${ticket.depositAmount}' : '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đơn giá & Tiền đặt cọc'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Đơn giá (VNĐ / kg)',
                hintText: 'VD: 8500',
                suffixText: 'đ/kg',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: depositCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tiền đã ứng / đặt cọc (VNĐ)',
                hintText: 'VD: 1000000',
                suffixText: 'đ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final nextPrice = AppFormatters.parseCurrencyInput(priceCtrl.text) ?? 0;
      final nextDeposit =
          AppFormatters.parseCurrencyInput(depositCtrl.text) ?? 0;
      await widget.controller.updateTicket(
        ticket.copyWith(unitPrice: nextPrice, depositAmount: nextDeposit),
      );
    }
    priceCtrl.dispose();
    depositCtrl.dispose();
  }

  Future<void> _editTicketInfoSheet(WeighingTicket ticket) async {
    final customerCtrl = TextEditingController(text: ticket.customerName);
    final phoneCtrl = TextEditingController(text: ticket.customerPhone);
    final itemCtrl = TextEditingController(text: ticket.itemName);
    final noteCtrl = TextEditingController(text: ticket.note);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final inset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, inset + 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thông tin phiếu cân',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: customerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Khách hàng / Chủ hàng',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại (tùy chọn)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: itemCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Mặt hàng',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.controller.settings.quickItems.map((item) {
                    return ActionChip(
                      label: Text(item),
                      onPressed: () => itemCtrl.text = item,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Cập nhật thông tin'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (saved == true) {
      await widget.controller.updateTicket(
        ticket.copyWith(
          customerName: customerCtrl.text.trim().isEmpty
              ? 'Khách lẻ'
              : customerCtrl.text.trim(),
          customerPhone: phoneCtrl.text.trim(),
          itemName: itemCtrl.text.trim().isEmpty
              ? 'Hàng hóa'
              : itemCtrl.text.trim(),
          note: noteCtrl.text.trim(),
        ),
      );
    }
    customerCtrl.dispose();
    phoneCtrl.dispose();
    itemCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _editEntrySheet(
    WeighingTicket ticket,
    WeightEntry entry,
    int index,
  ) async {
    final grossCtrl = TextEditingController(
      text: AppFormatters.formatWeight(entry.grossWeight, showUnit: false),
    );
    final tareCtrl = TextEditingController(
      text: entry.tareWeight > 0
          ? AppFormatters.formatWeight(entry.tareWeight, showUnit: false)
          : '',
    );
    var bags = entry.bagCount;

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final inset = MediaQuery.of(context).viewInsets.bottom;
        return StatefulBuilder(
          builder: (context, setModalState) => Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, inset + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sửa mã cân #${index + 1}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: grossCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Khối lượng thô (kg)',
                    suffixText: 'kg',
                  ),
                ),
                const SizedBox(height: 10),
                if (ticket.tareMode == TareMode.perEntry) ...[
                  TextField(
                    controller: tareCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Khối lượng bì riêng của mã này (kg)',
                      suffixText: 'kg',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    const Text(
                      'Số bao/rổ trong lần cân này:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    IconButton.outlined(
                      onPressed: bags > 1
                          ? () => setModalState(() => bags -= 1)
                          : null,
                      icon: const Icon(Icons.remove, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '$bags',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: bags < 50
                          ? () => setModalState(() => bags += 1)
                          : null,
                      icon: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pop('delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: const BorderSide(color: AppTheme.danger),
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Xóa mã'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop('save'),
                        child: const Text('Lưu thay đổi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == 'delete') {
      await widget.controller.removeWeightEntry(ticket.id, entry.id);
    } else if (action == 'save') {
      final parsedGross = AppFormatters.parseDouble(grossCtrl.text);
      if (parsedGross != null && parsedGross > 0) {
        final parsedTare =
            (AppFormatters.parseDouble(tareCtrl.text) ?? 0.0).clamp(
              0.0,
              100000.0,
            );
        await widget.controller.updateWeightEntry(
          ticket.id,
          entry.copyWith(
            grossWeight: parsedGross,
            tareWeight: parsedTare,
            bagCount: bags,
          ),
        );
      }
    }
    grossCtrl.dispose();
    tareCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ticket = widget.controller.getById(widget.ticketId);
        if (ticket == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Phiếu cân')),
            body: const Center(child: Text('Không tìm thấy phiếu cân.')),
          );
        }

        final isCompleted = ticket.status == TicketStatus.completed;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: InkWell(
              onTap: () => _editTicketInfoSheet(ticket),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          ticket.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ],
                  ),
                  Text(
                    '${ticket.itemName} • ${ticket.code}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: _showKeypad ? 'Ẩn bàn phím cân' : 'Hiện bàn phím cân',
                onPressed: () => setState(() => _showKeypad = !_showKeypad),
                icon: Icon(
                  _showKeypad ? Icons.keyboard_hide_outlined : Icons.dialpad,
                ),
              ),
              IconButton(
                tooltip: 'Xem & xuất phiếu cân',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TicketReceiptScreen(
                        ticket: ticket,
                        settings: widget.controller.settings,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long_outlined),
              ),
            ],
          ),
          body: Column(
            children: [
              _SummaryHeader(
                ticket: ticket,
                onTapTareImpurity: () => _openTareImpuritySheet(ticket),
                onTapPrice: () => _editPriceAndDepositDialog(ticket),
                onToggleStatus: () async {
                  final nextStatus = isCompleted
                      ? TicketStatus.draft
                      : TicketStatus.completed;
                  await widget.controller.updateTicket(
                    ticket.copyWith(status: nextStatus),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        nextStatus == TicketStatus.completed
                            ? 'Đã chốt phiếu cân ${ticket.code}'
                            : 'Đã mở lại phiếu để cân tiếp',
                      ),
                      duration: const Duration(milliseconds: 1400),
                    ),
                  );
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    children: [
                      WeightGrid(
                        ticket: ticket,
                        onTapEntry: (entry, idx) =>
                            _editEntrySheet(ticket, entry, idx),
                      ),
                      if (ticket.depositAmount > 0)
                        Container(
                          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Đã ứng: ${AppFormatters.formatCurrency(ticket.depositAmount)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Còn lại: ${AppFormatters.formatCurrency(ticket.remainingAmount)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_showKeypad)
                WeightKeypad(
                  tareMode: ticket.tareMode,
                  quickDecimalMode: widget.controller.settings.quickDecimalMode,
                  onToggleQuickDecimal: (enabled) {
                    widget.controller.updateSettings(
                      widget.controller.settings.copyWith(
                        quickDecimalMode: enabled,
                      ),
                    );
                  },
                  onSubmitEntry: (gross, entryTare, bags) async {
                    await widget.controller.addWeightEntry(
                      ticket.id,
                      grossWeight: gross,
                      tareWeight: entryTare,
                      bagCount: bags,
                    );
                    _scrollToBottom();
                  },
                  onUndo: () => widget.controller.undoLastEntry(ticket.id),
                  canUndo: ticket.entries.isNotEmpty,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.ticket,
    required this.onTapTareImpurity,
    required this.onTapPrice,
    required this.onToggleStatus,
  });

  final WeighingTicket ticket;
  final VoidCallback onTapTareImpurity;
  final VoidCallback onTapPrice;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final isCompleted = ticket.status == TicketStatus.completed;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THỰC TÍNH (${ticket.totalBags} bao • ${ticket.entryCount} mã)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFCCFBF1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppFormatters.formatWeight(ticket.netWeight),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: onTapPrice,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${AppFormatters.formatCurrency(ticket.unitPrice)}/kg',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFEF3C7),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.edit,
                              size: 12,
                              color: Color(0xFFFEF3C7),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppFormatters.formatCurrency(ticket.totalAmount),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _HeaderChip(
                label:
                    'Thô: ${AppFormatters.formatWeight(ticket.totalGrossWeight, showUnit: false)}',
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _HeaderChip(
                  label:
                      'Bì: -${AppFormatters.formatWeight(ticket.totalTareWeight, showUnit: false)} • TC: ${AppFormatters.formatPercent(ticket.impurityPercent)}',
                  icon: Icons.tune,
                  onTap: onTapTareImpurity,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onToggleStatus,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isCompleted ? const Color(0xFFDCFCE7) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCompleted
                            ? Icons.check_circle
                            : Icons.task_alt_outlined,
                        size: 14,
                        color: isCompleted
                            ? AppTheme.success
                            : AppTheme.primaryDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isCompleted ? 'Đã chốt' : 'Chốt phiếu',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isCompleted
                              ? AppTheme.success
                              : AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label, this.icon, this.onTap});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: child,
    );
  }
}
