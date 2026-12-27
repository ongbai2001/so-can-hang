import 'package:material_ui/material_ui.dart';

import '../models/weighing_ticket.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class WeightKeypad extends StatefulWidget {
  const WeightKeypad({
    super.key,
    required this.tareMode,
    required this.quickDecimalMode,
    required this.onToggleQuickDecimal,
    required this.onSubmitEntry,
    required this.onUndo,
    required this.canUndo,
  });

  final TareMode tareMode;
  final bool quickDecimalMode;
  final ValueChanged<bool> onToggleQuickDecimal;
  final void Function(double grossWeight, double entryTare, int bagCount)
  onSubmitEntry;
  final VoidCallback onUndo;
  final bool canUndo;

  @override
  State<WeightKeypad> createState() => _WeightKeypadState();
}

class _WeightKeypadState extends State<WeightKeypad> {
  String _rawInput = '';
  double _entryTare = 0.0;
  int _bagCount = 1;

  double? get _parsedWeight {
    if (_rawInput.isEmpty) return null;
    if (widget.quickDecimalMode && !_rawInput.contains('.')) {
      final intVal = int.tryParse(_rawInput);
      if (intVal == null) return null;
      return intVal >= 100 ? intVal / 10.0 : intVal.toDouble();
    }
    return double.tryParse(_rawInput);
  }

  void _append(String char) {
    setState(() {
      if (char == '.') {
        if (_rawInput.contains('.')) return;
        _rawInput = _rawInput.isEmpty ? '0.' : '$_rawInput.';
        return;
      }
      if (_rawInput.length >= 7) return;
      if (_rawInput == '0' && char != '.') {
        _rawInput = char;
      } else {
        _rawInput = '$_rawInput$char';
      }
    });
  }

  void _backspace() {
    if (_rawInput.isEmpty) return;
    setState(() {
      _rawInput = _rawInput.substring(0, _rawInput.length - 1);
    });
  }

  void _clear() {
    setState(() {
      _rawInput = '';
    });
  }

  void _submit() {
    final value = _parsedWeight;
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập số kg lớn hơn 0'),
          duration: Duration(milliseconds: 1200),
        ),
      );
      return;
    }
    widget.onSubmitEntry(
      value,
      widget.tareMode == TareMode.perEntry ? _entryTare : 0.0,
      _bagCount,
    );
    setState(() {
      _rawInput = '';
    });
  }

  Future<void> _editEntryTareDialog() async {
    final controller = TextEditingController(
      text: _entryTare > 0
          ? AppFormatters.formatWeight(_entryTare, showUnit: false)
          : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bì riêng cho mã cân'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Khối lượng bì (kg)',
                hintText: 'VD: 2.2',
                suffixText: 'kg',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [0.0, 0.5, 1.0, 1.5, 2.0, 2.2, 2.5].map((preset) {
                return ActionChip(
                  label: Text('${AppFormatters.formatWeight(preset, showUnit: false)} kg'),
                  onPressed: () {
                    Navigator.of(context).pop(preset);
                  },
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = AppFormatters.parseDouble(controller.text) ?? 0.0;
              Navigator.of(context).pop(parsed < 0 ? 0.0 : parsed);
            },
            child: const Text('Áp dụng'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() => _entryTare = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewWeight = _parsedWeight;
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _rawInput.isNotEmpty
                              ? AppTheme.primary
                              : AppTheme.border,
                          width: _rawInput.isNotEmpty ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _rawInput.isEmpty
                                      ? 'Nhập số kg mã cân...'
                                      : '${_rawInput.replaceAll('.', ',')} kg',
                                  style: TextStyle(
                                    fontSize: _rawInput.isEmpty ? 14 : 21,
                                    fontWeight: FontWeight.w800,
                                    color: _rawInput.isEmpty
                                        ? AppTheme.textSecondary
                                        : AppTheme.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (widget.quickDecimalMode &&
                                    previewWeight != null &&
                                    !_rawInput.contains('.') &&
                                    _rawInput.length >= 3)
                                  Text(
                                    'Lưu thành: ${AppFormatters.formatWeight(previewWeight)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (widget.tareMode == TareMode.perEntry)
                            InkWell(
                              onTap: _editEntryTareDialog,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentSoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Bì: ${AppFormatters.formatWeight(_entryTare, showUnit: false)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent,
                                  ),
                                ),
                              ),
                            ),
                          if (widget.tareMode == TareMode.perBag)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _MiniStepperButton(
                                  icon: Icons.remove,
                                  onTap: _bagCount > 1
                                      ? () => setState(() => _bagCount -= 1)
                                      : null,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    '$_bagCount bao',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                _MiniStepperButton(
                                  icon: Icons.add,
                                  onTap: _bagCount < 20
                                      ? () => setState(() => _bagCount += 1)
                                      : null,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Nhập nhanh 3 số (VD: 525 = 52,5 kg)',
                    child: InkWell(
                      onTap: () =>
                          widget.onToggleQuickDecimal(!widget.quickDecimalMode),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: widget.quickDecimalMode
                              ? AppTheme.primarySoft
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: widget.quickDecimalMode
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Text(
                          ',x',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: widget.quickDecimalMode
                                ? AppTheme.primaryDark
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Hoàn tác mã vừa thêm',
                    child: IconButton.outlined(
                      onPressed: widget.canUndo ? widget.onUndo : null,
                      icon: const Icon(Icons.undo, size: 19),
                      style: IconButton.styleFrom(
                        padding: const EdgeInsets.all(10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        _buildNumberRow(['7', '8', '9']),
                        const SizedBox(height: 6),
                        _buildNumberRow(['4', '5', '6']),
                        const SizedBox(height: 6),
                        _buildNumberRow(['1', '2', '3']),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _KeypadKey(
                                label: 'C',
                                backgroundColor: const Color(0xFFFEE2E2),
                                textColor: AppTheme.danger,
                                onTap: _clear,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _KeypadKey(
                                label: '0',
                                onTap: () => _append('0'),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _KeypadKey(
                                label: '.',
                                onTap: () => _append('.'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        _KeypadKey(
                          icon: Icons.backspace_outlined,
                          height: 46,
                          backgroundColor: const Color(0xFFF1F5F9),
                          textColor: AppTheme.textPrimary,
                          onTap: _backspace,
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 150,
                          width: double.infinity,
                          child: FilledButton(
                            key: const Key('keypad_submit_button'),
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline, size: 24),
                                SizedBox(height: 4),
                                Text(
                                  'THÊM\nMÃ',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15,
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }

  Widget _buildNumberRow(List<String> digits) {
    return Row(
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _KeypadKey(
              label: digits[i],
              onTap: () => _append(digits[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({
    this.label,
    this.icon,
    required this.onTap,
    this.height = 46,
    this.backgroundColor = const Color(0xFFF8FAFC),
    this.textColor = AppTheme.textPrimary,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final double height;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppTheme.border),
            ),
            child: icon != null
                ? Icon(icon, size: 20, color: textColor)
                : Text(
                    label ?? '',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _MiniStepperButton extends StatelessWidget {
  const _MiniStepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: onTap == null ? const Color(0xFFE2E8F0) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.border),
        ),
        child: Icon(
          icon,
          size: 14,
          color: onTap == null ? Colors.grey : AppTheme.textPrimary,
        ),
      ),
    );
  }
}
