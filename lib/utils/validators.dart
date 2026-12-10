/// Form validators for the wazifa form. Each returns a Bangla error message,
/// or `null` when the value is valid. Pure functions so they can be unit-tested.
library;

import 'package:flutter/widgets.dart' show StringCharacters;

import 'bangla.dart';

const int nameMaxLength = 40;
const int targetMin = 1;
const int targetMax = 1000000;
const int periodMin = 1;
const int periodMax = 365;
const int meaningMaxLength = 200;

/// Arabic letters (incl. extended letters and alef wasla), harakat, superscript
/// alef, tatweel, Quranic small marks, and whitespace. No digits or
/// punctuation.
final RegExp _arabicOnly = RegExp(
  r'^[ؠ-ٰٟ-ۓە-ۭۺ-ۿ\s]+$',
);

String? validateName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'নাম লিখুন';
  // Count user-visible letters, so Bangla conjuncts count as one.
  if (v.characters.length > nameMaxLength) {
    return 'নাম সর্বোচ্চ ${bn(nameMaxLength)} অক্ষরের হতে পারে';
  }
  return null;
}

String? validateArabic(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return null; // optional
  if (!_arabicOnly.hasMatch(v)) return 'শুধু আরবি অক্ষর লিখুন';
  return null;
}

String? validateMeaning(String? value) {
  final v = value?.trim() ?? '';
  if (v.characters.length > meaningMaxLength) {
    return 'অর্থ সর্বোচ্চ ${bn(meaningMaxLength)} অক্ষরের হতে পারে';
  }
  return null;
}

String? validateTarget(String? value) => _validateRange(
      value,
      label: 'লক্ষ্য',
      min: targetMin,
      max: targetMax,
    );

String? validatePeriod(String? value) => _validateRange(
      value,
      label: 'দিন',
      min: periodMin,
      max: periodMax,
    );

String? _validateRange(
  String? value, {
  required String label,
  required int min,
  required int max,
}) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) return '$label লিখুন';
  final n = parseBnInt(raw);
  if (n == null) return '$label শুধু সংখ্যায় লিখুন';
  if (n < min || n > max) {
    return '$label ${bnNum(min)} থেকে ${bnNum(max)} এর মধ্যে হতে হবে';
  }
  return null;
}
