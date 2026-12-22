# Crash reports (Firebase Crashlytics)

App gửi các lỗi không ai bắt được lên Firebase Crashlytics, cùng project Firebase với push
(`docs/push-notifications.md`).

| Lỗi | Gửi bằng |
|---|---|
| Lỗi Flutter khi build/layout/paint (màn xám ở bản release) | `FlutterError.onError` |
| Future lỗi mà không ai `await`/bắt | `PlatformDispatcher.onError` |
| Crash native Android (Kotlin/Java, NDK) | SDK Crashlytics tự bắt |

Code: `lib/src/core/crash/crash_reporting.dart`, gọi trong `main()` sau `initPushMessaging()`.

## Chỉ bản prod gửi

- Bản **prod** (`--dart-define-from-file=config/prod.json`): bật thu thập.
- Bản **dev**: tắt thu thập (`setCrashlyticsCollectionEnabled(false)`), để lỗi lúc phát triển không lẫn với
  lỗi khách gặp. Lỗi vẫn in ra console như cũ.
- Build không có Firebase (thiếu `google-services.json`, hoặc iOS chưa có `GoogleService-Info.plist`):
  app vẫn chạy, chỉ không gửi báo cáo.

## Cài đặt một lần

Không cần bật gì trong console: trang Crashlytics (chỉ có nút **Add SDK**) tự chuyển sang dashboard
khi nhận báo cáo đầu tiên của app `vn.phuongloan.bakery`. Bỏ qua các bước "Add SDK" vì code đã có sẵn.
Không cần tải lại `google-services.json`; file hiện có dùng được.

## Kiểm tra lần đầu

Crashlytics chỉ hiện dashboard sau khi nhận báo cáo đầu tiên từ bản prod:

1. Tạm thêm một nút hoặc dòng `throw StateError('Crashlytics test');` (đừng commit).
2. Build và cài bản prod lên máy: `fvm flutter run --release --flavor prod --dart-define-from-file=config/prod.json`.
3. Gây lỗi, rồi **mở lại app**: báo cáo được gửi ở lần mở kế tiếp.
4. Vài phút sau lỗi hiện trong Firebase console → Crashlytics.
