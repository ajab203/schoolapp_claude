import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class ParentGradesScreen extends ConsumerStatefulWidget {
  final String studentId;
  final String studentName;
  const ParentGradesScreen({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  ConsumerState<ParentGradesScreen> createState() => _ParentGradesState();
}

class _ParentGradesState extends ConsumerState<ParentGradesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _terms = ['الفصل الأول', 'الفصل الثاني', 'الفصل الثالث'];
  Map<String, List<Map<String, dynamic>>> _gradesByTerm = {};
  bool _isLoading = true;

  final _typeNames = {
    'oral': 'شفهي', 'written': 'تحريري',
    'project': 'مشروع', 'participation': 'مشاركة', 'final': 'نهائي',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _terms.length, vsync: this);
    _loadGrades();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGrades() async {
    setState(() => _isLoading = true);
    try {
      final data = await SupabaseConfig.client
          .from('grades')
          .select('*, subjects(name)')
          .eq('student_id', widget.studentId)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(data);
      final Map<String, List<Map<String, dynamic>>> byTerm = {};
      for (final term in _terms) {
        byTerm[term] = list.where((g) => g['term'] == term).toList();
      }
      if (mounted) setState(() { _gradesByTerm = byTerm; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.parentPrimary,
        title: Text('درجات ${widget.studentName}',
          style: AppFonts.heading3.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: AppFonts.tajawal(size: 13, weight: FontWeight.w600),
          tabs: _terms.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.parentPrimary))
        : TabBarView(
            controller: _tabController,
            children: _terms.map((term) => _buildTermView(term)).toList(),
          ),
    );
  }

  Widget _buildTermView(String term) {
    final grades = _gradesByTerm[term] ?? [];
    if (grades.isEmpty) return Center(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.grade_outlined, size: 56,
          color: AppColors.textSecondary.withValues(alpha: 0.4)),
        const SizedBox(height: 12),
        Text('لا توجد درجات لهذا الفصل',
          style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
      ],
    ));

    // تجميع حسب المادة
    final Map<String, List<Map<String, dynamic>>> bySubject = {};
    for (final g in grades) {
      final subName = (g['subjects'] as Map?)?['name'] ?? 'غير محدد';
      bySubject.putIfAbsent(subName, () => []).add(g);
    }

    return RefreshIndicator(
      onRefresh: _loadGrades,
      color: AppColors.parentPrimary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ملخص المتوسط العام
          _buildSummaryCard(grades),
          const SizedBox(height: 16),
          // كل مادة
          ...bySubject.entries.toList().asMap().entries.map((entry) =>
            FadeInUp(
              delay: Duration(milliseconds: entry.key * 80),
              child: _buildSubjectCard(entry.value.key, entry.value.value),
            )),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(List<Map<String, dynamic>> grades) {
    final scores = grades.map((g) => (g['score'] as num).toDouble()).toList();
    final avg = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a + b) / scores.length;
    final letter = avg >= 90 ? 'A' : avg >= 80 ? 'B'
        : avg >= 70 ? 'C' : avg >= 60 ? 'D' : 'F';
    final color = avg >= 90 ? AppColors.success : avg >= 70 ? AppColors.adminSecondary
        : avg >= 50 ? AppColors.warning : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.parentGradient,
        borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('المتوسط العام', style: AppFonts.caption.copyWith(color: Colors.white70)),
          Text('${avg.toStringAsFixed(1)}%',
            style: AppFonts.playfair(size: 32, color: Colors.white)),
          Text('${grades.length} درجة مُسجَّلة',
            style: AppFonts.caption.copyWith(color: Colors.white70)),
        ])),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle),
          child: Center(child: Text(letter,
            style: AppFonts.playfair(size: 28, color: Colors.white)))),
      ]),
    );
  }

  Widget _buildSubjectCard(String subjectName, List<Map<String, dynamic>> grades) {
    final scores = grades.map((g) => (g['score'] as num).toDouble()).toList();
    final avg = scores.isEmpty ? 0.0 : scores.reduce((a, b) => a + b) / scores.length;
    final color = avg >= 90 ? AppColors.success : avg >= 70 ? AppColors.adminSecondary
        : avg >= 50 ? AppColors.warning : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(
          color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 3))]),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(avg.toStringAsFixed(0),
            style: AppFonts.tajawal(size: 15, weight: FontWeight.bold, color: color)))),
        title: Text(subjectName, style: AppFonts.body.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('متوسط: ${avg.toStringAsFixed(1)}%',
          style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8)),
            child: Text(_getGradeLetter(avg),
              style: AppFonts.tajawal(size: 13, weight: FontWeight.bold, color: color))),
          const Icon(Icons.expand_more_rounded),
        ]),
        children: [
          const Divider(height: 1, indent: 16, endIndent: 16),
          ...grades.map((g) => _gradeRow(g)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _gradeRow(Map<String, dynamic> g) {
    final score  = (g['score'] as num).toDouble();
    final max    = (g['max_score'] as num?)?.toDouble() ?? 100;
    final pct    = score / max * 100;
    final type   = _typeNames[g['grade_type']] ?? g['grade_type'];
    final color  = pct >= 90 ? AppColors.success
        : pct >= 70 ? AppColors.adminSecondary
        : pct >= 50 ? AppColors.warning : AppColors.error;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        Expanded(child: Text(type,
          style: AppFonts.body.copyWith(color: AppColors.textSecondary))),
        Text('${score.toStringAsFixed(0)} / ${max.toStringAsFixed(0)}',
          style: AppFonts.tajawal(size: 14, weight: FontWeight.w600, color: color)),
        const SizedBox(width: 8),
        SizedBox(width: 50, child: LinearProgressIndicator(
          value: pct / 100,
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3))),
      ]),
    );
  }

  String _getGradeLetter(double avg) {
    if (avg >= 90) return 'A';
    if (avg >= 80) return 'B';
    if (avg >= 70) return 'C';
    if (avg >= 60) return 'D';
    return 'F';
  }
}
