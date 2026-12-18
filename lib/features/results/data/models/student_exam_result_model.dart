import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/student_exam_result_entity.dart';

class StudentExamResultModel extends StudentExamResultEntity {
  const StudentExamResultModel({
    required super.resultId,
    required super.examId,
    required super.examName,
    required super.studentObtainedScore,
    required super.examTotalScore,
    required super.examSubmittedAt,
  });

  factory StudentExamResultModel.fromFirestoreDocument({
    required DocumentSnapshot<Map<String, dynamic>> resultDocument,
    required String examName,
  }) {
    final data = resultDocument.data();

    if (data == null) {
      throw FormatException('Missing exam result ${resultDocument.id}.');
    }

    final resultId = data[FirestoreFields.resultId];
    final examId = data[FirestoreFields.examId];
    final score = data[FirestoreFields.score];
    final totalScore = data[FirestoreFields.totalScore];
    final submittedAt = data[FirestoreFields.submittedAt];

    if (examId is! String ||
        examId.trim().isEmpty ||
        score is! num ||
        !score.isFinite ||
        totalScore is! num ||
        !totalScore.isFinite ||
        submittedAt is! Timestamp) {
      throw FormatException('Invalid exam result ${resultDocument.id}.');
    }

    return StudentExamResultModel(
      resultId: resultId is String && resultId.trim().isNotEmpty
          ? resultId
          : resultDocument.id,
      examId: examId,
      examName: examName,
      studentObtainedScore: score.toDouble(),
      examTotalScore: totalScore.toDouble(),
      examSubmittedAt: submittedAt.toDate(),
    );
  }
}
