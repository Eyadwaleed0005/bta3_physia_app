import '../../domain/entities/notification_inbox_item_entity.dart';

enum NotificationDateGroup {
  today('اليوم'),
  yesterday('أمس'),
  twoDaysAgo('من يومين'),
  lastWeek('آخر أسبوع'),
  lastMonth('آخر شهر'),
  older('أقدم');

  const NotificationDateGroup(this.title);

  final String title;
}

Map<NotificationDateGroup, List<NotificationInboxItemEntity>>
groupNotificationsByDate(
  List<NotificationInboxItemEntity> items, {
  DateTime? now,
}) {
  final referenceDate = now ?? DateTime.now();
  final sortedItems = [...items]
    ..sort((first, second) => second.createdAt.compareTo(first.createdAt));

  final groups = <NotificationDateGroup, List<NotificationInboxItemEntity>>{};

  for (final item in sortedItems) {
    final days = _daysSince(item.createdAt, referenceDate);

    final group = switch (days) {
      <= 0 => NotificationDateGroup.today,
      1 => NotificationDateGroup.yesterday,
      2 => NotificationDateGroup.twoDaysAgo,
      <= 7 => NotificationDateGroup.lastWeek,
      <= 30 => NotificationDateGroup.lastMonth,
      _ => NotificationDateGroup.older,
    };

    groups.putIfAbsent(group, () => []).add(item);
  }

  return groups;
}

String formatNotificationAge(DateTime createdAt, {DateTime? now}) {
  final days = _daysSince(createdAt, now ?? DateTime.now());

  return days <= 0 ? 'اليوم' : 'من $days يوم';
}

int _daysSince(DateTime createdAt, DateTime now) {
  return _calendarDay(now).difference(_calendarDay(createdAt)).inDays;
}

DateTime _calendarDay(DateTime date) {
  final local = date.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
