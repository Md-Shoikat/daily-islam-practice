/// Helpers for showing numbers and dates in Bangla.
library;

const List<String> _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

const List<String> bnMonths = [
  'জানুয়ারি',
  'ফেব্রুয়ারি',
  'মার্চ',
  'এপ্রিল',
  'মে',
  'জুন',
  'জুলাই',
  'আগস্ট',
  'সেপ্টেম্বর',
  'অক্টোবর',
  'নভেম্বর',
  'ডিসেম্বর',
];

final RegExp _asciiDigit = RegExp(r'[0-9]');
final RegExp _bnDigit = RegExp(r'[০-৯]');

/// Replaces ASCII digits in [value] with Bangla digits. `bn(123)` → `১২৩`.
String bn(Object value) => value
    .toString()
    .replaceAllMapped(_asciiDigit, (m) => _bnDigits[m[0]!.codeUnitAt(0) - 48]);

/// Formats an integer with South Asian grouping (১,০০,০০০) in Bangla digits.
String bnNum(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    grouped = '${parts.join(',')},$last3';
  }
  return bn(negative ? '-$grouped' : grouped);
}

/// Converts Bangla digits in [input] to ASCII so it can be parsed.
String toAsciiDigits(String input) => input.replaceAllMapped(
    _bnDigit, (m) => String.fromCharCode(48 + _bnDigits.indexOf(m[0]!)));

/// Parses an integer typed with either ASCII or Bangla digits.
int? parseBnInt(String input) =>
    int.tryParse(toAsciiDigits(input.trim()).replaceAll(',', ''));

/// `১০ ডিসেম্বর ২০২৬`
String bnDate(DateTime date) =>
    '${bn(date.day)} ${bnMonths[date.month - 1]} ${bn(date.year)}';

/// Weekday names indexed by `DateTime.weekday - 1` (Monday first).
const List<String> bnWeekdays = [
  'সোমবার',
  'মঙ্গলবার',
  'বুধবার',
  'বৃহস্পতিবার',
  'শুক্রবার',
  'শনিবার',
  'রবিবার',
];

/// `বুধবার, ১০ ডিসেম্বর ২০২৬`
String bnDateWithWeekday(DateTime date) =>
    '${bnWeekdays[date.weekday - 1]}, ${bnDate(date)}';
