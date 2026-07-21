import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/supabase_config.dart';

class StudentScheduleScreen extends ConsumerStatefulWidget {
  const StudentScheduleScreen({super.key});

  @override
  ConsumerState<StudentScheduleScreen> createState() => _StudentScheduleScreenState();
}

class _StudentScheduleScreenState extends ConsumerState<StudentScheduleScreen> {
  List<Map<String, dynamic>> _schedule = [];
  bool _isLoading = true;
  String? _error;

  static const _dayNames = {
    0: 'الأحد', 1: 'الإثنين', 2: 'الثلاثاء',
    3: 'الأربعاء', 4: 'الخميس',
  };

  static const _dayNamesShort = {
    0: 'أحد', 1: 'إثن', 2: 'ثلاث', 3: 'أربع', 4: 'خميس',
  };

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    try {
      final profile = await ref.read(authServiceProvider).getCurrentProfile();
      if (profile == null) return;

      final student = await SupabaseConfig.client
          .from('students')
          .select('id, class_id')
          .eq('profile_id', profile['id'])
          .maybeSingle();

      if (student == null || student['class_id'] == null) {
        if (mounted) setState(() { _isLoading = false; _error = 'لم يتم ربطك بفصل دراسي بعد'; });
        return;
      }

      final data = await SupabaseConfig.client
          .from('timetable')
          .select('*, subjects(name)')
          .eq('class_id', student['class_id'])
          .eq('school_id', profile['school_id'])
          .order('day_of_week', ascending: true)
          .order('period_number', ascending: true);

      if (mounted) setState(() {
        _schedule = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = 'حدث خطأ أثناء تحميل الجدول'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.studentPrimary,
        title: Text('الجدول الدراسي',
            style: AppFonts.heading3.copyWith(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.studentPrimary))
          : _error != null
              ? _buildError()
              : _buildSchedule(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.schedule_outlined, size: 64,
            color: AppColors.textSecondary),
        const SizedBox(height: 12),
        Text(_error!, style: AppFonts.body.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () { setState(() { _isLoading = true; _error = null; }); _loadSchedule(); },
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          label: Text('إعادة المحاولة',
              style: AppFonts.button.copyWith(color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.studentPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        ),
      ]),
    );
  }

  Widget _buildSchedule() {
    final Map<int, List<Map<String, dynamic>>> byDay = {};
    for (final entry in _schedule) {
      final day = entry['day_of_week'] as int? ?? 0;
      byDay.putIfAbsent(day, () => []).add(entry);
    }

    final Set<int> allPeriods = {};
    final Map<String, int> periodTimes = {};
    for (final entry in _schedule) {
      final p = entry['period_number'] as int? ?? 1;
      allPeriods.add(p);
      periodTimes['$p'] = _formatTime(entry['start_time']);
    }
    final sortedPeriods = allPeriods.toList()..sort();
    final sortedDays = byDay.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadSchedule,
      color: AppColors.studentPrimary,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(children: [
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.studentPrimary, AppColors.studentSecondary],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 32),
                const SizedBox(height: 6),
                Text('الجدول الأسبوعي',
                    style: AppFonts.tajawal(size: 18, weight: FontWeight.bold, color: Colors.white)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Colors.white,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(AppColors.studentLight),
                    columnSpacing: 12,
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 72,
                    columns: [
                      const DataColumn(label: Text('الحصة',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                      ...sortedDays.map((day) => DataColumn(
                          label: Text(_dayNamesShort[day] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold)))),
                    ],
                    rows: sortedPeriods.map((period) {
                      return DataRow(cells: [
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('$period',
                                style: AppFonts.tajawal(size: 13, weight: FontWeight.bold, color: AppColors.studentPrimary)),
                            Text(periodTimes['$period'] ?? '',
                                style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
                          ]),
                        )),
                        ...sortedDays.map((day) {
                          final entries = byDay[day]?.where((e) => e['period_number'] == period).toList() ?? [];
                          final entry = entries.isNotEmpty ? entries.first : null;
                          if (entry == null) {
                            return const DataCell(Text('—',
                                style: TextStyle(color: Color(0xFFD0D0D0))));
                          }
                          final subjectName = (entry['subjects'] as Map?)?['name'] as String? ?? 'مادة';
                          final room = entry['room'] as String?;
                          return DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.studentLight.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(subjectName,
                                    style: AppFonts.tajawal(size: 12, weight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis),
                                if (room != null && room.isNotEmpty)
                                  Text('($room)',
                                      style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
                              ]),
                            ),
                          );
                        }),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('الأيام: الأحد → الخميس',
              style: AppFonts.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  String _formatTime(dynamic time) {
    if (time == null) return '';
    final str = time.toString();
    if (str.length >= 5) return str.substring(0, 5);
    return str;
  }
}

class FadeInDown extends StatelessWidget {
  final Widget child;
  const FadeInDown({super.key, required this.child});
  @override
  Widget build(BuildContext context) => child;
}

class FadeInUp extends StatelessWidget {
  final Widget child;
  final Duration delay;
  const FadeInUp({super.key, required this.child, this.delay = Duration.zero});
  @override
  Widget build(BuildContext context) => child;
}
