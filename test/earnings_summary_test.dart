import 'package:afreebot/core/database/app_database.dart';
import 'package:afreebot/features/activities/domain/activity_category.dart';
import 'package:afreebot/features/dashboard/domain/earnings_summary.dart';
import 'package:flutter_test/flutter_test.dart';

Activity _activity(DateTime date, int amount) => Activity(
      id: amount,
      occurredOn: date,
      category: ActivityCategory.shorts,
      amount: amount,
      currency: 'MGA',
      source: 'manual',
    );

void main() {
  test('totaux du jour, de la semaine et du mois', () {
    final summary = EarningsSummary.from([
      _activity(DateTime(2026, 12, 23), 100),
      _activity(DateTime(2026, 12, 21), 200),
      _activity(DateTime(2026, 12, 20), 400),
      _activity(DateTime(2026, 11, 30), 800),
    ], DateTime(2026, 12, 23, 15));

    expect(summary.today, 100);
    expect(summary.week, 300);
    expect(summary.month, 700);
  });
}
