import 'package:material_ui/material_ui.dart';

import '../models/weighing_ticket.dart';
import '../services/formatters.dart';
import '../state/ledger_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ticket_card.dart';
import 'ticket_receipt_screen.dart';
import 'weighing_screen.dart';

enum _LedgerDateFilter {
  all('Tất cả'),
  today('Hôm nay'),
  week('7 ngày'),
  month('Tháng này');

  const _LedgerDateFilter(this.label);
  final String label;
}

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key, required this.controller});

  final LedgerController controller;

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final TextEditingController _searchController = TextEditingController();
  _LedgerDateFilter _dateFilter = _LedgerDateFilter.all;
  TicketStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WeighingTicket> _filteredTickets(List<WeighingTicket> all) {
    final query = _searchController.text.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return all.where((ticket) {
      if (_statusFilter != null && ticket.status != _statusFilter) {
        return false;
      }

      final createdDay = DateTime(
        ticket.createdAt.year,
        ticket.createdAt.month,
        ticket.createdAt.day,
      );
      switch (_dateFilter) {
        case _LedgerDateFilter.all:
          break;
        case _LedgerDateFilter.today:
          if (createdDay != today) return false;
        case _LedgerDateFilter.week:
          if (createdDay.isBefore(today.subtract(const Duration(days: 6)))) {
            return false;
          }
        case _LedgerDateFilter.month:
          if (ticket.createdAt.year != now.year ||
              ticket.createdAt.month != now.month) {
            return false;
          }
      }

      if (query.isNotEmpty) {
        final haystack =
            '${ticket.customerName} ${ticket.itemName} ${ticket.code} ${ticket.customerPhone}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openCreateTicketSheet() async {
    final settings = widget.controller.settings;
    final customerCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final itemCtrl = TextEditingController(
      text: settings.quickItems.isNotEmpty ? settings.quickItems.first : '',
    );
    final priceCtrl = TextEditingController();
    final tareCtrl = TextEditingController(
      text: settings.defaultTarePerBag > 0
          ? AppFormatters.formatWeight(
              settings.defaultTarePerBag,
              showUnit: false,
            )
          : '',
    );
    final impurityCtrl = TextEditingController();
    var tareMode = settings.defaultTareMode;

    final created = await showModalBottomSheet<WeighingTicket>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final inset = MediaQuery.of(context).viewInsets.bottom;
        final maxHeight = MediaQuery.of(context).size.height * 0.9;
        return StatefulBuilder(
          builder: (context, setModalState) => SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, inset + 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Tạo phiếu cân mới',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, size: 20),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: customerCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Tên khách hàng / Chủ hàng',
                                hintText:
                                    'VD: Chú Ba Hùng (để trống = Khách lẻ)',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: itemCtrl,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                labelText: 'Mặt hàng cân',
                                prefixIcon: Icon(Icons.inventory_2_outlined),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: settings.quickItems.map((item) {
                                return ActionChip(
                                  label: Text(
                                    item,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () => itemCtrl.text = item,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: priceCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Đơn giá',
                                      hintText: '8500',
                                      suffixText: 'đ/kg',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: impurityCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      labelText: 'Tạp chất (%)',
                                      hintText: '0',
                                      suffixText: '%',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Kiểu trừ bì',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SegmentedButton<TareMode>(
                              segments: const [
                                ButtonSegment(
                                  value: TareMode.perBag,
                                  label: Text(
                                    'Theo bao',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                                ButtonSegment(
                                  value: TareMode.perEntry,
                                  label: Text(
                                    'Từng mã',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                                ButtonSegment(
                                  value: TareMode.fixed,
                                  label: Text(
                                    'Cố định',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                              selected: {tareMode},
                              onSelectionChanged: (selection) {
                                setModalState(() => tareMode = selection.first);
                              },
                            ),
                            if (tareMode != TareMode.perEntry) ...[
                              const SizedBox(height: 10),
                              TextField(
                                controller: tareCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: tareMode == TareMode.perBag
                                      ? 'Bì mỗi bao/rổ (kg)'
                                      : 'Tổng bì cố định (kg)',
                                  hintText: tareMode == TareMode.perBag
                                      ? '0.2'
                                      : '15',
                                  suffixText: 'kg',
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            TextField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'SĐT khách (tùy chọn)',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('confirm_create_ticket_btn'),
                        onPressed: () async {
                          final tareVal =
                              (AppFormatters.parseDouble(tareCtrl.text) ?? 0.0)
                                  .clamp(0.0, 100000.0);
                          final ticket = await widget.controller.createTicket(
                            customerName: customerCtrl.text,
                            customerPhone: phoneCtrl.text,
                            itemName: itemCtrl.text,
                            unitPrice:
                                AppFormatters.parseCurrencyInput(
                                  priceCtrl.text,
                                ) ??
                                0,
                            tareMode: tareMode,
                            tarePerBag: tareMode == TareMode.perBag
                                ? tareVal
                                : 0.0,
                            fixedTare: tareMode == TareMode.fixed
                                ? tareVal
                                : 0.0,
                            impurityPercent:
                                (AppFormatters.parseDouble(impurityCtrl.text) ??
                                        0.0)
                                    .clamp(0.0, 100.0),
                          );
                          if (context.mounted) {
                            Navigator.of(context).pop(ticket);
                          }
                        },
                        icon: const Icon(Icons.scale_outlined),
                        label: const Text('Bắt đầu cân ngay'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    customerCtrl.dispose();
    phoneCtrl.dispose();
    itemCtrl.dispose();
    priceCtrl.dispose();
    tareCtrl.dispose();
    impurityCtrl.dispose();

    if (created != null && mounted) {
      await _openWeighingScreen(created.id);
    }
  }

  Future<void> _openWeighingScreen(String ticketId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WeighingScreen(
          controller: widget.controller,
          ticketId: ticketId,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(WeighingTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa phiếu cân?'),
        content: Text(
          'Xóa phiếu ${ticket.code} của "${ticket.customerName}" (${AppFormatters.formatCurrency(ticket.totalAmount)})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.deleteTicket(ticket.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allTickets = widget.controller.tickets;
        final filtered = _filteredTickets(allTickets);
        final now = DateTime.now();
        final todayTickets = allTickets.where((t) {
          return t.createdAt.year == now.year &&
              t.createdAt.month == now.month &&
              t.createdAt.day == now.day;
        }).toList();
        final todayRevenue = todayTickets.fold(
          0,
          (sum, t) => sum + t.totalAmount,
        );
        final todayWeight = todayTickets.fold(
          0.0,
          (sum, t) => sum + t.netWeight,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.controller.settings.shopName),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${allTickets.length} phiếu',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('new_ticket_fab'),
            onPressed: _openCreateTicketSheet,
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text(
              'Phiếu cân mới',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                  child: Column(
                    children: [
                      _TodayBanner(
                        ticketCount: todayTickets.length,
                        totalWeight: todayWeight,
                        totalRevenue: todayRevenue,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Tìm theo khách hàng, mặt hàng, mã phiếu...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.clear, size: 18),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final filter in _LedgerDateFilter.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(filter.label),
                                  selected: _dateFilter == filter,
                                  onSelected: (_) =>
                                      setState(() => _dateFilter = filter),
                                ),
                              ),
                            const VerticalDivider(width: 14),
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: const Text('Đang cân'),
                                selected: _statusFilter == TicketStatus.draft,
                                onSelected: (sel) => setState(
                                  () => _statusFilter =
                                      sel ? TicketStatus.draft : null,
                                ),
                              ),
                            ),
                            FilterChip(
                              label: const Text('Đã chốt'),
                              selected: _statusFilter == TicketStatus.completed,
                              onSelected: (sel) => setState(
                                () => _statusFilter =
                                    sel ? TicketStatus.completed : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.book_outlined,
                            size: 46,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Chưa có phiếu cân phù hợp',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Nhấn "Phiếu cân mới" bên dưới để bắt đầu ghi sổ cân hàng.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final ticket = filtered[index];
                      return TicketCard(
                        ticket: ticket,
                        onTap: () => _openWeighingScreen(ticket.id),
                        onViewReceipt: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TicketReceiptScreen(
                                ticket: ticket,
                                settings: widget.controller.settings,
                              ),
                            ),
                          );
                        },
                        onDuplicate: () async {
                          final copy = await widget.controller.duplicateTicket(
                            ticket.id,
                          );
                          if (copy != null && mounted) {
                            await _openWeighingScreen(copy.id);
                          }
                        },
                        onDelete: () => _confirmDelete(ticket),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TodayBanner extends StatelessWidget {
  const _TodayBanner({
    required this.ticketCount,
    required this.totalWeight,
    required this.totalRevenue,
  });

  final int ticketCount;
  final double totalWeight;
  final int totalRevenue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.today, size: 16, color: Color(0xFFCCFBF1)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Hôm nay (${AppFormatters.formatDate(DateTime.now())})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFCCFBF1),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$ticketCount phiếu',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sản lượng thực tính',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFCCFBF1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppFormatters.formatWeightSmart(totalWeight),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Tổng tiền hàng',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFCCFBF1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppFormatters.formatCurrency(totalRevenue),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
