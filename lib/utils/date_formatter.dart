// lib/utils/date_formatter.dart
class DateFormatter {
  static String formatForApi(DateTime date) {
    // Convert to UTC and format as YYYY-MM-DD
    final utcDate = date.toUtc();
    return '${utcDate.year}-${utcDate.month.toString().padLeft(2, '0')}-${utcDate.day.toString().padLeft(2, '0')}';
  }

  static String formatForApiWithTime(DateTime date) {
    // Convert to UTC and format as ISO 8601
    return date.toUtc().toIso8601String();
  }

  static DateTime parseFromApi(String dateString) {
    // Parse and ensure UTC
    return DateTime.parse(dateString).toUtc();
  }
}