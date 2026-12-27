# Sổ Cân Hàng (Flutter Mobile App)

Ứng dụng di động **Sổ Cân Hàng** viết bằng Flutter (Android & iOS) dành cho thu mua nông sản (lúa, sầu riêng, cà phê, tiêu, mít...), hải sản và phế liệu.

## Tính năng chính

- **Ghi mã cân siêu nhanh (bàn phím cân tích hợp 1 tay)**:
  - Bảng mã cân chuẩn **5 cột / hàng** tự động cộng tổng từng hàng giống sổ giấy.
  - Hỗ trợ chế độ **nhập nhanh 3 số** (`525 → 52,5 kg`) không cần bấm dấu chấm.
  - Chạm trực tiếp vào bất kỳ mã cân nào để sửa khối lượng, số bao, bì riêng hoặc xóa; hỗ trợ **Hoàn tác (Undo)**.
- **Trừ bì linh hoạt (3 chế độ) & Trừ tạp chất (%)**:
  - **Theo số bao/rổ**: tự nhân tổng số bao với khối lượng bì mỗi bao (VD `0,2 kg/bao`).
  - **Theo từng mã cân**: nhập khối lượng bì riêng cho từng sọt/rổ/thùng.
  - **Cố định cả phiếu**: trừ trực tiếp tổng kg bì cho toàn bộ phiếu.
  - **Trừ tạp chất / ẩm độ (%)**: tự tính khối lượng trừ tạp chất trên phần trọng lượng sau bì và ra **Trọng lượng thực tính (Net kg)**.
- **Tính tiền & Phiếu cân hóa đơn**:
  - Nhân đơn giá (đ/kg), hỗ trợ tiền đặt cọc / đã ứng và tính số tiền còn thanh toán.
  - Đọc số tiền bằng chữ tiếng Việt tự động.
  - Nút **Sao chép phiếu cân** dạng văn bản sạch đẹp để dán gửi Zalo / SMS cho khách.
- **Thống kê doanh thu & sản lượng theo ngày / tháng**:
  - Xem biểu đồ cột tương tác theo **7 / 14 / 30 ngày gần nhất** hoặc **12 tháng trong năm**.
  - Chuyển đổi nhanh giữa chỉ số **Doanh thu (VNĐ)** và **Sản lượng (kg)**, lọc **Chỉ phiếu đã chốt**.
  - Phân tích tỷ trọng theo từng mặt hàng và bảng tổng hợp chi tiết có thể mở trực tiếp phiếu cân.
- **Lưu trữ cục bộ & Sao lưu JSON**:
  - Tự động lưu vào bộ nhớ máy bằng `shared_preferences`.
  - Hỗ trợ sao lưu và khôi phục dữ liệu dạng JSON trong mục Cài đặt.

## Cấu trúc mã nguồn

```text
lib/
├── main.dart                         # Điểm khởi chạy ứng dụng
├── models/
│   ├── app_settings.dart             # Cài đặt cửa hàng, bì mặc định, mặt hàng nhanh
│   ├── statistics_summary.dart       # Bộ tổng hợp thống kê ngày / tháng & mặt hàng
│   ├── weighing_ticket.dart          # Mô hình phiếu cân & công thức trừ bì / tạp chất
│   └── weight_entry.dart             # Mô hình từng mã cân (bao / rổ)
├── services/
│   ├── formatters.dart               # Định dạng VNĐ, kg/tấn, đọc tiền chữ, văn bản phiếu
│   ├── sample_data.dart              # Dữ liệu mẫu trải nghiệm nhiều ngày & tháng
│   └── storage_service.dart          # Lưu trữ SharedPreferences & sao lưu JSON
├── state/
│   └── ledger_controller.dart        # Quản lý trạng thái sổ cân (ChangeNotifier)
├── theme/
│   └── app_theme.dart                # Giao diện Material 3 độ tương phản cao
├── screens/
│   ├── home_shell.dart               # Thanh điều hướng 3 tab: Sổ cân / Thống kê / Cài đặt
│   ├── ledger_screen.dart            # Danh sách sổ cân, tìm kiếm, lọc & tạo phiếu mới
│   ├── weighing_screen.dart          # Màn hình cân hàng trực tiếp
│   ├── ticket_receipt_screen.dart    # Xem & sao chép phiếu cân hóa đơn
│   ├── statistics_screen.dart        # Thống kê doanh thu & sản lượng ngày/tháng
│   └── settings_screen.dart          # Cài đặt vựa, mặt hàng nhanh & sao lưu JSON
└── widgets/
    ├── bar_chart_widget.dart         # Biểu đồ cột tương tác ngày/tháng
    ├── tare_impurity_sheet.dart      # Bảng cấu hình trừ bì & tạp chất %
    ├── ticket_card.dart              # Thẻ hiển thị phiếu cân trong sổ
    ├── weight_grid.dart              # Bảng mã cân 5 cột/hàng
    └── weight_keypad.dart            # Bàn phím số nhập cân nhanh 1 tay
```

## Chạy ứng dụng & kiểm thử

```bash
cd so_can_hang
flutter pub get
flutter analyze
flutter test
flutter run
```
