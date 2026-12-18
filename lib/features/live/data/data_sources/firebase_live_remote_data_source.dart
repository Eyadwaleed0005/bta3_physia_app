import 'dart:async';

import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/live_session_model.dart';
import 'live_remote_data_source.dart';

class FirebaseLiveRemoteDataSource implements LiveRemoteDataSource {
  const FirebaseLiveRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<LiveSessionModel?> watchLiveSession({
    void Function(String gradeName)? onGradeChanged,
  }) async* {
    final user = _auth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    final studentSnapshot = await _firestore
        .collection(FirestoreCollections.student)
        .doc(user.uid)
        .get();

    final student = studentSnapshot.data();

    if (student == null) {
      throw FirebaseAuthException(
        code: FirebaseErrorCodes.studentProfileMissing,
      );
    }

    final gradeId = _nonEmptyString(student[FirestoreFields.gradeId]);

    if (gradeId == null || gradeId.contains('/')) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.gradeUnavailable);
    }

    if (onGradeChanged != null) {
      unawaited(_publishGradeName(user.uid, gradeId, onGradeChanged));
    }

    final liveSessions = _firestore
        .collection(FirestoreCollections.liveSessions)
        .where(FirestoreFields.gradeId, isEqualTo: gradeId)
        .limit(1);

    yield* liveSessions.snapshots().map(_toLiveSession);
  }

  Future<void> _publishGradeName(
    String studentUid,
    String gradeId,
    void Function(String gradeName) onGradeChanged,
  ) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot;

    try {
      snapshot = await _firestore
          .collection(FirestoreCollections.grades)
          .doc(gradeId)
          .get();
    } on FirebaseException {
      return;
    }

    final gradeName = _nonEmptyString(snapshot.data()?[FirestoreFields.name]);

    if (gradeName != null && _auth.currentUser?.uid == studentUid) {
      onGradeChanged(gradeName);
    }
  }

  LiveSessionModel? _toLiveSession(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    if (snapshot.docs.isEmpty) return null;

    final document = snapshot.docs.first;
    final data = document.data();

    final gradeId = _nonEmptyString(data[FirestoreFields.gradeId]);
    final link = _nonEmptyString(data[FirestoreFields.liveSessionJoinUrl]);
    final meetingUrl = link == null ? null : Uri.tryParse(link);

    if (gradeId == null ||
        meetingUrl == null ||
        (meetingUrl.scheme != 'https' && meetingUrl.scheme != 'http') ||
        meetingUrl.host.isEmpty) {
      return null;
    }

    return LiveSessionModel(
      id: document.id,
      gradeId: gradeId,
      meetingUrl: meetingUrl,
      platformType: _nonEmptyString(
        data[FirestoreFields.liveSessionPlatformType],
      ),
      title: _nonEmptyString(data[FirestoreFields.title]),
    );
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String) return null;

    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
