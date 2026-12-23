import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia/features/courses/data/models/course_model.dart';
import 'package:bta3_physia/features/courses/data/models/courses_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseCoursesRemoteDataSource implements CoursesRemoteDataSource {
  const FirebaseCoursesRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _studentCollection =>
      _firestore.collection(FirestoreCollections.student);

  CollectionReference<Map<String, dynamic>> get _coursesCollection =>
      _firestore.collection(FirestoreCollections.courses);

  CollectionReference<Map<String, dynamic>> get _gradesCollection =>
      _firestore.collection(FirestoreCollections.grades);

  @override
  Stream<CoursesModel> streamCourses() async* {
    final studentId = _authenticatedStudentId();
    final studentSnapshot = await _studentCollection.doc(studentId).get();
    final studentData = studentSnapshot.data();

    if (!studentSnapshot.exists || studentData == null) {
      throw FirebaseAuthException(
        code: FirebaseErrorCodes.studentProfileMissing,
      );
    }

    final gradeId = _nonEmptyString(studentData[FirestoreFields.gradeId]);

    if (gradeId == null || gradeId.contains('/')) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.gradeUnavailable);
    }

    final studentName =
        _nonEmptyString(studentData[FirestoreFields.name]) ?? '';
    final studentEmail =
        _nonEmptyString(studentData[FirestoreFields.email]) ?? '';
    final activeCourseIds = _readListOfString(
      studentData[FirestoreFields.activeCourseIds],
    );
    final gradeName = await _readGradeName(gradeId);

    yield* _coursesQuery(gradeId).snapshots().map((snapshot) {
      final courses = _mapCourses(
        snapshot: snapshot,
        studentId: studentId,
        activeCourseIds: activeCourseIds,
      );

      return CoursesModel(
        studentName: studentName,
        studentEmail: studentEmail,
        gradeName: gradeName,
        courses: courses,
      );
    });
  }

  @override
  Future<CourseModel> getCourseById({required String courseId}) async {
    final studentId = _authenticatedStudentId();
    final normalizedCourseId = courseId.trim();

    if (normalizedCourseId.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.invalidArgument,
      );
    }

    final snapshots = await Future.wait<DocumentSnapshot<Map<String, dynamic>>>(
      [
        _coursesCollection.doc(normalizedCourseId).get(),
        _studentCollection.doc(studentId).get(),
      ],
    );

    final courseSnapshot = snapshots[0];
    final studentSnapshot = snapshots[1];
    final courseData = courseSnapshot.data();
    final studentData = studentSnapshot.data();

    if (!courseSnapshot.exists || courseData == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.notFound,
      );
    }

    if (!studentSnapshot.exists || studentData == null) {
      throw FirebaseAuthException(
        code: FirebaseErrorCodes.studentProfileMissing,
      );
    }

    final activeCourseIds = _readListOfString(
      studentData[FirestoreFields.activeCourseIds],
    );
    final studentsId = _readListOfString(courseData[FirestoreFields.studentId]);

    final isEnrolled =
        activeCourseIds.contains(normalizedCourseId) ||
        studentsId.contains(studentId);

    final course = CourseModel.fromMap(
      documentId: courseSnapshot.id,
      map: courseData,
      isEnrolled: isEnrolled,
    );

    if (course.isDeleting ||
        !course.isPublished ||
        course.name.trim().isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.notFound,
      );
    }

    return course;
  }

  Query<Map<String, dynamic>> _coursesQuery(String gradeId) {
    return _coursesCollection
        .where(FirestoreFields.courseGrade, isEqualTo: gradeId)
        .where(FirestoreFields.isPublished, isEqualTo: true)
        .where(FirestoreFields.isDeleting, isEqualTo: false);
  }

  List<CourseModel> _mapCourses({
    required QuerySnapshot<Map<String, dynamic>> snapshot,
    required String studentId,
    required List<String> activeCourseIds,
  }) {
    final courses = <CourseModel>[];

    for (final document in snapshot.docs) {
      final data = document.data();
      final studentsId = _readListOfString(data[FirestoreFields.studentId]);

      final isEnrolled =
          activeCourseIds.contains(document.id) ||
          studentsId.contains(studentId);

      final course = CourseModel.fromMap(
        documentId: document.id,
        map: data,
        isEnrolled: isEnrolled,
      );

      if (course.name.trim().isEmpty ||
          course.isDeleting ||
          !course.isPublished) {
        continue;
      }

      courses.add(course);
    }

    courses.sort((first, second) {
      final firstCreatedAt = first.createdAt;
      final secondCreatedAt = second.createdAt;

      if (firstCreatedAt == null && secondCreatedAt == null) {
        return first.name.compareTo(second.name);
      }

      if (firstCreatedAt == null) {
        return 1;
      }

      if (secondCreatedAt == null) {
        return -1;
      }

      final dateComparison = firstCreatedAt.compareTo(secondCreatedAt);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return first.name.compareTo(second.name);
    });

    return List<CourseModel>.unmodifiable(courses);
  }

  Future<String> _readGradeName(String gradeId) async {
    try {
      final snapshot = await _gradesCollection.doc(gradeId).get();

      return _nonEmptyString(snapshot.data()?[FirestoreFields.name]) ?? '';
    } on FirebaseException {
      return '';
    }
  }

  String _authenticatedStudentId() {
    final studentId = _auth.currentUser?.uid.trim();

    if (studentId == null || studentId.isEmpty) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    return studentId;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) {
      return null;
    }

    final normalizedValue = value.trim();

    return normalizedValue.isEmpty ? null : normalizedValue;
  }

  static List<String> _readListOfString(Object? value) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .whereType<String>()
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
