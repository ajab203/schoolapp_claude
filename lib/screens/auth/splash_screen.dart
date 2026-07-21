import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    setState(() => _errorMessage = null);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    final authState = ref.read(authStateProvider);
    final user = authState.value;

    if (user == null) {
      if (!mounted) return;
      if (hasSeenOnboarding) {
        context.go('/auth/login');
      } else {
        context.go('/onboarding');
      }
      return;
    }

    // ===== جلب البروفايل مع معالجة صحيحة للأخطاء =====
    // لا نفترض "غير موافَق عليه" إلا إذا تأكدنا فعلاً أن الحساب موجود
    // وأن is_approved = false صراحةً في قاعدة البيانات.
    try {
      final profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (!mounted) return;

      if (profile == null) {
        // مستخدم مسجَّل دخوله لكن لا يوجد له صف profile إطلاقاً — حالة نادرة جداً
        setState(() => _errorMessage =
            'تعذّر العثور على بيانات حسابك. حاول تسجيل الخروج والدخول مجدداً.');
        return;
      }

      final role = profile['role'] as String?;
      final isApproved = profile['is_approved'] as bool? ?? false;

      if (!isApproved) {
        context.go('/auth/pending');
        return;
      }

      switch (role) {
        case 'admin':
        case 'super_admin':
          context.go('/admin');
          break;
        case 'teacher':
        case 'class_teacher':
        case 'subject_teacher':
          context.go('/teacher');
          break;
        case 'parent':
          context.go('/parent');
          break;
        case 'student':
          context.go('/student');
          break;
        default:
          context.go('/auth/login');
      }
    } catch (e) {
      // خطأ حقيقي (شبكة/صلاحيات) — لا نوجّه المستخدم خطأً لشاشة "قيد المراجعة"
      if (!mounted) return;
      setState(() => _errorMessage =
          'تعذّر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.\n(${e.toString()})');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.adminPrimary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 800),
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 56),
                ),
              ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: Text('مدرستي',
                  style: AppFonts.tajawal(size: 36, weight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 8),
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: Text('نظام إدارة المدارس الذكي',
                  style: AppFonts.tajawal(size: 15, color: Colors.white.withValues(alpha: 0.75))),
              ),
              const SizedBox(height: 48),

              if (_errorMessage == null) ...[
                FadeIn(
                  delay: const Duration(milliseconds: 700),
                  child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                ),
              ] else ...[
                // ===== حالة خطأ حقيقي: نعرضه بوضوح مع زر إعادة محاولة =====
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 32),
                    const SizedBox(height: 12),
                    Text(_errorMessage!,
                      style: AppFonts.body.copyWith(color: Colors.white),
                      textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _navigate,
                      icon: const Icon(Icons.refresh_rounded, color: AppColors.adminPrimary),
                      label: Text('إعادة المحاولة',
                        style: AppFonts.button.copyWith(color: AppColors.adminPrimary)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                    ),
                  ]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
