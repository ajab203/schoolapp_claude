import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class StudentDashboard extends ConsumerStatefulWidget {
  const StudentDashboard({super.key});

  @override
  ConsumerState<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends ConsumerState<StudentDashboard> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;
  int _bottomNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _profile = await ref.read(authServiceProvider).getCurrentProfile();
      final assignResp = await SupabaseConfig.client
          .from('assignments')
          .select()
          .eq('school_id', _profile?['school_id'] ?? '')
          .order('due_date', ascending: true)
          .limit(10);
      if (mounted) {
        setState(() {
          _assignments = List<Map<String, dynamic>>.from(assignResp);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: _buildBottomNav(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(
              color: AppColors.studentPrimary))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeInDown(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.studentPrimary,
                              AppColors.studentSecondary
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white24,
                            child: Text(
                              (_profile?['full_name'] as String? ?? '؟')
                                   .isNotEmpty
                                   ? (_profile!['full_name'] as String).characters.first
                                   : 'م',
                              style: AppFonts.tajawal(
                                  size: 22,
                                  weight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(
                                  'مرحباً، ${_profile?['full_name'] ?? 'طالب'}',
                                  style: AppFonts.tajawal(
                                      size: 16,
                                      weight: FontWeight.bold,
                                      color: Colors.white)),
                              Text('طالب — الصف الأول',
                                  style: AppFonts.tajawal(
                                      size: 12, color: Colors.white70)),
                            ]),
                          ),
                          IconButton(
                            onPressed: () async {
                              await ref
                                  .read(authServiceProvider)
                                  .signOut();
                              if (mounted) context.go('/auth/login');
                            },
                            icon: const Icon(Icons.logout_rounded,
                                color: Colors.white70),
                          ),
                        ]),
                      ),
                    ),

                    const SizedBox(height: 20),

                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      child: Row(children: [
                        _statCard('الواجبات', '${_assignments.length}',
                            Icons.assignment_rounded, AppColors.studentPrimary,
                            null),
                        const SizedBox(width: 12),
                        _statCard('الحضور', '—%',
                            Icons.check_circle_outline, AppColors.success, null),
                        const SizedBox(width: 12),
                        // ===== زر الدرجات =====
                        _statCard('درجاتي', '📊',
                            Icons.grade_rounded, AppColors.adminSecondary,
                            () => context.push('/student/grades')),
                      ]),
                    ),

                    const SizedBox(height: 20),

                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      child: GlassCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('واجباتي',
                              style: AppFonts.heading3
                                  .copyWith(color: AppColors.studentPrimary)),
                          const SizedBox(height: 12),
                          if (_assignments.isEmpty)
                            Center(
                              child: Text('لا توجد واجبات',
                                  style: AppFonts.body.copyWith(
                                      color: AppColors.textSecondary)),
                            )
                          else
                            ..._assignments.take(5).map((a) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.studentLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                        Icons.assignment_outlined,
                                        color: AppColors.studentPrimary,
                                        size: 18),
                                  ),
                                  title: Text(a['title'] ?? '',
                                      style: AppFonts.body),
                                  subtitle: Text(
                                    a['due_date']
                                            ?.toString()
                                            .substring(0, 10) ??
                                        '—',
                                    style: AppFonts.caption.copyWith(
                                        color: AppColors.textSecondary),
                                  ),
                                  trailing: const Icon(
                                      Icons.chevron_left_rounded,
                                      color: AppColors.textSecondary),
                                )),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color,
      VoidCallback? onTap) {
    final card = GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value,
            style: AppFonts.playfair(size: 20, color: color)),
        Text(label,
            style: AppFonts.label
                .copyWith(color: AppColors.textSecondary)),
      ]),
    );

    return Expanded(
      child: onTap != null
        ? GestureDetector(onTap: onTap, child: card)
        : card,
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _bottomNavIndex,
      onTap: (i) {
        setState(() => _bottomNavIndex = i);
        // فتح شاشة الدرجات عند الضغط على تبويب "درجاتي"
        if (i == 2) context.push('/student/grades');
      },
      selectedItemColor: AppColors.studentPrimary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
        BottomNavigationBarItem(
            icon: Icon(Icons.assignment_rounded), label: 'واجباتي'),
        BottomNavigationBarItem(
            icon: Icon(Icons.grade_rounded), label: 'درجاتي'),
        BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_rounded), label: 'إنجازاتي'),
      ],
    );
  }
}
