import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/core/firebase/functions/app_firebase_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../domain/entities/student_exam_attempt_entity.dart';
import '../../../domain/entities/student_exam_entity.dart';
import '../../../domain/entities/student_exam_result_entity.dart';
import '../../../domain/entities/student_exam_session_entity.dart';
import '../../../domain/entities/submit_student_exam_entity.dart';
import '../../models/student_exam_attempt_model.dart';
import '../../models/student_exam_model.dart';
import '../../models/student_exam_result_model.dart';
import '../../models/student_exam_session_model.dart';
import '../../models/submit_student_exam_model.dart';
import 'exam_cloud_functions.dart';
import 'student_exams_remote_data_source.dart';
import 'validation/exam_remote_identifier_validator.dart';
import 'validation/exam_remote_response_validator.dart';

class FirebaseStudentExamsRemoteDataSource
    implements StudentExamsRemoteDataSource {
  FirebaseStudentExamsRemoteDataSource({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseAuth? firebaseAuth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _functions = functions ?? AppFirebaseFunctions.instance,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  static const _functionsTimeout = Duration(seconds: 20);

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final FirebaseAuth _firebaseAuth;

  @override
  Stream<List<StudentExamEntity>> streamGradeExams({
    required String gradeId,
  }) async* {
    final normalizedGradeId = ExamRemoteIdentifierValidator.validate(gradeId);

    yield* _firestore
        .collection(FirestoreCollections.exams)
        .where(FirestoreFields.gradeId, isEqualTo: normalizedGradeId)
        .where(FirestoreFields.examStatus, isEqualTo: 'published')
        .snapshots()
        .map((snapshot) {
          final exams = snapshot.docs
              .map(
                (document) =>
                    StudentExamModel.fromFirestore(document).toEntity(),
              )
              .toList(growable: false);

          exams.sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );

          return List<StudentExamEntity>.unmodifiable(exams);
        });
  }

  @override
  Stream<List<StudentExamAttemptEntity>> streamStudentAttempts() async* {
    final studentId = _getAuthenticatedStudentId();

    yield* _firestore
        .collection(FirestoreCollections.examResults)
        .where(FirestoreFields.studentId, isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final attempts = snapshot.docs
              .map(
                (document) =>
                    StudentExamAttemptModel.fromFirestore(document).toEntity(),
              )
              .toList(growable: false);

          attempts.sort(
            (first, second) => second.startedAt.compareTo(first.startedAt),
          );

          return List<StudentExamAttemptEntity>.unmodifiable(attempts);
        });
  }

  @override
  Future<StudentExamEntity?> getExamForAttempt({required String examId}) async {
    final normalizedExamId = ExamRemoteIdentifierValidator.validate(examId);

    try {
      final document = await _firestore
          .collection(FirestoreCollections.exams)
          .doc(normalizedExamId)
          .get();

      if (!document.exists) return null;

      return StudentExamModel.fromFirestore(document).toEntity();
    } on FirebaseException catch (error) {
      if (error.code == FirebaseErrorCodes.permissionDenied ||
          error.code == FirebaseErrorCodes.notFound) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<StudentExamSessionEntity> startExam({required String examId}) async {
    final responseData = await _call(ExamCloudFunctions.startExamAttempt, {
      FirestoreFields.examId: ExamRemoteIdentifierValidator.validate(examId),
    });

    return StudentExamSessionModel.fromMap(responseData).toEntity();
  }

  @override
  Future<StudentExamSessionEntity> resumeExam({
    required String examId,
    required String resultId,
  }) async {
    final responseData = await _call(ExamCloudFunctions.getStudentExam, {
      FirestoreFields.examId: ExamRemoteIdentifierValidator.validate(examId),
      FirestoreFields.resultId: ExamRemoteIdentifierValidator.validate(
        resultId,
      ),
    });

    return StudentExamSessionModel.fromMap(responseData).toEntity();
  }

  @override
  Future<StudentExamResultEntity> submitExam({
    required SubmitStudentExamEntity submission,
  }) async {
    final responseData = await _call(
      ExamCloudFunctions.submitExamAttempt,
      SubmitStudentExamModel.fromEntity(submission).toMap(),
    );

    final rawResult = responseData[ExamCloudFunctionFields.result];
    final resultData = rawResult is Map
        ? {...responseData, ...ExamRemoteResponseValidator.readMap(rawResult)}
        : responseData;

    return StudentExamResultModel.fromMap(resultData).toEntity();
  }

  Future<Map<String, dynamic>> _call(
    String functionName,
    Map<String, dynamic> data,
  ) async {
    final callable = _functions.httpsCallable(
      functionName,
      options: HttpsCallableOptions(timeout: _functionsTimeout),
    );

    final response = await callable.call<dynamic>(data);
    return ExamRemoteResponseValidator.readMap(response.data);
  }

  String _getAuthenticatedStudentId() {
    final studentId = _firebaseAuth.currentUser?.uid.trim();

    if (studentId == null || studentId.isEmpty) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    return ExamRemoteIdentifierValidator.validate(studentId);
  }
}
