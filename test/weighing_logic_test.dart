import 'package:flutter_test/flutter_test.dart';
import 'package:so_can_hang/models/app_settings.dart';
import 'package:so_can_hang/models/statistics_summary.dart';
import 'package:so_can_hang/models/weighing_ticket.dart';
import 'package:so_can_hang/models/weight_entry.dart';
import 'package:so_can_hang/services/formatters.dart';

void main() {
  group('WeighingTicket calculation engine', () {
    final baseTime = DateTime(2026, 12, 26, 9, 0);

    test('computes per-bag tare, impurity %, net weight, and totals accurately', () {
      final ticket = WeighingTicket(
        id: 't1',
        code: 'PC-261226-001',
        customerName: 'Chú Ba',
        itemName: 'Lúa OM18',
        unitPrice: 8500,
        tareMode: TareMode.perBag,
        tarePerBag: 0.2,
        impurityPercent: 2.0,
        depositAmount: 500000,
        createdAt: baseTime,
        updatedAt: baseTime,
        entries: [
          WeightEntry(id: 'e1', grossWeight: 50.0, bagCount: 1, recordedAt: baseTime),
          WeightEntry(id: 'e2', grossWeight: 51.0, bagCount: 2, recordedAt: baseTime),
          WeightEntry(id: 'e3', grossWeight: 50.0, bagCount: 2, recordedAt: baseTime),
        ],
      );

      // Total gross = 151.0, totalBags = 5, totalTare = 5 * 0.2 = 1.0
      // After tare = 150.0, impurity 2% = 3.0, netWeight = 147.0
      // Total amount = 147.0 * 8500 = 1,249,500
      expect(ticket.entryCount, 3);
      expect(ticket.totalBags, 5);
      expect(ticket.totalGrossWeight, 151.0);
      expect(ticket.totalTareWeight, 1.0);
      expect(ticket.weightAfterTare, 150.0);
      expect(ticket.impurityWeight, 3.0);
      expect(ticket.netWeight, 147.0);
      expect(ticket.totalAmount, 1249500);
      expect(ticket.remainingAmount, 749500);
    });

    test('computes per-entry tare mode accurately', () {
      final ticket = WeighingTicket(
        id: 't2',
        code: 'PC-261226-002',
        customerName: 'Chị Lan',
        itemName: 'Sầu riêng',
        unitPrice: 70000,
        tareMode: TareMode.perEntry,
        impurityPercent: 0.0,
        createdAt: baseTime,
        updatedAt: baseTime,
        entries: [
          WeightEntry(id: 'e1', grossWeight: 40.0, tareWeight: 2.5, recordedAt: baseTime),
          WeightEntry(id: 'e2', grossWeight: 35.5, tareWeight: 2.0, recordedAt: baseTime),
        ],
      );

      expect(ticket.totalGrossWeight, 75.5);
      expect(ticket.totalTareWeight, 4.5);
      expect(ticket.netWeight, 71.0);
      expect(ticket.totalAmount, 4970000);
    });

    test('computes fixed tare mode and clamps net weight at zero', () {
      final ticket = WeighingTicket(
        id: 't3',
        code: 'PC-261226-003',
        customerName: 'Vựa Sắt',
        itemName: 'Sắt vụn',
        unitPrice: 10000,
        tareMode: TareMode.fixed,
        fixedTare: 200.0,
        impurityPercent: 5.0,
        createdAt: baseTime,
        updatedAt: baseTime,
        entries: [
          WeightEntry(id: 'e1', grossWeight: 120.0, recordedAt: baseTime),
        ],
      );

      expect(ticket.totalTareWeight, 200.0);
      expect(ticket.weightAfterTare, 0.0);
      expect(ticket.impurityWeight, 0.0);
      expect(ticket.netWeight, 0.0);
      expect(ticket.totalAmount, 0);
    });

    test('splits entries into rows of 5 and round-trips JSON', () {
      final entries = List.generate(
        7,
        (i) => WeightEntry(
          id: 'e$i',
          grossWeight: 50.0 + i,
          recordedAt: baseTime,
        ),
      );
      final ticket = WeighingTicket(
        id: 't4',
        code: 'PC-261226-004',
        customerName: 'Khách A',
        itemName: 'Cà phê',
        unitPrice: 25000,
        tareMode: TareMode.perBag,
        tarePerBag: 0.3,
        impurityPercent: 1.5,
        entries: entries,
        createdAt: baseTime,
        updatedAt: baseTime,
      );

      expect(ticket.entryRowsOfFive.length, 2);
      expect(ticket.entryRowsOfFive[0].length, 5);
      expect(ticket.entryRowsOfFive[1].length, 2);

      final restored = WeighingTicket.fromJson(ticket.toJson());
      expect(restored.id, ticket.id);
      expect(restored.netWeight, ticket.netWeight);
      expect(restored.totalAmount, ticket.totalAmount);
      expect(restored.tareMode, TareMode.perBag);
    });
  });

  group('StatisticsAggregator daily & monthly', () {
    final ref = DateTime(2026, 12, 26, 12, 0);
    final tickets = [
      WeighingTicket(
        id: 'a',
        code: 'PC-1',
        customerName: 'A',
        itemName: 'Lúa',
        unitPrice: 10000,
        status: TicketStatus.completed,
        createdAt: DateTime(2026, 12, 26, 8, 0),
        updatedAt: DateTime(2026, 12, 26, 8, 0),
        entries: [
          WeightEntry(id: 'e1', grossWeight: 100, recordedAt: ref),
        ],
      ),
      WeighingTicket(
        id: 'b',
        code: 'PC-2',
        customerName: 'B',
        itemName: 'Sầu riêng',
        unitPrice: 50000,
        status: TicketStatus.draft,
        createdAt: DateTime(2026, 12, 25, 10, 0),
        updatedAt: DateTime(2026, 12, 25, 10, 0),
        entries: [
          WeightEntry(id: 'e2', grossWeight: 40, recordedAt: ref),
        ],
      ),
      WeighingTicket(
        id: 'c',
        code: 'PC-3',
        customerName: 'C',
        itemName: 'Lúa',
        unitPrice: 9000,
        status: TicketStatus.completed,
        createdAt: DateTime(2026, 11, 10, 9, 0),
        updatedAt: DateTime(2026, 11, 10, 9, 0),
        entries: [
          WeightEntry(id: 'e3', grossWeight: 200, recordedAt: ref),
        ],
      ),
    ];

    test('aggregates daily buckets and respects completedOnly filter', () {
      final allDaily = StatisticsAggregator.buildDaily(
        tickets,
        days: 7,
        referenceDate: ref,
      );
      expect(allDaily.buckets.length, 7);
      expect(allDaily.totalTickets, 2);
      expect(allDaily.totalRevenue, 3000000);
      expect(allDaily.totalNetWeight, 140.0);

      final completedDaily = StatisticsAggregator.buildDaily(
        tickets,
        days: 7,
        referenceDate: ref,
        completedOnly: true,
      );
      expect(completedDaily.totalTickets, 1);
      expect(completedDaily.totalRevenue, 1000000);
    });

    test('aggregates 12 monthly buckets and item breakdown for a year', () {
      final monthly = StatisticsAggregator.buildMonthly(tickets, year: 2026);
      expect(monthly.buckets.length, 12);
      expect(monthly.buckets[10].revenue, 1800000); // Nov (index 10)
      expect(monthly.buckets[11].revenue, 3000000); // Dec (index 11)
      expect(monthly.totalRevenue, 4800000);
      expect(monthly.itemBreakdowns.first.itemName, 'Lúa');
      expect(monthly.itemBreakdowns.first.revenue, 2800000);
    });
  });

  group('Vietnamese formatters', () {
    test('formats currency, weights, and Vietnamese number words', () {
      expect(AppFormatters.formatCurrency(1250000), '1.250.000 đ');
      expect(AppFormatters.formatWeight(52.5), '52,5 kg');
      expect(AppFormatters.formatWeightSmart(1500), '1,5 tấn');
      expect(
        AppFormatters.numberToVietnameseWords(1250000),
        'Một triệu hai trăm năm mươi nghìn đồng',
      );
      expect(AppFormatters.numberToVietnameseWords(0), 'Không đồng');
    });

    test('generates readable plain text receipt', () {
      final now = DateTime(2026, 12, 26, 10, 30);
      final ticket = WeighingTicket(
        id: 'r1',
        code: 'PC-261226-001',
        customerName: 'Anh Minh',
        itemName: 'Lúa OM18',
        unitPrice: 8000,
        tareMode: TareMode.perBag,
        tarePerBag: 0.2,
        impurityPercent: 1.0,
        createdAt: now,
        updatedAt: now,
        entries: [
          WeightEntry(id: 'e1', grossWeight: 50.2, recordedAt: now),
        ],
      );
      final receipt = AppFormatters.buildPlainTextReceipt(
        ticket,
        const AppSettings(shopName: 'Vựa Lúa Miền Tây'),
      );
      expect(receipt, contains('VỰA LÚA MIỀN TÂY'));
      expect(receipt, contains('PC-261226-001'));
      expect(receipt, contains('Anh Minh'));
      expect(receipt, contains('THÀNH TIỀN'));
    });
  });
}
