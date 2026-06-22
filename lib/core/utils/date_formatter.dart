extension DateFormatter on DateTime {
  String toMatchTime() {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String toShortDate() {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[month - 1]} $day';
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  String toRelativeLabel() {
    if (isToday) return 'Today';
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    if (year == tomorrow.year && month == tomorrow.month && day == tomorrow.day) {
      return 'Tomorrow';
    }
    return toShortDate();
  }
}
