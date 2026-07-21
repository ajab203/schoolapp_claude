import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:school_app/services/supabase_config.dart';

class OfflineSyncManager {
  static const _attendanceBox = 'attendance_offline';

  static Future<void> init() async {
    await Hive.openBox<Map>(_attendanceBox);
  }

  Future<void> saveAttendanceLocally(Map<String, dynamic> data) async {
    final box = Hive.box<Map>(_attendanceBox);
    final key = '${data['student_id']}_${data['date']}_${data['subject_id'] ?? 'general'}';
    await box.put(key, data);
    if (await _isConnected()) await triggerSync();
  }

  Future<void> triggerSync() async {
    final box = Hive.box<Map>(_attendanceBox);
    if (box.isEmpty) return;
    final records = Map<dynamic, Map>.from(box.toMap());
    for (final entry in records.entries) {
      try {
        await SupabaseConfig.client
            .from('attendance_records')
            .upsert(Map<String, dynamic>.from(entry.value));
        await box.delete(entry.key);
      } catch (e) {
        debugPrint('خطأ في مزامنة الحضور: $e');
      }
    }
  }

  void listenForConnectivity() {
    Connectivity().onConnectivityChanged.listen((results) async {
      final connected = results.any((r) => r != ConnectivityResult.none);
      if (connected) await triggerSync();
    });
  }

  Future<bool> _isConnected() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  int get pendingCount {
    if (!Hive.isBoxOpen(_attendanceBox)) return 0;
    return Hive.box<Map>(_attendanceBox).length;
  }
}
