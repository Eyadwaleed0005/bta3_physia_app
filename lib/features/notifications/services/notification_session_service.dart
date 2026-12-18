import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class NotificationSessionService {
  NotificationSessionService({required NotificationsCubit notifications})
    : _notifications = notifications;

  final NotificationsCubit _notifications;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void start() {
    _auth
        .authStateChanges()
        .asyncMap(_syncSession)
        .listen(
          (_) {},
          onError: (Object error, StackTrace stackTrace) {
            final details = error is FirebaseException
                ? '${error.plugin}/${error.code}'
                : error.runtimeType.toString();

            debugPrint('Notification session sync failed: $details');
          },
        );
  }

  Future<void> _syncSession(User? user) async {
    if (_auth.currentUser?.uid != user?.uid) return;

    if (user == null) {
      await _notifications.unsubscribeFromCurrentGradeTopic();
      return;
    }

    final student = await _firestore
        .collection(FirestoreCollections.student)
        .doc(user.uid)
        .get();

    if (_auth.currentUser?.uid != user.uid) return;

    final gradeId = student.data()?[FirestoreFields.gradeId];

    if (gradeId is! String || gradeId.trim().isEmpty) {
      await _notifications.unsubscribeFromCurrentGradeTopic();
      return;
    }

    await _notifications.refresh();

    if (_auth.currentUser?.uid == user.uid) {
      await _notifications.syncGradeTopic(gradeId: gradeId);
    }
  }
}
