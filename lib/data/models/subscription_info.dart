/// Honest local calculation of FLEUVI's first 12-month free access window.
/// No billing, payment gateway, or automatic charges exist in Phase 7.
class SubscriptionInfo {
  const SubscriptionInfo({
    required this.freeStartDate,
    required this.freeEndDate,
    required this.daysRemaining,
  });

  final DateTime freeStartDate;
  final DateTime freeEndDate;
  final int daysRemaining;

  bool get isFreePeriodActive => daysRemaining > 0;

  factory SubscriptionInfo.fromStartDate(
    DateTime startDate, {
    DateTime? referenceDate,
  }) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(start.year + 1, start.month, start.day);
    final nowRaw = referenceDate ?? DateTime.now();
    final today = DateTime(nowRaw.year, nowRaw.month, nowRaw.day);
    final remaining = end.difference(today).inDays.clamp(0, 366);
    return SubscriptionInfo(
      freeStartDate: start,
      freeEndDate: end,
      daysRemaining: remaining,
    );
  }

  static String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
