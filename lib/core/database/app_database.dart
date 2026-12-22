import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/activities/domain/activity_category.dart';

part 'app_database.g.dart';

class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get occurredOn => dateTime()();
  TextColumn get category => textEnum<ActivityCategory>()();
  IntColumn get amount => integer()();
  TextColumn get currency => text().withDefault(const Constant('MGA'))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get note => text().nullable()();
}

@DriftDatabase(tables: [Activities])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'afreebot'));

  @override
  int get schemaVersion => 1;

  Stream<List<Activity>> watchActivities() {
    return (select(activities)
          ..orderBy([
            (row) => OrderingTerm.desc(row.occurredOn),
            (row) => OrderingTerm.desc(row.id),
          ]))
        .watch();
  }

  Future<int> addActivity({
    required DateTime occurredOn,
    required ActivityCategory category,
    required int amount,
    String? note,
  }) {
    return into(activities).insert(
      ActivitiesCompanion.insert(
        occurredOn: occurredOn,
        category: category,
        amount: amount,
        note: Value(note),
      ),
    );
  }

  Future<void> deleteActivity(int id) async {
    await (delete(activities)..where((row) => row.id.equals(id))).go();
  }
}
