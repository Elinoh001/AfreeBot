import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final activitiesProvider = StreamProvider<List<Activity>>(
  (ref) => ref.watch(databaseProvider).watchActivities(),
);
