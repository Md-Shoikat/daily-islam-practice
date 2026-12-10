/// Helpers for showing numbers and dates in Bangla.
library;

const List<String> _bnDigits = [
  '০',
  '১',
  '২',
  '৩',
  '৪',
  '৫',
  '৬',
  '৭',
  '৮',
  '৯',
];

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
String bn(Object value) => value.toString().replaceAllMapped(
  _asciiDigit,
  (m) => _bnDigits[m[0]!.codeUnitAt(0) - 48],
);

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
  _bnDigit,
  (m) => String.fromCharCode(48 + _bnDigits.indexOf(m[0]!)),
);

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

/// 12-hour Bangla time with a time-of-day word: `ভোর ৫:০৮`, `সন্ধ্যা ৫:১৩`.
/// Uses the wall-clock hour/minute of [t] as given (no zone conversion).
String bnTime(DateTime t) {
  final h = t.hour;
  final period = switch (h) {
    >= 3 && < 6 => 'ভোর',
    >= 6 && < 11 => 'সকাল',
    >= 11 && < 15 => 'দুপুর',
    >= 15 && < 17 => 'বিকাল',
    >= 17 && < 19 => 'সন্ধ্যা',
    _ => 'রাত',
  };
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$period ${bn(h12)}:${bn(t.minute.toString().padLeft(2, '0'))}';
}

/// "৩০ মিনিট", "১ ঘণ্টা", "১ ঘণ্টা ৩০ মিনিট".
String bnMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return [if (h > 0) '${bn(h)} ঘণ্টা', if (m > 0) '${bn(m)} মিনিট'].join(' ');
}
