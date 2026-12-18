import 'dart:convert';

import '../../../../domain/entities/cached_exam_attempt_entity.dart';
import '../validation/cached_exam_attempt_validator.dart';
import '../validation/exam_attempt_answer_validator.dart';
import '../validation/exam_attempt_identifier_validator.dart';
import 'exam_attempt_cache_fields.dart';

abstract final class CachedExamAttemptMapper {
  const CachedExamAttemptMapper._();

  static const String _isSubmissionStoppedKey = 'isSubmissionStopped';
  static const String _submissionStopCodeKey = 'submissionStopCode';
  static const String _submissionStopMessageKey = 'submissionStopMessage';

  static String encode(CachedExamAttemptEntity attempt) {
    return jsonEncode(toMap(attempt));
  }

  static CachedExamAttemptEntity decode(String encodedAttempt) {
    final decoded = jsonDecode(encodedAttempt);

    if (decoded is! Map) {
      _invalidData('Expected an exam attempt object.');
    }

    return fromMap(
      decoded.map<String, dynamic>(
        (key, value) => MapEntry(key.toString(), value),
      ),
    );
  }

  static Map<String, dynamic> toMap(CachedExamAttemptEntity attempt) {
    CachedExamAttemptValidator.validate(attempt);

    final normalizedAnswers = <String, int>{};

    for (final answer in attempt.selectedChoiceIndexes.entries) {
      final questionId = ExamAttemptIdentifierValidator.validate(answer.key);

      ExamAttemptAnswerValidator.validateRequiredChoiceIndex(answer.value);

      if (normalizedAnswers.containsKey(questionId)) {
        _invalidData('Duplicate answer for the same question.');
      }

      normalizedAnswers[questionId] = answer.value;
    }

    return <String, dynamic>{
      ExamAttemptCacheFields.resultId: ExamAttemptIdentifierValidator.validate(
        attempt.resultId,
      ),
      ExamAttemptCacheFields.examId: ExamAttemptIdentifierValidator.validate(
        attempt.examId,
      ),
      ExamAttemptCacheFields.questionIds: attempt.questionIds
          .map(ExamAttemptIdentifierValidator.validate)
          .toList(growable: false),
      ExamAttemptCacheFields.selectedChoiceIndexes: normalizedAnswers,
      ExamAttemptCacheFields.startedAt: attempt.startedAt
          .toUtc()
          .toIso8601String(),
      ExamAttemptCacheFields.expiresAt: attempt.expiresAt
          .toUtc()
          .toIso8601String(),
      ExamAttemptCacheFields.isTimeExpired: attempt.isTimeExpired,
      ExamAttemptCacheFields.isPendingSubmission: attempt.isPendingSubmission,
      _isSubmissionStoppedKey: attempt.isSubmissionStopped,
      _submissionStopCodeKey: attempt.submissionStopCode,
      _submissionStopMessageKey: attempt.submissionStopMessage,
      ExamAttemptCacheFields.updatedAt: attempt.updatedAt
          .toUtc()
          .toIso8601String(),
    };
  }

  static CachedExamAttemptEntity fromMap(Map<String, dynamic> data) {
    final attempt = CachedExamAttemptEntity(
      resultId: ExamAttemptIdentifierValidator.validate(
        _readString(data[ExamAttemptCacheFields.resultId]),
      ),
      examId: ExamAttemptIdentifierValidator.validate(
        _readString(data[ExamAttemptCacheFields.examId]),
      ),
      questionIds: List<String>.unmodifiable(
        _readQuestionIds(data[ExamAttemptCacheFields.questionIds]),
      ),
      selectedChoiceIndexes: Map<String, int>.unmodifiable(
        _readSelectedChoiceIndexes(
          data[ExamAttemptCacheFields.selectedChoiceIndexes],
        ),
      ),
      startedAt: _readDateTime(data[ExamAttemptCacheFields.startedAt]),
      expiresAt: _readDateTime(data[ExamAttemptCacheFields.expiresAt]),
      isTimeExpired: _readBool(data[ExamAttemptCacheFields.isTimeExpired]),
      isPendingSubmission: _readBool(
        data[ExamAttemptCacheFields.isPendingSubmission],
      ),
      isSubmissionStopped: data.containsKey(_isSubmissionStoppedKey)
          ? _readBool(data[_isSubmissionStoppedKey])
          : false,
      submissionStopCode: _readNullableString(data[_submissionStopCodeKey]),
      submissionStopMessage: _readNullableString(
        data[_submissionStopMessageKey],
      ),
      updatedAt: _readDateTime(data[ExamAttemptCacheFields.updatedAt]),
    );

    CachedExamAttemptValidator.validate(attempt);
    return attempt;
  }

  static List<String> _readQuestionIds(Object? value) {
    if (value is! List) {
      _invalidData('Expected a list of exam question IDs.');
    }

    final questionIds = value
        .map((id) => ExamAttemptIdentifierValidator.validate(_readString(id)))
        .toList(growable: false);

    if (questionIds.isEmpty ||
        questionIds.length != questionIds.toSet().length) {
      _invalidData('Expected a non-empty list of unique question IDs.');
    }

    return questionIds;
  }

  static Map<String, int> _readSelectedChoiceIndexes(Object? value) {
    if (value == null) {
      return <String, int>{};
    }

    if (value is! Map) {
      _invalidData('Expected a map of selected choice indexes.');
    }

    final selectedChoiceIndexes = <String, int>{};

    for (final entry in value.entries) {
      final questionId = ExamAttemptIdentifierValidator.validate(
        _readString(entry.key),
      );

      if (selectedChoiceIndexes.containsKey(questionId)) {
        _invalidData('Duplicate answer for the same question.');
      }

      final choiceIndex = _readInt(entry.value);
      ExamAttemptAnswerValidator.validateRequiredChoiceIndex(choiceIndex);
      selectedChoiceIndexes[questionId] = choiceIndex;
    }

    return selectedChoiceIndexes;
  }

  static String _readString(Object? value) {
    if (value is! String) {
      _invalidData('Expected a string.');
    }

    return value;
  }

  static String? _readNullableString(Object? value) {
    return value == null ? null : _readString(value);
  }

  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }

    if (value is num && value.isFinite && value == value.toInt()) {
      return value.toInt();
    }

    _invalidData('Expected an integer.');
  }

  static bool _readBool(Object? value) {
    if (value is! bool) {
      _invalidData('Expected a boolean.');
    }

    return value;
  }

  static DateTime _readDateTime(Object? value) {
    final dateTime = DateTime.tryParse(_readString(value));

    if (dateTime == null) {
      _invalidData('Expected a valid date and time.');
    }

    return dateTime.toUtc();
  }

  static Never _invalidData(String message) {
    throw FormatException(message);
  }
}
