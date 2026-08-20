import 'package:cloud_firestore/cloud_firestore.dart';

extension DocumentSnapshotX on DocumentSnapshot<Map<String, dynamic>> {
  String string(String key, [String fallback = '']) => (data()?[key] ?? fallback).toString();
  bool boolean(String key, [bool fallback = false]) => data()?[key] is bool ? data()![key] as bool : fallback;
  num number(String key, [num fallback = 0]) => data()?[key] is num ? data()![key] as num : fallback;
  DateTime? date(String key) {
    final value = data()?[key];
    return value is Timestamp ? value.toDate() : null;
  }
}

String formatDate(DateTime? date) {
  if (date == null) return '—';
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}
