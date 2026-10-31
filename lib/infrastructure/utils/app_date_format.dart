/// Centralized date and time formatting utility for the Subsyra platform.
///
/// Standardizes date-time presentation across all screens and UI components:
/// - Date format: `dd.MM.yyyy` (e.g. `24.10.2026`)
/// - DateTime format: `dd.MM.yyyy, h:mm a` (e.g. `24.10.2026, 7:30 AM`)
abstract final class AppDateFormat {
  /// Formats a [DateTime] into standard date format: `dd.MM.yyyy` (e.g. `24.10.2026`).
  ///
  /// Returns [fallback] if [dateTime] is null.
  static String formatDate(DateTime? dateTime, {String fallback = '—'}) {
    if (dateTime == null) return fallback;
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    return '$day.$month.$year';
  }

  /// Formats a [DateTime] into standard date and time format:
  /// `dd.MM.yyyy, h:mm a` (e.g. `24.10.2026, 7:30 AM`).
  ///
  /// Returns [fallback] if [dateTime] is null.
  static String formatDateTime(DateTime? dateTime, {String fallback = '—'}) {
    if (dateTime == null) return fallback;
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();

    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$day.$month.$year, $hour:$minute $period';
  }

  /// Formats a start and end [DateTime] into a range string:
  /// `dd.MM.yyyy → dd.MM.yyyy` (e.g. `10.10.2026 → 10.11.2026`).
  static String formatDateRange(
    DateTime? start,
    DateTime? end, {
    String separator = ' → ',
    String fallback = '—',
  }) {
    if (start == null && end == null) return fallback;
    if (start != null && end == null) return formatDate(start);
    if (start == null && end != null) return formatDate(end);
    return '${formatDate(start)}$separator${formatDate(end)}';
  }

  /// Parses a string representation of a date and formats it to `dd.MM.yyyy`.
  ///
  /// If the input is already formatted or cannot be parsed, returns the original input or fallback.
  static String formatDateFromString(String? input, {String fallback = '—'}) {
    if (input == null || input.trim().isEmpty) return fallback;
    final trimmed = input.trim();
    final parsed = tryParse(trimmed);
    if (parsed != null) {
      return formatDate(parsed, fallback: fallback);
    }
    return trimmed;
  }

  /// Parses a string representation of a date/time and formats it to `dd.MM.yyyy, h:mm a`.
  ///
  /// If the input cannot be parsed, returns the original input or fallback.
  static String formatDateTimeFromString(
    String? input, {
    String fallback = '—',
  }) {
    if (input == null || input.trim().isEmpty) return fallback;
    final trimmed = input.trim();
    final parsed = tryParse(trimmed);
    if (parsed != null) {
      return formatDateTime(parsed, fallback: fallback);
    }
    return trimmed;
  }

  /// Tries to parse a date string supporting ISO-8601, `dd.MM.yyyy`, `dd/MM/yyyy`,
  /// `dd-MM-yyyy`, and common timestamp representations.
  static DateTime? tryParse(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final trimmed = input.trim();

    // 1. Try standard ISO-8601 parser
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    // 2. Extract date portion and optional time portion
    final spaceParts = trimmed.split(RegExp(r'\s+'));
    final datePart = spaceParts.first.replaceAll(',', '');

    final delimiterMatch = RegExp(r'[./\-]').firstMatch(datePart);
    if (delimiterMatch != null) {
      final delimiter = delimiterMatch.group(0)!;
      final tokens = datePart.split(delimiter);

      if (tokens.length >= 3) {
        final t0 = int.tryParse(tokens[0]);
        final t1 = int.tryParse(tokens[1]);
        final t2 = int.tryParse(tokens[2]);

        if (t0 != null && t1 != null && t2 != null) {
          int year;
          int month;
          int day;

          if (t0 > 1000) {
            // yyyy.MM.dd
            year = t0;
            month = t1;
            day = t2;
          } else {
            // dd.MM.yyyy or dd.MM.yy
            day = t0;
            month = t1;
            year = t2 < 100 ? (2000 + t2) : t2;
          }

          int hour = 0;
          int minute = 0;

          if (spaceParts.length > 1) {
            final timePart = spaceParts.sublist(1).join(' ').trim();
            final isPm = timePart.toUpperCase().contains('PM');
            final isAm = timePart.toUpperCase().contains('AM');

            final cleanTime = timePart.replaceAll(RegExp(r'[APMapm\s]'), '');
            final timeTokens = cleanTime.split(':');
            if (timeTokens.isNotEmpty) {
              final parsedHour = int.tryParse(timeTokens[0]) ?? 0;
              final parsedMinute = timeTokens.length > 1
                  ? (int.tryParse(timeTokens[1]) ?? 0)
                  : 0;

              if (isPm && parsedHour < 12) {
                hour = parsedHour + 12;
              } else if (isAm && parsedHour == 12) {
                hour = 0;
              } else {
                hour = parsedHour;
              }
              minute = parsedMinute;
            }
          }

          return DateTime(year, month, day, hour, minute);
        }
      }
    }

    return null;
  }
}

/// Extension on [DateTime] for fluent date formatting.
extension AppDateTimeFormatting on DateTime {
  /// Formats this [DateTime] to `dd.MM.yyyy` (e.g. `24.10.2026`).
  String toAppDate() => AppDateFormat.formatDate(this);

  /// Formats this [DateTime] to `dd.MM.yyyy, h:mm a` (e.g. `24.10.2026, 7:30 AM`).
  String toAppDateTime() => AppDateFormat.formatDateTime(this);
}

/// Extension on nullable [DateTime?] for fluent date formatting.
extension AppNullableDateTimeFormatting on DateTime? {
  /// Formats this nullable [DateTime?] to `dd.MM.yyyy` or [fallback] if null.
  String toAppDate({String fallback = '—'}) =>
      AppDateFormat.formatDate(this, fallback: fallback);

  /// Formats this nullable [DateTime?] to `dd.MM.yyyy, h:mm a` or [fallback] if null.
  String toAppDateTime({String fallback = '—'}) =>
      AppDateFormat.formatDateTime(this, fallback: fallback);
}
