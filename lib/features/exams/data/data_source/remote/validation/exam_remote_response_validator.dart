import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract final class ExamRemoteResponseValidator {
  const ExamRemoteResponseValidator._();

  static Map<String, dynamic> readMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map<String, dynamic>(
        (key, item) => MapEntry(key.toString(), item),
      );
    }

    _invalidResponse('Expected a map.');
  }

  static List<dynamic> readList(Object? value) {
    if (value is List) {
      return value;
    }

    _invalidResponse('Expected a list.');
  }

  static String readRequiredString(Object? value) {
    final normalizedValue = readNullableString(value);

    if (normalizedValue == null) {
      _invalidResponse('Expected a non-empty string.');
    }

    return normalizedValue;
  }

  static String? readNullableString(Object? value) {
    final normalizedValue = value?.toString().trim() ?? '';
    return normalizedValue.isEmpty ? null : normalizedValue;
  }

  static int readInt(Object? value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      if (!value.isFinite || value != value.toInt()) {
        _invalidResponse('Expected a whole number.');
      }

      return value.toInt();
    }

    final parsedValue = int.tryParse(value?.toString() ?? '');

    if (parsedValue == null) {
      _invalidResponse('Expected an integer.');
    }

    return parsedValue;
  }

  static int? readNullableInt(Object? value) {
    return value == null ? null : readInt(value);
  }

  static DateTime readRequiredDateTime(Object? value) {
    final dateTime = readDateTime(value);

    if (dateTime == null) {
      _invalidResponse('Expected a valid date and time.');
    }

    return dateTime;
  }

  static DateTime? readDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate().toUtc();
    }

    if (value is DateTime) {
      return value.toUtc();
    }

    if (value is String) {
      return DateTime.tryParse(value)?.toUtc();
    }

    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }

    if (value is Map) {
      final timestampData = readMap(value);
      final seconds = timestampData['_seconds'] ?? timestampData['seconds'];
      final nanoseconds =
          timestampData['_nanoseconds'] ?? timestampData['nanoseconds'] ?? 0;

      if (seconds is num && nanoseconds is num) {
        final microseconds =
            seconds.toInt() * Duration.microsecondsPerSecond +
            nanoseconds.toInt() ~/ 1000;

        return DateTime.fromMicrosecondsSinceEpoch(microseconds, isUtc: true);
      }
    }

    return null;
  }

  static void ensureQuestionIsSafe(Map<String, dynamic> questionData) {
    if (questionData.containsKey(FirestoreFields.correctOption)) {
      _invalidResponse('A student question contains the correct answer.');
    }
  }

  static void ensurePositive(int value) {
    if (value <= 0) {
      _invalidResponse('Expected a positive integer.');
    }
  }

  static void ensureNotNegative(int value) {
    if (value < 0) {
      _invalidResponse('Expected a non-negative integer.');
    }
  }

  static Never _invalidResponse(String message) {
    throw FormatException(message);
  }
}
