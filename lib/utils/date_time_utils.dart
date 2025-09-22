class DateTimeUtils {
  static DateTime parseToUtc(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);

      // Always convert to UTC regardless of input
      return dateTime.toUtc();
    } catch (e) {
      print('Error parsing date: $dateString, error: $e');
      return DateTime.now().toUtc();
    }
  }

  static dynamic convertJsonDates(dynamic data) {
    if (data is Map<String, dynamic>) {
      return _convertMapDates(data);
    } else if (data is List) {
      return _convertListDates(data);
    } else if (data is String && _isDateString(data)) {
      return parseToUtc(data);
    }
    return data;
  }

  static Map<String, dynamic> _convertMapDates(Map<String, dynamic> json) {
    final converted = <String, dynamic>{};

    json.forEach((key, value) {
      if (value is String && _isDateString(value)) {
        converted[key] = parseToUtc(value);
      } else if (value is Map<String, dynamic>) {
        converted[key] = _convertMapDates(value);
      } else if (value is List) {
        converted[key] = _convertListDates(value);
      } else {
        converted[key] = value;
      }
    });

    return converted;
  }

  static List _convertListDates(List list) {
    return list.map((item) {
      if (item is Map<String, dynamic>) {
        return _convertMapDates(item);
      } else if (item is List) {
        return _convertListDates(item);
      } else if (item is String && _isDateString(item)) {
        return parseToUtc(item);
      }
      return item;
    }).toList();
  }

  static bool _isDateString(String value) {
    // Simple pattern matching for common date formats
    return RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value) ||
        value.contains('T') && RegExp(r'\d{2}:\d{2}:\d{2}').hasMatch(value);
  }

  // Helper method to format DateTime for display while keeping internal storage as UTC
  static String formatForDisplay(DateTime dateTime, {bool includeTime = false}) {
    final local = dateTime.toLocal();
    if (includeTime) {
      return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    } else {
      return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    }
  }
}