import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/widgets/earthy_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  final _pages = [
    _OnboardingPage(icon: Icons.school_rounded, color: AppColors.adminPrimary,
        title: 'مرحباً في مدرستي', body: 'نظام إدارة المدارس الذكي الذي يربط المدير والمعلم وولي الأمر والطالب في منصة واحدة'),
    _OnboardingPage(icon: Icons.admin_panel_settings_rounded, color: AppColors.adminSecondary,
        title: 'للمدير', body: 'إدارة المدرسة كاملة، موافقة على الانضمام، إحصائيات حية، وتقارير PDF بضغطة واحدة'),
    _OnboardingPage(icon: Icons.cast_for_education_rounded, color: AppColors.teacherPrimary,
        title: 'للمعلم', body: 'رصد الحضور، إضافة الواجبات، إدخال الدرجات، وأدوات ذكاء اصطناعي لصياغة المحتوى'),
    _OnboardingPage(icon: Icons.family_restroom_rounded, color: AppColors.parentPrimary,
        title: 'لولي الأمر', body: 'تابع أبناءك المتعددين في حساب واحد، اطّلع على الواجبات والدرجات والحضور فوراً'),
    _OnboardingPage(icon: Icons.auto_awesome_rounded, color: AppColors.adminSecondary,
        title: 'مدعوم بالذكاء الاصطناعي', body: 'تحليل أداء الطالب، توقع المخاطر الأكاديمية، وصياغة تقارير ذكية تلقائياً'),
  ];

  /// حفظ أن المستخدم شاهد شاشات التعريف — لن تظهر مرة أخرى بعد الآن
  Future<void> _markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
  }

  Future<void> _finishOnboarding() async {
    await _markOnboardingSeen();
    if (mounted) context.go('/auth/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, i) => _pages[i].build(context),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _currentPage ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _currentPage ? AppColors.adminPrimary : AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: EarthyButton(
                label: _currentPage == _pages.length - 1 ? 'ابدأ الآن' : 'التالي',
                color: AppColors.adminPrimary,
                onPressed: () {
                  if (_currentPage == _pages.length - 1) {
                    _finishOnboarding();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),
            ),
            TextButton(
              onPressed: _finishOnboarding,
              child: Text('تخطي', style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  const _OnboardingPage({required this.icon, required this.color, required this.title, required this.body});

  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeInDown(child: Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 64, color: color),
          )),
          const SizedBox(height: 40),
          FadeInUp(delay: const Duration(milliseconds: 200),
            child: Text(title, style: AppFonts.heading2.copyWith(color: AppColors.adminPrimary), textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          FadeInUp(delay: const Duration(milliseconds: 400),
            child: Text(body, style: AppFonts.body.copyWith(color: AppColors.textSecondary, height: 1.6), textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
