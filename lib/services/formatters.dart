import '../models/app_settings.dart';
import '../models/weighing_ticket.dart';

class AppFormatters {
  const AppFormatters._();

  static String formatInteger(int value) {
    final isNegative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }
    return isNegative ? '-$buffer' : buffer.toString();
  }

  static String formatCurrency(int amount, {bool withSymbol = true}) {
    final formatted = formatInteger(amount);
    return withSymbol ? '$formatted đ' : formatted;
  }

  static String formatCurrencyCompact(int amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      return '$sign${_trimDecimal(abs / 1000000000, 2)} tỷ';
    }
    if (abs >= 1000000) {
      return '$sign${_trimDecimal(abs / 1000000, 1)} tr';
    }
    if (abs >= 1000) {
      return '$sign${_trimDecimal(abs / 1000, 0)}k';
    }
    return '$sign$abs đ';
  }

  static String formatWeight(
    double kg, {
    int maxDecimals = 2,
    bool showUnit = true,
  }) {
    final text = _formatDecimal(kg, maxDecimals);
    return showUnit ? '$text kg' : text;
  }

  static String formatWeightSmart(double kg) {
    if (kg.abs() >= 1000) {
      return '${_formatDecimal(kg / 1000, 2)} tấn';
    }
    return formatWeight(kg);
  }

  static String formatWeightCompact(double kg) {
    if (kg.abs() >= 1000) {
      return '${_trimDecimal(kg / 1000, 1)}t';
    }
    return _trimDecimal(kg, 0);
  }

  static String formatPercent(double percent) {
    return '${_formatDecimal(percent, 2)}%';
  }

  static String formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  static String formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$h:$min';
  }

  static String formatDateTime(DateTime dt) {
    return '${formatDate(dt)} ${formatTime(dt)}';
  }

  static double? parseDouble(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  static int? parseCurrencyInput(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  static String numberToVietnameseWords(int amount) {
    if (amount == 0) return 'Không đồng';
    final isNegative = amount < 0;
    var n = amount.abs();

    const units = ['', 'nghìn', 'triệu', 'tỷ', 'nghìn tỷ'];
    final groups = <int>[];
    while (n > 0) {
      groups.add(n % 1000);
      n ~/= 1000;
    }

    final parts = <String>[];
    for (var i = groups.length - 1; i >= 0; i--) {
      final group = groups[i];
      if (group == 0) continue;
      final isHighest = i == groups.length - 1;
      final groupWords = _readThreeDigits(group, showZeroHundred: !isHighest);
      final unit = i < units.length ? units[i] : '';
      parts.add(unit.isEmpty ? groupWords : '$groupWords $unit');
    }

    var sentence = parts.join(' ').trim();
    if (isNegative) {
      sentence = 'âm $sentence';
    }
    if (sentence.isEmpty) return 'Không đồng';
    return '${sentence[0].toUpperCase()}${sentence.substring(1)} đồng';
  }

  static String buildPlainTextReceipt(
    WeighingTicket ticket,
    AppSettings settings,
  ) {
    final buf = StringBuffer();
    buf.writeln('=== ${settings.shopName.toUpperCase()} ===');
    if (settings.shopPhone.trim().isNotEmpty) {
      buf.writeln('SĐT: ${settings.shopPhone.trim()}');
    }
    if (settings.shopAddress.trim().isNotEmpty) {
      buf.writeln('Đ/C: ${settings.shopAddress.trim()}');
    }
    buf.writeln('--------------------------------');
    buf.writeln('PHIẾU CÂN HÀNG: ${ticket.code}');
    buf.writeln('Thời gian: ${formatDateTime(ticket.createdAt)}');
    buf.writeln('Khách hàng: ${ticket.customerName}');
    if (ticket.customerPhone.trim().isNotEmpty) {
      buf.writeln('SĐT khách: ${ticket.customerPhone.trim()}');
    }
    buf.writeln('Mặt hàng: ${ticket.itemName}');
    buf.writeln('--------------------------------');
    buf.writeln('BẢNG MÃ CÂN (${ticket.entryCount} mã / ${ticket.totalBags} bao):');

    final rows = ticket.entryRowsOfFive;
    for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
      final row = rows[rowIndex];
      final rowSum = row.fold(0.0, (s, e) => s + e.grossWeight);
      final values = row
          .map((e) => formatWeight(e.grossWeight, showUnit: false))
          .join(' | ');
      buf.writeln(
        'H${rowIndex + 1}: $values  = ${formatWeight(rowSum, showUnit: false)}',
      );
    }

    buf.writeln('--------------------------------');
    buf.writeln('Tổng thô:       ${formatWeight(ticket.totalGrossWeight)}');
    buf.writeln(
      'Trừ bì (${ticket.tareMode.shortLabel}): -${formatWeight(ticket.totalTareWeight)}',
    );
    if (ticket.impurityPercent > 0) {
      buf.writeln(
        'Tạp chất (${formatPercent(ticket.impurityPercent)}): -${formatWeight(ticket.impurityWeight)}',
      );
    }
    buf.writeln('THỰC TÍNH:      ${formatWeight(ticket.netWeight)}');
    buf.writeln('Đơn giá:        ${formatCurrency(ticket.unitPrice)}/kg');
    buf.writeln('THÀNH TIỀN:     ${formatCurrency(ticket.totalAmount)}');
    if (ticket.depositAmount > 0) {
      buf.writeln('Đã ứng/cọc:     ${formatCurrency(ticket.depositAmount)}');
      buf.writeln('CÒN THANH TOÁN: ${formatCurrency(ticket.remainingAmount)}');
    }
    buf.writeln('Bằng chữ: ${numberToVietnameseWords(ticket.totalAmount)}');
    if (ticket.note.trim().isNotEmpty) {
      buf.writeln('Ghi chú: ${ticket.note.trim()}');
    }
    return buf.toString().trim();
  }

  static String _readThreeDigits(int number, {required bool showZeroHundred}) {
    const digits = [
      'không',
      'một',
      'hai',
      'ba',
      'bốn',
      'năm',
      'sáu',
      'bảy',
      'tám',
      'chín',
    ];
    final hundred = number ~/ 100;
    final ten = (number % 100) ~/ 10;
    final unit = number % 10;

    final parts = <String>[];
    if (hundred > 0 || showZeroHundred) {
      parts.add('${digits[hundred]} trăm');
    }

    if (ten > 1) {
      parts.add('${digits[ten]} mươi');
      if (unit == 1) {
        parts.add('mốt');
      } else if (unit == 4) {
        parts.add('tư');
      } else if (unit == 5) {
        parts.add('lăm');
      } else if (unit > 0) {
        parts.add(digits[unit]);
      }
    } else if (ten == 1) {
      parts.add('mười');
      if (unit == 5) {
        parts.add('lăm');
      } else if (unit > 0) {
        parts.add(digits[unit]);
      }
    } else if (unit > 0) {
      if (parts.isNotEmpty) {
        parts.add('lẻ');
      }
      parts.add(digits[unit]);
    }

    return parts.join(' ');
  }

  static String _formatDecimal(double value, int maxDecimals) {
    final isNegative = value < 0;
    final abs = value.abs();
    final fixed = abs.toStringAsFixed(maxDecimals);
    final split = fixed.split('.');
    final intPart = formatInteger(int.parse(split[0]));
    if (split.length == 1) {
      return isNegative ? '-$intPart' : intPart;
    }
    final decPart = split[1].replaceFirst(RegExp(r'0+$'), '');
    final result = decPart.isEmpty ? intPart : '$intPart,$decPart';
    return isNegative ? '-$result' : result;
  }

  static String _trimDecimal(double value, int maxDecimals) {
    final fixed = value.toStringAsFixed(maxDecimals);
    if (!fixed.contains('.')) return fixed;
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
  }
}
