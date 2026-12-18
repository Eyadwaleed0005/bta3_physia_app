import 'dart:convert';

import 'package:bta3_physia/core/cache/shared_preferences/shared_preference_keys.dart';
import 'package:bta3_physia/core/cache/shared_preferences/shared_preferences.dart';

import '../../../domain/entities/cached_exam_attempt_entity.dart';
import 'exam_attempt_cache_data_source.dart';
import 'mappers/cached_exam_attempt_mapper.dart';
import 'validation/exam_attempt_answer_validator.dart';
import 'validation/exam_attempt_identifier_validator.dart';

class SharedPreferencesExamAttemptCacheDataSource
    implements ExamAttemptCacheDataSource {
  static Future<void> _writeQueue = Future<void>.value();

  @override
  Future<CachedExamAttemptEntity?> getAttempt({
    required String resultId,
  }) async {
    final id = ExamAttemptIdentifierValidator.validate(resultId);
    final encoded = await SharedPreferencesHelper.getString(
      key: SharedPreferenceKeys.examAttempt(id),
    );

    if (encoded == null || encoded.trim().isEmpty) return null;

    return CachedExamAttemptMapper.decode(encoded);
  }

  @override
  Future<List<CachedExamAttemptEntity>> getAllAttempts() async {
    final resultIds = await _getAttemptIds();
    final attempts = <CachedExamAttemptEntity>[];

    for (final resultId in resultIds) {
      final attempt = await getAttempt(resultId: resultId);
      if (attempt != null) attempts.add(attempt);
    }

    attempts.sort(
      (first, second) => first.updatedAt.compareTo(second.updatedAt),
    );
    return List<CachedExamAttemptEntity>.unmodifiable(attempts);
  }

  @override
  Future<List<CachedExamAttemptEntity>> getPendingSubmissions() async {
    final attempts = await getAllAttempts();

    return List<CachedExamAttemptEntity>.unmodifiable(
      attempts.where(
        (attempt) =>
            attempt.isPendingSubmission && !attempt.isSubmissionStopped,
      ),
    );
  }

  @override
  Future<void> saveAttempt({required CachedExamAttemptEntity attempt}) {
    return _enqueueWrite(() async {
      final id = ExamAttemptIdentifierValidator.validate(attempt.resultId);
      final existing = await getAttempt(resultId: id);
      var attemptToSave = attempt;

      if (existing != null && existing.isSubmissionStopped) {
        if (_hasStopError(existing) ||
            !attempt.isSubmissionStopped ||
            !_hasStopError(attempt)) {
          return;
        }

        if (existing.examId.trim() != attempt.examId.trim()) {
          throw const FormatException(
            'The cached attempt belongs to another exam.',
          );
        }

        attemptToSave = existing.copyWith(
          isSubmissionStopped: true,
          isPendingSubmission: false,
          submissionStopCode: attempt.submissionStopCode,
          submissionStopMessage: attempt.submissionStopMessage,
          updatedAt: DateTime.now().toUtc(),
        );
      }

      final encoded = CachedExamAttemptMapper.encode(attemptToSave);
      final resultIds = await _getAttemptIds();

      if (!resultIds.contains(id)) {
        resultIds.add(id);
        await _saveAttemptIds(resultIds);
      }

      await SharedPreferencesHelper.saveString(
        key: SharedPreferenceKeys.examAttempt(id),
        value: encoded,
        verifySuccess: true,
      );
    });
  }

  @override
  Future<void> saveAnswer({
    required String resultId,
    required String questionId,
    required int? selectedChoiceIndex,
  }) {
    return _enqueueWrite(() async {
      final id = ExamAttemptIdentifierValidator.validate(resultId);
      final normalizedQuestionId = ExamAttemptIdentifierValidator.validate(
        questionId,
      );
      final attempt = await _requireAttempt(id);

      ExamAttemptAnswerValidator.validateAnswerEditing(
        attempt: attempt,
        questionId: normalizedQuestionId,
        selectedChoiceIndex: selectedChoiceIndex,
      );

      final updatedAnswers = Map<String, int>.of(attempt.selectedChoiceIndexes);

      if (selectedChoiceIndex == null) {
        updatedAnswers.remove(normalizedQuestionId);
      } else {
        updatedAnswers[normalizedQuestionId] = selectedChoiceIndex;
      }

      await _writeAttempt(
        id,
        attempt.copyWith(
          selectedChoiceIndexes: Map<String, int>.unmodifiable(updatedAnswers),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    });
  }

  @override
  Future<void> markPendingSubmission({
    required String resultId,
    required bool isTimeExpired,
  }) {
    return _enqueueWrite(() async {
      final id = ExamAttemptIdentifierValidator.validate(resultId);
      final attempt = await _requireAttempt(id);

      if (attempt.isSubmissionStopped) return;

      await _writeAttempt(
        id,
        attempt.copyWith(
          isTimeExpired: isTimeExpired || attempt.isTimeExpired,
          isPendingSubmission: true,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
    });
  }

  @override
  Future<void> clearAttempt({required String resultId}) {
    return _enqueueWrite(() async {
      final id = ExamAttemptIdentifierValidator.validate(resultId);
      final key = SharedPreferenceKeys.examAttempt(id);

      if (await SharedPreferencesHelper.containsKey(key: key)) {
        await SharedPreferencesHelper.removeData(key: key, verifySuccess: true);
      }

      final resultIds = await _getAttemptIds();
      if (resultIds.remove(id)) {
        await _saveAttemptIds(resultIds);
      }
    });
  }

  bool _hasStopError(CachedExamAttemptEntity attempt) {
    final code = attempt.submissionStopCode?.trim() ?? '';
    final message = attempt.submissionStopMessage?.trim() ?? '';
    return code.isNotEmpty && message.isNotEmpty;
  }

  Future<CachedExamAttemptEntity> _requireAttempt(String resultId) async {
    final attempt = await getAttempt(resultId: resultId);

    if (attempt == null) {
      throw StateError('Cached exam attempt not found.');
    }

    return attempt;
  }

  Future<void> _writeAttempt(String resultId, CachedExamAttemptEntity attempt) {
    return SharedPreferencesHelper.saveString(
      key: SharedPreferenceKeys.examAttempt(resultId),
      value: CachedExamAttemptMapper.encode(attempt),
      verifySuccess: true,
    );
  }

  Future<List<String>> _getAttemptIds() async {
    final encoded = await SharedPreferencesHelper.getString(
      key: SharedPreferenceKeys.examAttemptIds,
    );

    if (encoded == null || encoded.trim().isEmpty) return <String>[];

    final decoded = jsonDecode(encoded);

    if (decoded is! List) {
      throw const FormatException(
        'Expected a list of cached exam attempt IDs.',
      );
    }

    return decoded
        .map(
          (value) =>
              ExamAttemptIdentifierValidator.validate(value?.toString() ?? ''),
        )
        .toSet()
        .toList();
  }

  Future<void> _saveAttemptIds(List<String> resultIds) async {
    final uniqueIds = resultIds
        .map(ExamAttemptIdentifierValidator.validate)
        .toSet()
        .toList(growable: false);

    if (uniqueIds.isEmpty) {
      await SharedPreferencesHelper.removeData(
        key: SharedPreferenceKeys.examAttemptIds,
        verifySuccess: true,
      );
      return;
    }

    await SharedPreferencesHelper.saveString(
      key: SharedPreferenceKeys.examAttemptIds,
      value: jsonEncode(uniqueIds),
      verifySuccess: true,
    );
  }

  Future<void> _enqueueWrite(Future<void> Function() operation) {
    final queuedOperation = _writeQueue.then((_) => operation());

    _writeQueue = queuedOperation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );

    return queuedOperation;
  }
}
