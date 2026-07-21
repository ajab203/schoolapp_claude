import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'services/supabase_config.dart';
import 'services/offline_sync_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await SupabaseConfig.initialize();
  await Hive.initFlutter();
  await OfflineSyncManager.init();
  runApp(
    const ProviderScope(
      child: SchoolApp(),
    ),
  );
}