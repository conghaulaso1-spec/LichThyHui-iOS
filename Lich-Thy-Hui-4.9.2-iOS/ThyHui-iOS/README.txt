LỊCH THY HÚI 4.9.2 — iOS / VCH206
Mã nguồn thử nghiệm cho iPhone 14 Pro Max, iOS 16 trở lên. Không phải IPA.

Trên macOS có Xcode tương thích iOS điện thoại:
1. Cài XcodeGen: brew install xcodegen
2. cd vào thư mục chứa project.yml; chạy xcodegen generate
3. open LichThyHui.xcodeproj
4. Chọn Signing & Capabilities cho cả app và widget, chọn Team, đổi bundle ID nếu cần (widget phải có tiền tố app).
5. Chọn iPhone kết nối, bật Developer Mode nếu được yêu cầu, nhấn Run. Để xuất IPA dùng Product > Archive rồi phương thức phân phối phù hợp tài khoản Apple.

Giữ HTML/JS của Android 4.9.2, hai giai đoạn tuần 1–8 và 11–18, tuần thi 9–10. Bridge WKWebView cho tra cứu DTU, clipboard, thời tiết, nhạc cục bộ; lịch âm dùng thuật toán chuyển từ Dates.java UTC+7. WidgetKit thử nghiệm chỉ có lịch dương và ảnh Việt Nam, không đồng bộ lịch cá nhân, không có animation liên tục. Báo thức hệ thống, đổi icon tùy ý, widget từng module và dữ liệu widget từ app chưa được port. Các nút Android tương ứng hiển thị thông báo hoặc chưa làm gì. Nhập Excel, ảnh và tra cứu trực tuyến chưa kiểm thử trên iOS. Không có IPA ký sẵn. Mới kiểm tra cú pháp Swift (không typecheck iOS SDK) và JS lịch âm. Cần build/test bằng Xcode trước khi sử dụng.
