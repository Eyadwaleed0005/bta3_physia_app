import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/results/data/models/student_exam_result_model.dart';
import 'package:bta3_physia/features/results/data/models/student_exam_results_overview_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import 'student_exam_results_remote_data_source.dart';

class FirebaseStudentExamResultsRemoteDataSource
    implements StudentExamResultsRemoteDataSource {
  const FirebaseStudentExamResultsRemoteDataSource();

  @override
  Future<StudentExamResultsOverviewModel> getMyResults() async {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    final studentId = auth.currentUser?.uid;

    if (studentId == null) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    final snapshot = await firestore
        .collection(FirestoreCollections.examResults)
        .where(FirestoreFields.studentId, isEqualTo: studentId)
        .get();

    _requireSameStudent(auth, studentId);

    final examNames = <String, Future<String>>{};
    final submittedDocuments = snapshot.docs.where(
      (document) => document.data()[FirestoreFields.submittedAt] is Timestamp,
    );

    final results = await Future.wait(
      submittedDocuments.map((document) async {
        final data = document.data();
        final examId = data[FirestoreFields.examId];

        if (examId is! String ||
            examId.trim().isEmpty ||
            examId.contains('/')) {
          throw FormatException('Invalid exam ID in result ${document.id}.');
        }

        final savedExamName = data[FirestoreFields.examName];
        final examName =
            savedExamName is String && savedExamName.trim().isNotEmpty
            ? savedExamName.trim()
            : await examNames.putIfAbsent(
                examId,
                () => _getExamName(firestore, examId),
              );

        return StudentExamResultModel.fromFirestoreDocument(
          resultDocument: document,
          examName: examName,
        );
      }),
    );

    _requireSameStudent(auth, studentId);

    results.sort(
      (first, second) =>
          second.examSubmittedAt.compareTo(first.examSubmittedAt),
    );

    return StudentExamResultsOverviewModel(studentExamResults: results);
  }

  Future<String> _getExamName(
    FirebaseFirestore firestore,
    String examId,
  ) async {
    try {
      final document = await firestore
          .collection(FirestoreCollections.exams)
          .doc(examId)
          .get();

      final examName = document.data()?[FirestoreFields.examName];

      return examName is String && examName.trim().isNotEmpty
          ? examName.trim()
          : examId;
    } on FirebaseException catch (error) {
      if (error.code != FirebaseErrorCodes.permissionDenied) rethrow;
      return examId;
    }
  }

  void _requireSameStudent(FirebaseAuth auth, String studentId) {
    if (auth.currentUser?.uid != studentId) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }
  }
}
