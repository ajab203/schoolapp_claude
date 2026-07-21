import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';

class PendingApprovalScreen extends ConsumerStatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  ConsumerState<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends ConsumerState<PendingApprovalScreen> {
  bool _isChecking = false;

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);
    try {
      final profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (!mounted) return;

      final approved = profile?['is_approved'] as bool? ?? false;
      if (approved) {
        final role = profile?['role'] as String? ?? '';
        switch (role) {
          case 'admin':
          case 'super_admin': context.go('/admin'); break;
          case 'teacher':
          case 'class_teacher': context.go('/teacher'); break;
          case 'parent': context.go('/parent'); break;
          case 'student': context.go('/student'); break;
          default: context.go('/auth/login');
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('لم تتم الموافقة بعد — حاول لاحقاً'),
          backgroundColor: AppColors.warning));
      }
    } catch (e) {
      // خطأ حقيقي (شبكة مثلاً) — نوضّحه بدل الإيحاء بأنه "لم يوافق بعد"
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('تعذّر التحقق: تأكد من الإنترنت وحاول مجدداً'),
          backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4), width: 2)),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 56, color: AppColors.warning),
                ),
              ),
              const SizedBox(height: 32),

              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Text('طلبك قيد المراجعة',
                  style: AppFonts.heading2.copyWith(color: AppColors.adminPrimary),
                  textAlign: TextAlign.center),
              ),
              const SizedBox(height: 16),

              FadeInUp(
                delay: const Duration(milliseconds: 350),
                child: Text(
                  'تم إرسال طلبك إلى مدير المدرسة بنجاح.\n'
                  'ستتمكن من الدخول بعد موافقته.\n\n'
                  'تحقق من بريدك الإلكتروني للإشعار.',
                  style: AppFonts.body.copyWith(
                    color: AppColors.textSecondary, height: 1.7),
                  textAlign: TextAlign.center),
              ),
              const SizedBox(height: 40),

              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20)),
                  child: Column(children: [
                    _step('1', 'أرسلت طلب انضمامك', AppColors.success, done: true),
                    _divider(),
                    _step('2', 'مدير المدرسة يراجع طلبك', AppColors.warning),
                    _divider(),
                    _step('3', 'تدخل التطبيق بعد الموافقة', AppColors.textSecondary),
                  ]),
                ),
              ),
              const SizedBox(height: 32),

              FadeInUp(
                delay: const Duration(milliseconds: 650),
                child: ElevatedButton.icon(
                  onPressed: _isChecking ? null : _checkStatus,
                  icon: _isChecking
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.refresh_rounded, color: Colors.white),
                  label: Text('تحقق من حالة الطلب',
                    style: AppFonts.button.copyWith(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminPrimary,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16))),
                ),
              ),
              const SizedBox(height: 12),

              FadeInUp(
                delay: const Duration(milliseconds: 750),
                child: TextButton.icon(
                  onPressed: () async {
                    await ref.read(authServiceProvider).signOut();
                    if (context.mounted) context.go('/auth/login');
                  },
                  icon: Icon(Icons.logout_rounded,
                    color: AppColors.textSecondary.withValues(alpha: 0.7), size: 18),
                  label: Text('تسجيل الخروج',
                    style: AppFonts.body.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.7))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(String number, String label, Color color, {bool done = false}) {
    return Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: done ? 1.0 : 0.15),
          shape: BoxShape.circle),
        child: Center(child: done
          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
          : Text(number,
              style: AppFonts.tajawal(size: 14, weight: FontWeight.bold, color: color))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label,
        style: AppFonts.body.copyWith(
          color: done ? AppColors.textPrimary : AppColors.textSecondary))),
    ]);
  }

  Widget _divider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    child: Container(height: 20, width: 1.5,
      color: AppColors.textSecondary.withValues(alpha: 0.2)));
}
