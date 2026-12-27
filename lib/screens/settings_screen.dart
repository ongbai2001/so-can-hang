import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/weighing_ticket.dart';
import '../services/formatters.dart';
import '../state/ledger_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final LedgerController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _shopNameCtrl;
  late TextEditingController _shopPhoneCtrl;
  late TextEditingController _shopAddressCtrl;
  late TextEditingController _defaultTareCtrl;
  final TextEditingController _newItemCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _shopNameCtrl = TextEditingController(text: s.shopName);
    _shopPhoneCtrl = TextEditingController(text: s.shopPhone);
    _shopAddressCtrl = TextEditingController(text: s.shopAddress);
    _defaultTareCtrl = TextEditingController(
      text: AppFormatters.formatWeight(s.defaultTarePerBag, showUnit: false),
    );
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _shopPhoneCtrl.dispose();
    _shopAddressCtrl.dispose();
    _defaultTareCtrl.dispose();
    _newItemCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveShopInfo() async {
    final tare =
        (AppFormatters.parseDouble(_defaultTareCtrl.text) ?? 0.0).clamp(
          0.0,
          1000.0,
        );
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(
        shopName: _shopNameCtrl.text.trim().isEmpty
            ? 'Sổ Cân Hàng'
            : _shopNameCtrl.text.trim(),
        shopPhone: _shopPhoneCtrl.text.trim(),
        shopAddress: _shopAddressCtrl.text.trim(),
        defaultTarePerBag: tare,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu cài đặt cửa hàng & cân mặc định')),
    );
  }

  Future<void> _copyBackup() async {
    final json = widget.controller.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép dữ liệu sao lưu JSON vào bộ nhớ tạm'),
      ),
    );
  }

  Future<void> _restoreBackupDialog() async {
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khôi phục dữ liệu từ JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Dán nội dung bản sao lưu JSON vào đây...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Khôi phục'),
          ),
        ],
      ),
    );
    if (confirmed == true && ctrl.text.trim().isNotEmpty) {
      try {
        final count = await widget.controller.importBackupJson(ctrl.text);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã khôi phục thành công $count phiếu cân!')),
        );
      } catch (err) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            content: Text('Lỗi khôi phục: $err'),
          ),
        );
      }
    }
    ctrl.dispose();
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa toàn bộ sổ cân?'),
        content: const Text(
          'Hành động này sẽ xóa tất cả phiếu cân hiện có trên máy. Hãy sao lưu JSON trước nếu cần.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Xóa hết'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearAllTickets();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã xóa toàn bộ phiếu cân')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final settings = widget.controller.settings;

        return Scaffold(
          appBar: AppBar(title: const Text('Cài đặt sổ cân')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin cửa hàng / vựa (in trên phiếu)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _shopNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tên vựa / cửa hàng',
                          prefixIcon: Icon(Icons.storefront_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _shopPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _shopAddressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Mặc định khi tạo phiếu mới',
                        style: TextStyle(
                          fontSize: 13.5,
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
                        selected: {settings.defaultTareMode},
                        onSelectionChanged: (sel) {
                          widget.controller.updateSettings(
                            settings.copyWith(defaultTareMode: sel.first),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _defaultTareCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Bì mặc định mỗi bao (kg)',
                          suffixText: 'kg/bao',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Chế độ nhập nhanh 3 số (525 → 52,5 kg)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Tự thêm dấu phẩy thập phân khi gõ số có 3 chữ số trở lên.',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: settings.quickDecimalMode,
                        onChanged: (v) {
                          widget.controller.updateSettings(
                            settings.copyWith(quickDecimalMode: v),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saveShopInfo,
                          child: const Text('Lưu cài đặt'),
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
                        'Mặt hàng chọn nhanh',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: settings.quickItems.map((item) {
                          return InputChip(
                            label: Text(item),
                            onDeleted: settings.quickItems.length > 1
                                ? () {
                                    final next = List<String>.from(
                                      settings.quickItems,
                                    )..remove(item);
                                    widget.controller.updateSettings(
                                      settings.copyWith(quickItems: next),
                                    );
                                  }
                                : null,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newItemCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Thêm mặt hàng mới (VD: Tôm sú)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () {
                              final text = _newItemCtrl.text.trim();
                              if (text.isEmpty ||
                                  settings.quickItems.contains(text)) {
                                return;
                              }
                              widget.controller.updateSettings(
                                settings.copyWith(
                                  quickItems: [...settings.quickItems, text],
                                ),
                              );
                              _newItemCtrl.clear();
                            },
                            child: const Text('Thêm'),
                          ),
                        ],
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
                        'Sao lưu & Dữ liệu',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _copyBackup,
                              icon: const Icon(Icons.backup_outlined, size: 18),
                              label: const Text('Sao lưu JSON'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _restoreBackupDialog,
                              icon: const Icon(Icons.restore_outlined, size: 18),
                              label: const Text('Khôi phục'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await widget.controller.loadSampleData();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Đã nạp thêm dữ liệu mẫu'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.dataset_outlined, size: 18),
                              label: const Text('Nạp dữ liệu mẫu'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _confirmClearAll,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.danger,
                                side: const BorderSide(color: AppTheme.danger),
                              ),
                              icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                              label: const Text('Xóa hết sổ'),
                            ),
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
