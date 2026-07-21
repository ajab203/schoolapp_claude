import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/supabase_config.dart';

// ===== Auth Service Provider =====
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// ===== Auth State Provider (Stream) =====
final authStateProvider = StreamProvider<User?>((ref) {
  return SupabaseConfig.auth.onAuthStateChange.map((event) => event.session?.user);
});

// ===== Password Recovery Event Provider =====
// يصبح true فوراً عند فتح رابط استعادة كلمة المرور (Deep Link)
// يُستخدم لتوجيه المستخدم تلقائياً لشاشة تعيين كلمة مرور جديدة
final passwordRecoveryEventProvider = StreamProvider<bool>((ref) {
  return SupabaseConfig.auth.onAuthStateChange
      .map((event) => event.event == AuthChangeEvent.passwordRecovery);
});

// ===== Current User Profile Provider =====
final currentProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  if (user == null) return null;

  try {
    final response = await SupabaseConfig.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();
    return response;
  } catch (_) {
    return null;
  }
});

// ===== User Role Provider =====
final userRoleProvider = Provider<String?>((ref) {
  final profile = ref.watch(currentProfileProvider);
  return profile.value?['role'] as String?;
});

// ===== Is Approved Provider =====
final isApprovedProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileProvider);
  return profile.value?['is_approved'] as bool? ?? false;
});
