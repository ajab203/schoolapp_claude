import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/widgets/glass_card.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class ParentDashboard extends ConsumerStatefulWidget {
  const ParentDashboard({super.key});

  @override
  ConsumerState<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends ConsumerState<ParentDashboard> {
  List<Map<String, dynamic>> _children = [];
  int _selectedChildIndex = 0;
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _announcements = [];
  bool _isLoading = true;
  Map<String, dynamic>? _profile;
  int _bottomNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (_profile == null) return;

      final childrenResp = await SupabaseConfig.client
          .from('students')
          .select('id, full_name, photo_url, class_id')
          .eq('parent_id', _profile!['id']);

      if (mounted) {
        setState(() {
          _children = List<Map<String, dynamic>>.from(childrenResp);
          _isLoading = false;
        });
        if (_children.isNotEmpty) _loadChildData();
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadChildData() async {
    if (_children.isEmpty) return;

    try {
      final assignResp = await SupabaseConfig.client
          .from('assignments')
          .select()
          .order('due_date', ascending: true)
          .limit(10);

      final announcResp = await SupabaseConfig.client
          .from('announcements')
          .select()
          .eq('school_id', _profile!['school_id'] ?? '')
          .order('created_at', ascending: false)
          .limit(5);

      if (mounted) {
        setState(() {
          _assignments = List<Map<String, dynamic>>.from(assignResp);
          _announcements = List<Map<String, dynamic>>.from(announcResp);
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: _buildBottomNav(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(
              color: AppColors.parentPrimary))
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader()),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _buildHeroCard(),
                        const SizedBox(height: 16),
                        _buildAssignmentsSection(),
                        const SizedBox(height: 16),
                        _buildAnnouncementsSection(),
                        const SizedBox(height: 80),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: const BoxDecoration(
        gradient: AppColors.parentGradient,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مرحباً،',
                    style: AppFonts.tajawal(
                        size: 14, color: Colors.white70)),
                Text(_profile?['full_name'] ?? 'ولي الأمر',
                    style: AppFonts.tajawal(
                        size: 18,
                        weight: FontWeight.bold,
                        color: Colors.white)),
              ]),
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                  onPressed: () {},
                ),
                GestureDetector(
                  onTap: () async {
                    await ref.read(authServiceProvider).signOut();
                    if (mounted) context.go('/auth/login');
                  },
                  child: const Icon(Icons.logout_rounded,
                      color: Colors.white70, size: 22),
                ),
              ]),
            ],
          ),

          const SizedBox(height: 16),

          if (_children.isNotEmpty)
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _children.length,
                itemBuilder: (ctx, i) {
                  final child = _children[i];
                  final isSelected = i == _selectedChildIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedChildIndex = i);
                      _loadChildData();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                    )
                                  ]
                                : [],
                          ),
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white24,
                            child: Text(
      (child['full_name'] as String? ?? '?')
                                   .isNotEmpty ? child['full_name'].toString()[0] : '?',
                              style: AppFonts.tajawal(
                                  size: 20,
                                  weight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (child['full_name'] as String? ?? '')
                              .split(' ')
                              .first,
                          style: AppFonts.tajawal(
                              size: 11,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white60),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('لم يتم ربط أي أبناء بعد',
                  style: AppFonts.tajawal(
                      size: 13, color: Colors.white70)),
            ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    final childName = _children.isNotEmpty
        ? _children[_selectedChildIndex]['full_name'] ?? 'الطالب'
        : 'لا يوجد أبناء';

    return FadeInUp(
      child: GlassCard(
        backgroundColor: AppColors.parentPrimary.withValues(alpha: 0.07),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.parentLight,
                child: Text(
                  childName.isNotEmpty ? childName.substring(0, 1) : '?',
                  style: AppFonts.tajawal(
                      size: 22,
                      weight: FontWeight.bold,
                      color: AppColors.parentPrimary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(childName,
                      style: AppFonts.heading3
                          .copyWith(color: AppColors.adminPrimary)),
                  Text('الصف الأول',
                      style: AppFonts.caption
                          .copyWith(color: AppColors.textSecondary)),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(children: [
              _statMini('نسبة الحضور', '—%',
                  Icons.check_circle_outline, AppColors.success, null),
              const SizedBox(width: 16),
              // ===== زر الدرجات — يفتح شاشة درجات الطالب المحدد =====
              _statMini('المتوسط', '—',
                  Icons.grade_outlined, AppColors.adminSecondary,
                  _children.isEmpty ? null : () {
                    final child = _children[_selectedChildIndex];
                    context.push(
                      '/parent/grades/${child['id']}/${Uri.encodeComponent(child['full_name'] ?? '')}');
                  }),
              const SizedBox(width: 16),
              _statMini('الواجبات', '${_assignments.length}',
                  Icons.assignment_outlined, AppColors.parentPrimary, null),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _statMini(String label, String value, IconData icon, Color color,
      VoidCallback? onTap) {
    final content = Column(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 4),
      Text(value,
          style: AppFonts.tajawal(
              size: 16, weight: FontWeight.bold, color: color)),
      Text(label,
          style: AppFonts.label.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center),
    ]);

    return Expanded(
      child: onTap != null
        ? GestureDetector(onTap: onTap, child: content)
        : content,
    );
  }

  Widget _buildAssignmentsSection() {
    return FadeInUp(
      delay: const Duration(milliseconds: 150),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('الواجبات',
                style: AppFonts.heading3
                    .copyWith(color: AppColors.adminPrimary)),
            TextButton(
                onPressed: () {},
                child: Text('عرض الكل',
                    style: AppFonts.bodySmall
                        .copyWith(color: AppColors.parentPrimary))),
          ],
        ),
        const SizedBox(height: 8),
        if (_assignments.isEmpty)
          GlassCard(
            child: Center(
              child: Text('لا توجد واجبات حالياً',
                  style: AppFonts.body
                      .copyWith(color: AppColors.textSecondary)),
            ),
          )
        else
          ..._assignments
              .take(4)
              .map((a) => _assignmentCard(a)),
      ]),
    );
  }

  Widget _assignmentCard(Map<String, dynamic> a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.parentLight),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.parentPrimary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.assignment_outlined,
              color: AppColors.parentPrimary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a['title'] ?? '',
                style: AppFonts.body
                    .copyWith(fontWeight: FontWeight.w600)),
            Text(
              'الموعد: ${a['due_date']?.toString().substring(0, 10) ?? '—'}',
              style: AppFonts.caption
                  .copyWith(color: AppColors.textSecondary),
            ),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('قيد الانتظار',
              style: AppFonts.label
                  .copyWith(color: AppColors.warning)),
        ),
      ]),
    );
  }

  Widget _buildAnnouncementsSection() {
    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('التعاميم والإعلانات',
            style: AppFonts.heading3
                .copyWith(color: AppColors.adminPrimary)),
        const SizedBox(height: 8),
        if (_announcements.isEmpty)
          GlassCard(
            child: Center(
              child: Text('لا توجد تعاميم',
                  style: AppFonts.body
                      .copyWith(color: AppColors.textSecondary)),
            ),
          )
        else
          ..._announcements.map((ann) => _announcementTile(ann)),
      ]),
    );
  }

  Widget _announcementTile(Map<String, dynamic> ann) {
    final type = ann['type'] as String? ?? 'general';
    final color = type == 'urgent'
        ? AppColors.error
        : type == 'event'
            ? AppColors.adminSecondary
            : AppColors.info;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Icon(type == 'urgent' ? Icons.warning_amber_rounded : Icons.campaign_rounded,
            color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ann['title'] ?? '',
                style: AppFonts.body
                    .copyWith(fontWeight: FontWeight.w600, color: color)),
            if (ann['body'] != null)
              Text(ann['body'] ?? '',
                  style: AppFonts.caption
                      .copyWith(color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _bottomNavIndex,
      onTap: (i) {
        setState(() => _bottomNavIndex = i);
        // فتح شاشة الدرجات عند الضغط على تبويب "الدرجات"
        if (i == 2 && _children.isNotEmpty) {
          final child = _children[_selectedChildIndex];
          context.push(
            '/parent/grades/${child['id']}/${Uri.encodeComponent(child['full_name'] ?? '')}');
        }
      },
      selectedItemColor: AppColors.parentPrimary,
      unselectedItemColor: AppColors.textSecondary,
      backgroundColor: Colors.white,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: AppFonts.label,
      unselectedLabelStyle: AppFonts.label,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
        BottomNavigationBarItem(
            icon: Icon(Icons.assignment_rounded), label: 'الواجبات'),
        BottomNavigationBarItem(
            icon: Icon(Icons.grade_rounded), label: 'الدرجات'),
        BottomNavigationBarItem(
            icon: Icon(Icons.campaign_rounded), label: 'التعاميم'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded), label: 'حسابي'),
      ],
    );
  }
}
