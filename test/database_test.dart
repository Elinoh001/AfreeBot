import 'package:afreebot/core/database/app_database.dart';
import 'package:afreebot/features/activities/domain/activity_category.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ajoute puis supprime une activité', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final id = await database.addActivity(
      occurredOn: DateTime(2026, 12, 21),
      category: ActivityCategory.videos,
      amount: 5000,
    );
    final rows = await database.watchActivities().first;
    expect(rows.single.amount, 5000);
    expect(rows.single.currency, 'MGA');

    await database.deleteActivity(id);
    expect(await database.watchActivities().first, isEmpty);
  });
}
