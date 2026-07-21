import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

/// SRV-01 — نظام الإشعارات بـ OneSignal (بديل FCM للسودان)
/// لا يعتمد على Google Play Services
class NotificationService {
  /// تهيئة OneSignal عند بدء التطبيق
  static Future<void> initialize() async {
    final appId = dotenv.env['ONESIGNAL_APP_ID'] ?? '';
    if (appId.isEmpty) return;

    OneSignal.initialize(appId);

    // طلب إذن الإشعارات
    await OneSignal.Notifications.requestPermission(true);

    // الاستماع لفتح الإشعارات
    OneSignal.Notifications.addClickListener((event) {
      final data = event.notification.additionalData;
      if (data != null) {
        _handleNotificationTap(data);
      }
    });
  }

  /// تعيين هوية المستخدم بعد تسجيل الدخول
  static void setUser(String userId, String role) {
    OneSignal.login(userId);
    OneSignal.User.addTagWithKey('role', role);
  }

  /// إزالة هوية المستخدم عند تسجيل الخروج
  static void clearUser() {
    OneSignal.logout();
  }

  /// معالجة ضغط الإشعار (التوجيه)
  static void _handleNotificationTap(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    switch (type) {
      case 'absence':
        // توجيه لصفحة الحضور
        break;
      case 'assignment':
        // توجيه لصفحة الواجبات
        break;
      case 'grade':
        // توجيه لصفحة الدرجات
        break;
      case 'announcement':
        // توجيه لصفحة التعاميم
        break;
    }
  }
}
