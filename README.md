# Lily Xiaozhi Android v0.2

Bản v0.2 chuyển project từ mockup UI sang client Xiaozhi có luồng kết nối thật.

## Đã có
- UI Android dark/glass, orb trạng thái: chờ / kết nối / nghe / suy nghĩ / nói / lỗi.
- Tạo và lưu ổn định `Device-Id` (MAC local-admin) + `Client-Id` UUID.
- OTA provisioning với `Activation-Version: 1`.
- Hiển thị mã kích hoạt 6 số, mở `xiaozhi.me`, tự poll `/activate` mỗi 3 giây.
- Lấy WebSocket URL/token do OTA trả về và lưu token bằng secure storage.
- WebSocket hello/session theo protocol Xiaozhi; hỗ trợ header Authorization, Protocol-Version, Device-Id, Client-Id.
- Thu microphone PCM16 mono 16 kHz, chia frame 60 ms, encode Opus rồi gửi binary frame.
- Nhận Opus binary từ server, decode về PCM và phát realtime.
- Hiển thị STT/TTS thành hội thoại.
- Cài đặt OTA endpoint / WebSocket endpoint / token nâng cao và reset Device ID.

## Build trên Windows
Chạy `BUILD_APK_WINDOWS.bat`.

Script có thể tự tải Flutter nếu máy chưa có. Android SDK vẫn cần có trên Windows; cách đơn giản nhất là cài Android Studio một lần. Sau đó script tự tạo phần scaffold còn thiếu, restore cấu hình Lily, chạy `pub get`, `analyze` và build APK.

APK sau khi build thành công sẽ nằm ngay cạnh script với tên `Lily_Xiaozhi_v0.2.apk`.

## Lưu ý
- Đây là client Android không chính thức, dùng giao thức tương thích Xiaozhi. Việc OTA của dịch vụ chính thức chấp nhận một Android client tùy biến có thể thay đổi phía server.
- Chưa có wake word chạy nền, AEC cấp hệ thống, MCP UI và foreground service. Đây là các phần dành cho v0.3+.
