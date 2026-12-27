import 'package:material_ui/material_ui.dart';

import '../models/weighing_ticket.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class TareImpurityResult {
  const TareImpurityResult({
    required this.tareMode,
    required this.tarePerBag,
    required this.fixedTare,
    required this.impurityPercent,
  });

  final TareMode tareMode;
  final double tarePerBag;
  final double fixedTare;
  final double impurityPercent;
}

Future<TareImpurityResult?> showTareImpuritySheet(
  BuildContext context, {
  required WeighingTicket ticket,
}) {
  return showModalBottomSheet<TareImpurityResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _TareImpuritySheet(ticket: ticket),
  );
}

class _TareImpuritySheet extends StatefulWidget {
  const _TareImpuritySheet({required this.ticket});

  final WeighingTicket ticket;

  @override
  State<_TareImpuritySheet> createState() => _TareImpuritySheetState();
}

class _TareImpuritySheetState extends State<_TareImpuritySheet> {
  late TareMode _tareMode;
  late TextEditingController _tarePerBagController;
  late TextEditingController _fixedTareController;
  late TextEditingController _impurityController;

  @override
  void initState() {
    super.initState();
    _tareMode = widget.ticket.tareMode;
    _tarePerBagController = TextEditingController(
      text: widget.ticket.tarePerBag > 0
          ? AppFormatters.formatWeight(widget.ticket.tarePerBag, showUnit: false)
          : '',
    );
    _fixedTareController = TextEditingController(
      text: widget.ticket.fixedTare > 0
          ? AppFormatters.formatWeight(widget.ticket.fixedTare, showUnit: false)
          : '',
    );
    _impurityController = TextEditingController(
      text: widget.ticket.impurityPercent > 0
          ? AppFormatters.formatWeight(
              widget.ticket.impurityPercent,
              showUnit: false,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _tarePerBagController.dispose();
    _fixedTareController.dispose();
    _impurityController.dispose();
    super.dispose();
  }

  WeighingTicket get _previewTicket {
    final tarePerBag =
        (AppFormatters.parseDouble(_tarePerBagController.text) ?? 0.0).clamp(
          0.0,
          100000.0,
        );
    final fixedTare =
        (AppFormatters.parseDouble(_fixedTareController.text) ?? 0.0).clamp(
          0.0,
          1000000.0,
        );
    final impurity =
        (AppFormatters.parseDouble(_impurityController.text) ?? 0.0).clamp(
          0.0,
          100.0,
        );
    return widget.ticket.copyWith(
      tareMode: _tareMode,
      tarePerBag: tarePerBag,
      fixedTare: fixedTare,
      impurityPercent: impurity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewTicket;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
      child: SingleChildScrollView(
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
            const SizedBox(height: 14),
            const Text(
              'Trừ bì & Tạp chất (%)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Chế độ trừ bì',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<TareMode>(
              segments: const [
                ButtonSegment(
                  value: TareMode.perBag,
                  label: Text('Theo bao', style: TextStyle(fontSize: 12)),
                ),
                ButtonSegment(
                  value: TareMode.perEntry,
                  label: Text('Từng mã', style: TextStyle(fontSize: 12)),
                ),
                ButtonSegment(
                  value: TareMode.fixed,
                  label: Text('Cố định', style: TextStyle(fontSize: 12)),
                ),
              ],
              selected: {_tareMode},
              onSelectionChanged: (set) {
                setState(() => _tareMode = set.first);
              },
            ),
            const SizedBox(height: 6),
            Text(
              _tareMode.description,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (_tareMode == TareMode.perBag) ...[
              TextField(
                controller: _tarePerBagController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Khối lượng bì mỗi bao/rổ (kg)',
                  hintText: 'VD: 0.2',
                  suffixText: 'kg/bao',
                  helperText:
                      'Hiện có ${widget.ticket.totalBags} bao → trừ ${AppFormatters.formatWeight(preview.totalTareWeight)}',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [0.0, 0.2, 0.3, 0.5, 1.0, 1.5, 2.0].map((preset) {
                  return ActionChip(
                    label: Text(
                      '${AppFormatters.formatWeight(preset, showUnit: false)} kg',
                    ),
                    onPressed: () {
                      setState(() {
                        _tarePerBagController.text = AppFormatters.formatWeight(
                          preset,
                          showUnit: false,
                        );
                      });
                    },
                  );
                }).toList(),
              ),
            ] else if (_tareMode == TareMode.fixed) ...[
              TextField(
                controller: _fixedTareController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Tổng kg bì trừ cố định cho cả phiếu',
                  hintText: 'VD: 15.5',
                  suffixText: 'kg',
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Bạn có thể nhập bì ngay trên bàn phím hoặc chạm vào từng mã cân trong bảng để sửa bì riêng. Hiện tổng bì các mã: ${AppFormatters.formatWeight(preview.totalTareWeight)}.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _impurityController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Trừ tạp chất / ẩm độ (%)',
                hintText: 'VD: 2.5',
                suffixText: '%',
                helperText:
                    'Tính trên khối lượng sau khi trừ bì (-${AppFormatters.formatWeight(preview.impurityWeight)})',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [0.0, 1.0, 1.5, 2.0, 2.5, 3.0, 5.0].map((pct) {
                return ActionChip(
                  label: Text(AppFormatters.formatPercent(pct)),
                  onPressed: () {
                    setState(() {
                      _impurityController.text = AppFormatters.formatWeight(
                        pct,
                        showUnit: false,
                      );
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF99F6E4)),
              ),
              child: Column(
                children: [
                  _PreviewLine(
                    'Tổng thô',
                    AppFormatters.formatWeight(preview.totalGrossWeight),
                  ),
                  _PreviewLine(
                    'Trừ bì (${preview.tareMode.shortLabel})',
                    '-${AppFormatters.formatWeight(preview.totalTareWeight)}',
                    valueColor: AppTheme.accent,
                  ),
                  _PreviewLine(
                    'Trừ tạp chất (${AppFormatters.formatPercent(preview.clampedImpurityPercent)})',
                    '-${AppFormatters.formatWeight(preview.impurityWeight)}',
                    valueColor: AppTheme.accent,
                  ),
                  const Divider(height: 14),
                  _PreviewLine(
                    'Trọng lượng thực tính',
                    AppFormatters.formatWeight(preview.netWeight),
                    isBold: true,
                    valueColor: AppTheme.primaryDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    TareImpurityResult(
                      tareMode: _tareMode,
                      tarePerBag:
                          (AppFormatters.parseDouble(
                                    _tarePerBagController.text,
                                  ) ??
                                  0.0)
                              .clamp(0.0, 100000.0),
                      fixedTare:
                          (AppFormatters.parseDouble(
                                    _fixedTareController.text,
                                  ) ??
                                  0.0)
                              .clamp(0.0, 1000000.0),
                      impurityPercent:
                          (AppFormatters.parseDouble(
                                    _impurityController.text,
                                  ) ??
                                  0.0)
                              .clamp(0.0, 100.0),
                    ),
                  );
                },
                child: const Text('Lưu cấu hình trừ bì & tạp chất'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  const _PreviewLine(
    this.label,
    this.value, {
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
              color: valueColor ?? AppTheme.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
