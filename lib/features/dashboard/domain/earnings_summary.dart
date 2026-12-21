import '../../../core/database/app_database.dart';

class EarningsSummary {
  const EarningsSummary({
    required this.today,
    required this.week,
    required this.month,
  });

  factory EarningsSummary.from(List<Activity> activities, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final monthStart = DateTime(now.year, now.month);

    int totalSince(DateTime start) {
      return activities
          .where((a) =>
              !a.occurredOn.isBefore(start) && !a.occurredOn.isAfter(now))
          .fold(0, (sum, a) => sum + a.amount);
    }

    return EarningsSummary(
      today: totalSince(today),
      week: totalSince(weekStart),
      month: totalSince(monthStart),
    );
  }

  final int today;
  final int week;
  final int month;
}
