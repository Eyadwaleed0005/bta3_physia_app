import 'dart:async';

import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/notification_inbox_item_entity.dart';
import '../models/app_notification_model.dart';
import 'notification_inbox_data_source.dart';

class FirebaseNotificationInboxDataSource
    implements NotificationInboxDataSource {
  const FirebaseNotificationInboxDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const int _readBatchSize = 400;

  @override
  Stream<List<NotificationInboxItemEntity>> watchMyNotifications() async* {
    final student = await _getCurrentStudent();

    final notifications = _firestore
        .collection(FirestoreCollections.grades)
        .doc(student.gradeId)
        .collection(FirestoreCollections.notifications)
        .orderBy(FirestoreFields.createdAt, descending: true);

    final reads = _studentRef(student.uid)
        .collection(FirestoreCollections.notificationReads)
        .where(FirestoreFields.gradeId, isEqualTo: student.gradeId);

    yield* Stream<List<NotificationInboxItemEntity>>.multi((controller) {
      List<QueryDocumentSnapshot<Map<String, dynamic>>>? notificationDocs;
      Set<String>? readEventIds;
      var isActive = true;

      void emitItems() {
        final docs = notificationDocs;
        final readIds = readEventIds;

        if (!isActive ||
            _auth.currentUser?.uid != student.uid ||
            docs == null ||
            readIds == null) {
          return;
        }

        try {
          final items = docs.map((document) {
            final data = document.data();
            final createdAt = data[FirestoreFields.createdAt];

            if (createdAt is! Timestamp) {
              throw FormatException(
                'Invalid notification timestamp: ${document.id}',
              );
            }

            final notification = AppNotificationModel.fromMap({
              ...data,
              FirestoreFields.eventId: document.id,
              FirestoreFields.gradeId: student.gradeId,
            });

            return NotificationInboxItemEntity(
              notification: notification.toEntity(),
              createdAt: createdAt.toDate(),
              isRead: readIds.contains(document.id),
            );
          });

          controller.add(List<NotificationInboxItemEntity>.unmodifiable(items));
        } on FormatException catch (error, stackTrace) {
          controller.addError(error, stackTrace);
        }
      }

      void emitError(Object error, StackTrace stackTrace) {
        if (isActive && _auth.currentUser?.uid == student.uid) {
          controller.addError(error, stackTrace);
        }
      }

      final notificationsSubscription = notifications.snapshots().listen((
        snapshot,
      ) {
        notificationDocs = snapshot.docs;
        emitItems();
      }, onError: emitError);

      final readsSubscription = reads.snapshots().listen((snapshot) {
        readEventIds = snapshot.docs.map((document) => document.id).toSet();
        emitItems();
      }, onError: emitError);

      final authSubscription = _auth.authStateChanges().listen((user) {
        if (!isActive || user?.uid == student.uid) return;

        isActive = false;
        controller.addError(
          FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated),
        );
        unawaited(controller.close());
      });

      controller.onCancel = () async {
        isActive = false;
        await Future.wait([
          notificationsSubscription.cancel(),
          readsSubscription.cancel(),
          authSubscription.cancel(),
        ]);
      };
    });
  }

  @override
  Future<void> markAsRead({required String eventId}) {
    return markAllAsRead(eventIds: {eventId});
  }

  @override
  Future<void> markAllAsRead({required Set<String> eventIds}) async {
    final ids = eventIds.toList(growable: false);
    if (ids.isEmpty) return;

    if (ids.any((id) => !_isValidDocumentId(id))) {
      throw const FormatException('Invalid notification event ID.');
    }

    final student = await _getCurrentStudent();
    final reads = _studentRef(student.uid)
        .collection(FirestoreCollections.notificationReads);

    for (var offset = 0; offset < ids.length; offset += _readBatchSize) {
      _requireCurrentUser(student.uid);

      final batch = _firestore.batch();

      for (final eventId in ids.skip(offset).take(_readBatchSize)) {
        batch.set(reads.doc(eventId), {
          FirestoreFields.gradeId: student.gradeId,
          FirestoreFields.readAt: FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    }
  }

  Future<({String uid, String gradeId})> _getCurrentStudent() async {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    final snapshot = await _studentRef(uid).get();
    _requireCurrentUser(uid);

    final gradeId = snapshot.data()?[FirestoreFields.gradeId];

    if (gradeId is! String || !_isValidDocumentId(gradeId)) {
      throw ArgumentError('Invalid student grade ID.');
    }

    return (uid: uid, gradeId: gradeId);
  }

  DocumentReference<Map<String, dynamic>> _studentRef(String uid) {
    return _firestore.collection(FirestoreCollections.student).doc(uid);
  }

  void _requireCurrentUser(String expectedUid) {
    if (_auth.currentUser?.uid != expectedUid) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }
  }

  bool _isValidDocumentId(String id) {
    return id.trim().isNotEmpty && !id.contains('/') && id != '.' && id != '..';
  }
}
