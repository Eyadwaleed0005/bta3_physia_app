import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/grades/data/models/grade_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/home_entity.dart';
import '../models/home_model.dart';
import 'home_remote_data_source.dart';

class FirebaseHomeRemoteDataSource implements HomeRemoteDataSource {
  const FirebaseHomeRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<HomeModel> getHomeData({OnHomeHeaderChanged? onHeaderChanged}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    final studentRef = _firestore
        .collection(FirestoreCollections.student)
        .doc(user.uid);

    String? studentName;
    String? gradeId;
    GradeModel? grade;

    for (final source in [Source.cache, Source.server]) {
      final student = await _readHeaderDocument(studentRef, source);
      final nextStudentName = _nonEmptyString(student?[FirestoreFields.name]);

      if (_auth.currentUser?.uid != user.uid) {
        throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
      }

      if (nextStudentName != null && nextStudentName != studentName) {
        studentName = nextStudentName;
        onHeaderChanged?.call(studentName: studentName);
      }

      final nextGradeId = _nonEmptyString(student?[FirestoreFields.gradeId]);

      if (nextGradeId != null && !nextGradeId.contains('/')) {
        gradeId = nextGradeId;
      }

      if (gradeId != null) {
        final nextGrade = await _readHeaderGrade(gradeId, source);

        if (_auth.currentUser?.uid != user.uid) {
          throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
        }

        if (nextGrade != null &&
            (grade?.gradeId != nextGrade.gradeId ||
                grade?.name != nextGrade.name)) {
          grade = nextGrade;
          onHeaderChanged?.call(grade: grade);
        }
      }
    }

    final liveSession = gradeId == null ? null : await _getLiveSession(gradeId);
    final latestCourse = gradeId == null
        ? null
        : await _getLatestCourse(gradeId);

    return HomeModel(
      studentName: studentName,
      grade: grade,
      liveSession: liveSession,
      latestCourse: latestCourse,
    );
  }

  Future<Map<String, dynamic>?> _readHeaderDocument(
    DocumentReference<Map<String, dynamic>> reference,
    Source source,
  ) async {
    try {
      final snapshot = await reference.get(GetOptions(source: source));
      return snapshot.data();
    } on FirebaseException {
      return null;
    }
  }

  Future<GradeModel?> _readHeaderGrade(String gradeId, Source source) async {
    final reference = _firestore
        .collection(FirestoreCollections.grades)
        .doc(gradeId);

    final grade = await _readHeaderDocument(reference, source);

    if (grade == null ||
        grade[FirestoreFields.isDeleting] != false ||
        _nonEmptyString(grade[FirestoreFields.name]) == null) {
      return null;
    }

    return GradeModel.fromMap(documentId: reference.id, map: grade);
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String) return null;

    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<HomeLiveSessionModel?> _getLiveSession(String gradeId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.liveSessions)
        .where(FirestoreFields.gradeId, isEqualTo: gradeId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final liveSession = snapshot.docs.first.data();
    final link = _nonEmptyString(
      liveSession[FirestoreFields.liveSessionJoinUrl],
    );
    final joinUrl = link == null ? null : Uri.tryParse(link);

    if (joinUrl == null ||
        (joinUrl.scheme != 'https' && joinUrl.scheme != 'http') ||
        joinUrl.host.isEmpty) {
      return null;
    }

    return HomeLiveSessionModel(
      joinUrl: joinUrl,
      title: _nonEmptyString(liveSession[FirestoreFields.title]),
    );
  }

  Future<HomeCoursePreviewModel?> _getLatestCourse(String gradeId) async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.courses)
        .where(FirestoreFields.courseGrade, isEqualTo: gradeId)
        .where(FirestoreFields.isPublished, isEqualTo: true)
        .where(FirestoreFields.isDeleting, isEqualTo: false)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final document = snapshot.docs.first;
    final course = document.data();

    final title = _nonEmptyString(course[FirestoreFields.name]);
    final isFree = course[FirestoreFields.courseIsFree];

    if (title == null || isFree is! bool) return null;

    return HomeCoursePreviewModel(
      id: document.id,
      title: title,
      description: _nonEmptyString(course[FirestoreFields.description]) ?? '',
      isFree: isFree,
      coverPath: _nonEmptyString(course[FirestoreFields.courseImageUrl]),
    );
  }
}
