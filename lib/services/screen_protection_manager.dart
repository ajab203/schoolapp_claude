import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ScreenProtectionManager {
  static const MethodChannel _channel =
      MethodChannel('com.schoolapp.security/protection');

  static Future<void> enableProtection() async {
    try {
      await _channel.invokeMethod('enableProtection');
    } on PlatformException catch (e) {
      debugPrint('ScreenProtection: فشل التفعيل — ${e.message}');
    }
  }

  static Future<void> disableProtection() async {
    try {
      await _channel.invokeMethod('disableProtection');
    } on PlatformException catch (e) {
      debugPrint('ScreenProtection: فشل الإيقاف — ${e.message}');
    }
  }
}
