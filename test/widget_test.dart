import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:so_can_hang/main.dart';
import 'package:so_can_hang/state/ledger_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('creates a ticket, enters weights via keypad, and views stats', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412 * 2, 915 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final controller = LedgerController();
    await controller.initialize(seedSampleIfFirstRun: true);

    await tester.pumpWidget(SoCanHangApp(controller: controller));
    await tester.pumpAndSettle();

    // Ledger screen loads with sample tickets and FAB
    expect(find.text('Phiếu cân mới'), findsOneWidget);
    expect(find.text('Chú Ba Hùng'), findsOneWidget);

    // Open create ticket sheet and create a new ticket
    await tester.tap(find.byKey(const Key('new_ticket_fab')));
    await tester.pumpAndSettle();

    final confirmBtn = find.byKey(const Key('confirm_create_ticket_btn'));
    await tester.ensureVisible(confirmBtn);
    await tester.pumpAndSettle();
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    // Now on WeighingScreen: type 52.5 on custom keypad and submit
    await tester.tap(find.text('5'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('.'));
    await tester.tap(find.text('5'));
    await tester.pump();

    await tester.tap(find.byKey(const Key('keypad_submit_button')));
    await tester.pumpAndSettle();

    // Verify 52,5 appears in the 5-column weight grid
    expect(find.text('52,5'), findsAtLeastNWidgets(1));

    // Navigate back to HomeShell and open Statistics tab
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thống kê'));
    await tester.pumpAndSettle();

    expect(find.text('Thống kê sản lượng & doanh thu'), findsOneWidget);
    expect(find.text('Theo ngày'), findsOneWidget);
    expect(find.text('Theo tháng'), findsOneWidget);

    // Switch to monthly view
    await tester.tap(find.text('Theo tháng'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Biểu đồ 12 tháng'), findsOneWidget);
  });
}
