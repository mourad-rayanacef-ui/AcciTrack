final class DeadlineCalculator {
  const DeadlineCalculator._();

  static DateTime? parseOccurredAt(Object? rawValue) {
    if (rawValue is DateTime) return rawValue;
    if (rawValue is! String) return null;
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return null;

    final iso = trimmed.contains(' ') && !trimmed.contains('T')
        ? trimmed.replaceFirst(' ', 'T')
        : trimmed;
    return DateTime.tryParse(iso);
  }

  static DateTime computeDeadline({
    required DateTime occurredAt,
    int declarationDeadlineDays = 7,
  }) {
    return occurredAt.add(Duration(days: declarationDeadlineDays));
  }

  static int daysRemaining({
    required DateTime occurredAt,
    required DateTime now,
    int declarationDeadlineDays = 7,
  }) {
    final deadline = computeDeadline(
      occurredAt: occurredAt,
      declarationDeadlineDays: declarationDeadlineDays,
    );
    final todayDate = DateTime.utc(now.year, now.month, now.day);
    final deadlineDate = DateTime.utc(
      deadline.year,
      deadline.month,
      deadline.day,
    );
    return deadlineDate.difference(todayDate).inDays;
  }
}
