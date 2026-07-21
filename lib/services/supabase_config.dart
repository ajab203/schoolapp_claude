import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// إعداد Supabase — ARC-05
/// لا API key مكتوب هنا — كل المفاتيح من .env
class SupabaseConfig {
  SupabaseConfig._();

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,

      // ===== Implicit Flow بدلاً من PKCE =====
      // السبب: روابط استعادة كلمة المرور تُفتح غالباً من جهاز مختلف
      // عن الجهاز الذي طلبها (مثال: التطبيق على الهاتف، الرابط يُفتح
      // على الكمبيوتر). PKCE يتطلب فتح الرابط من نفس الجهاز الذي
      // طلب منه، بينما Implicit Flow يضع رمز الدخول مباشرة داخل
      // الرابط نفسه فيعمل من أي جهاز أو متصفح.
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.implicit,
      ),

      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }

  /// Client الرئيسي — استخدمه في كل مكان
  static SupabaseClient get client => Supabase.instance.client;

  /// Auth Client
  static GoTrueClient get auth => client.auth;

  /// Storage Client (Supabase Storage — بديل Firebase Storage للسودان)
  static SupabaseStorageClient get storage => client.storage;

  // ===== Bucket Names =====
  static const String assignmentsBucket = 'assignments';
  static const String avatarsBucket     = 'avatars';
  static const String vaultBucket       = 'vault';
  static const String libraryBucket     = 'library';
  static const String resourcesBucket   = 'resources';
}
