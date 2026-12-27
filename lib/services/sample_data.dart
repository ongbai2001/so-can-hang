import '../models/weighing_ticket.dart';
import '../models/weight_entry.dart';

class SampleDataGenerator {
  const SampleDataGenerator._();

  static List<WeighingTicket> generate({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();

    WeightEntry entry(
      String prefix,
      int index,
      double gross, {
      double tare = 0,
      int bags = 1,
      required DateTime time,
    }) {
      return WeightEntry(
        id: '${prefix}_e$index',
        grossWeight: gross,
        tareWeight: tare,
        bagCount: bags,
        recordedAt: time.add(Duration(minutes: index)),
      );
    }

    DateTime daysAgo(int days, int hour, int minute) {
      final d = now.subtract(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    DateTime monthsAgo(int months, int day, int hour) {
      var year = now.year;
      var month = now.month - months;
      while (month <= 0) {
        month += 12;
        year -= 1;
      }
      final safeDay = day.clamp(1, 28);
      return DateTime(year, month, safeDay, hour, 15);
    }

    final t1Time = daysAgo(0, 8, 15);
    final t2Time = daysAgo(0, 10, 40);
    final t3Time = daysAgo(1, 15, 20);
    final t4Time = daysAgo(2, 9, 10);
    final t5Time = daysAgo(4, 14, 0);
    final t6Time = daysAgo(6, 11, 30);
    final t7Time = monthsAgo(1, 18, 10);
    final t8Time = monthsAgo(2, 12, 9);

    return [
      WeighingTicket(
        id: 'sample_1',
        code: _codeFor(t1Time, 1),
        customerName: 'Chú Ba Hùng',
        customerPhone: '0912 345 678',
        itemName: 'Lúa OM18',
        unitPrice: 8400,
        tareMode: TareMode.perBag,
        tarePerBag: 0.2,
        impurityPercent: 1.5,
        depositAmount: 1000000,
        note: 'Lúa khô đẹp, cân tại ruộng khu B',
        status: TicketStatus.completed,
        createdAt: t1Time,
        updatedAt: t1Time.add(const Duration(minutes: 20)),
        entries: [
          entry('s1', 1, 52.4, time: t1Time),
          entry('s1', 2, 51.8, time: t1Time),
          entry('s1', 3, 53.0, time: t1Time),
          entry('s1', 4, 50.6, time: t1Time),
          entry('s1', 5, 52.2, time: t1Time),
          entry('s1', 6, 49.9, time: t1Time),
          entry('s1', 7, 51.5, time: t1Time),
          entry('s1', 8, 52.7, time: t1Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_2',
        code: _codeFor(t2Time, 2),
        customerName: 'Chị Lan Thương Lái',
        customerPhone: '0987 654 321',
        itemName: 'Sầu riêng Ri6',
        unitPrice: 72000,
        tareMode: TareMode.perEntry,
        impurityPercent: 0.0,
        note: 'Hàng loại 1, cân từng sọt nhựa trừ bì riêng',
        status: TicketStatus.draft,
        createdAt: t2Time,
        updatedAt: t2Time.add(const Duration(minutes: 12)),
        entries: [
          entry('s2', 1, 38.5, tare: 2.2, time: t2Time),
          entry('s2', 2, 41.0, tare: 2.5, time: t2Time),
          entry('s2', 3, 36.8, tare: 2.2, time: t2Time),
          entry('s2', 4, 42.4, tare: 2.5, time: t2Time),
          entry('s2', 5, 39.2, tare: 2.0, time: t2Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_3',
        code: _codeFor(t3Time, 1),
        customerName: 'Anh Tư Phước',
        customerPhone: '0909 112 233',
        itemName: 'Cà phê tươi',
        unitPrice: 24500,
        tareMode: TareMode.perBag,
        tarePerBag: 0.3,
        impurityPercent: 2.5,
        note: 'Có lẫn ít lá, trừ tạp chất 2,5%',
        status: TicketStatus.completed,
        createdAt: t3Time,
        updatedAt: t3Time.add(const Duration(minutes: 30)),
        entries: [
          entry('s3', 1, 61.2, time: t3Time),
          entry('s3', 2, 59.8, time: t3Time),
          entry('s3', 3, 62.5, time: t3Time),
          entry('s3', 4, 60.4, time: t3Time),
          entry('s3', 5, 58.9, time: t3Time),
          entry('s3', 6, 61.0, time: t3Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_4',
        code: _codeFor(t4Time, 1),
        customerName: 'Vựa Minh Phát',
        itemName: 'Sắt phế liệu',
        unitPrice: 10500,
        tareMode: TareMode.fixed,
        fixedTare: 18.5,
        impurityPercent: 3.0,
        note: 'Trừ bì xe đẩy 18,5 kg + tạp chất gỉ sét 3%',
        status: TicketStatus.completed,
        createdAt: t4Time,
        updatedAt: t4Time.add(const Duration(minutes: 15)),
        entries: [
          entry('s4', 1, 145.0, time: t4Time),
          entry('s4', 2, 162.5, time: t4Time),
          entry('s4', 3, 138.0, time: t4Time),
          entry('s4', 4, 151.5, time: t4Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_5',
        code: _codeFor(t5Time, 1),
        customerName: 'Cô Năm Hoa',
        itemName: 'Mít Thái',
        unitPrice: 28000,
        tareMode: TareMode.perBag,
        tarePerBag: 1.5,
        impurityPercent: 0.0,
        status: TicketStatus.completed,
        createdAt: t5Time,
        updatedAt: t5Time.add(const Duration(minutes: 18)),
        entries: [
          entry('s5', 1, 46.5, time: t5Time),
          entry('s5', 2, 48.2, time: t5Time),
          entry('s5', 3, 44.8, time: t5Time),
          entry('s5', 4, 49.0, time: t5Time),
          entry('s5', 5, 47.5, time: t5Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_6',
        code: _codeFor(t6Time, 1),
        customerName: 'Anh Sơn Đồng Tháp',
        itemName: 'Lúa OM18',
        unitPrice: 8200,
        tareMode: TareMode.perBag,
        tarePerBag: 0.2,
        impurityPercent: 2.0,
        status: TicketStatus.completed,
        createdAt: t6Time,
        updatedAt: t6Time.add(const Duration(minutes: 25)),
        entries: [
          entry('s6', 1, 54.0, time: t6Time),
          entry('s6', 2, 53.6, time: t6Time),
          entry('s6', 3, 55.2, time: t6Time),
          entry('s6', 4, 52.8, time: t6Time),
          entry('s6', 5, 54.4, time: t6Time),
          entry('s6', 6, 53.5, time: t6Time),
          entry('s6', 7, 54.9, time: t6Time),
          entry('s6', 8, 52.1, time: t6Time),
          entry('s6', 9, 53.8, time: t6Time),
          entry('s6', 10, 54.2, time: t6Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_7',
        code: _codeFor(t7Time, 1),
        customerName: 'Hợp tác xã Đắk Nông',
        itemName: 'Tiêu đen',
        unitPrice: 142000,
        tareMode: TareMode.perBag,
        tarePerBag: 0.25,
        impurityPercent: 1.0,
        status: TicketStatus.completed,
        createdAt: t7Time,
        updatedAt: t7Time.add(const Duration(minutes: 20)),
        entries: [
          entry('s7', 1, 45.2, time: t7Time),
          entry('s7', 2, 46.8, time: t7Time),
          entry('s7', 3, 44.5, time: t7Time),
          entry('s7', 4, 47.0, time: t7Time),
        ],
      ),
      WeighingTicket(
        id: 'sample_8',
        code: _codeFor(t8Time, 1),
        customerName: 'Chú Bảy Cần Thơ',
        itemName: 'Sầu riêng Ri6',
        unitPrice: 68000,
        tareMode: TareMode.perEntry,
        impurityPercent: 0.0,
        status: TicketStatus.completed,
        createdAt: t8Time,
        updatedAt: t8Time.add(const Duration(minutes: 20)),
        entries: [
          entry('s8', 1, 42.0, tare: 2.4, time: t8Time),
          entry('s8', 2, 40.5, tare: 2.2, time: t8Time),
          entry('s8', 3, 43.2, tare: 2.4, time: t8Time),
          entry('s8', 4, 39.8, tare: 2.2, time: t8Time),
        ],
      ),
    ];
  }

  static String _codeFor(DateTime dt, int seq) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = (dt.year % 100).toString().padLeft(2, '0');
    return 'PC-$d$m$y-${seq.toString().padLeft(3, '0')}';
  }
}
