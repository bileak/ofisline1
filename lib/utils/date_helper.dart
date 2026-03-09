import 'package:cloud_firestore/cloud_firestore.dart';

class DateHelper {
  static DateTime parseDate(dynamic date) {
    if (date == null) return DateTime.now();

    if (date is DateTime) {
      return date;
    } else if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return DateTime.parse(date);
    } else {
      return DateTime.now();
    }
  }

  static dynamic toFirestoreDate(DateTime? date) {
    if (date == null) return null;
    return Timestamp.fromDate(date);
  }
}