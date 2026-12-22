import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/profile_account_model.dart';
import 'profile_remote_data_source.dart';

class FirebaseProfileRemoteDataSource implements ProfileRemoteDataSource {
  const FirebaseProfileRemoteDataSource({
    required this._auth,
    required this._firestore,
    required this._functions,
  });

  static const Duration _writeTimeout = Duration(seconds: 10);
  static const String _deleteAccountFunction = 'deleteMyAccount';
  static const String _updateEmailFunction = 'updateMyEmail';
  static const String _newEmailField = 'newEmail';
  static const String _successField = 'success';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _studentRef(String userId) {
    return _firestore.collection(FirestoreCollections.student).doc(userId);
  }

  @override
  Future<ProfileAccountModel?> getProfile({required String userId}) async {
    _requireCurrentUser(userId);

    const server = GetOptions(source: Source.server);
    final studentSnapshot = await _studentRef(userId).get(server);

    _requireCurrentUser(userId);

    final data = studentSnapshot.data();
    if (data == null) return null;

    final profile = ProfileAccountModel.tryFromMap(
      id: studentSnapshot.id,
      data: data,
    );

    if (profile == null || profile.gradeId.contains('/')) return null;

    final gradeSnapshot = await _firestore
        .collection(FirestoreCollections.grades)
        .doc(profile.gradeId)
        .get(server);

    final user = _requireCurrentUser(userId);
    await user.reload();

    final refreshedUser = _requireCurrentUser(userId);
    final verifiedEmail = refreshedUser.email;
    final gradeName = gradeSnapshot.data()?[FirestoreFields.name];

    var currentProfile = profile.copyWith(
      grade: gradeName is String ? gradeName.trim() : '',
    );

    if (refreshedUser.emailVerified &&
        verifiedEmail != null &&
        verifiedEmail != currentProfile.email) {
      await refreshedUser.getIdToken(true);
      _requireCurrentUser(userId);

      await _updateStudentFields(userId, {
        FirestoreFields.email: verifiedEmail,
      });

      currentProfile = currentProfile.copyWith(email: verifiedEmail);
    }

    return currentProfile;
  }

  @override
  Future<ProfileAccountModel> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String currentPassword,
  }) async {
    await _reauthenticate(userId: userId, currentPassword: currentPassword);

    final profile = await getProfile(userId: userId);
    if (profile == null) {
      throw FirebaseAuthException(
        code: FirebaseErrorCodes.studentProfileMissing,
      );
    }

    final user = _requireCurrentUser(userId);
    final currentEmail = user.email?.trim().toLowerCase();

    if (currentEmail == null || currentEmail.isEmpty) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.operationNotAllowed);
    }

    final updatedName = name.trim();
    final requestedEmail = email.trim().toLowerCase();

    if (updatedName != profile.name) {
      await _updateStudentFields(userId, {FirestoreFields.name: updatedName});
    }

    if (requestedEmail == currentEmail &&
        requestedEmail == profile.email.trim().toLowerCase()) {
      return profile.copyWith(name: updatedName);
    }

    await _requireCurrentUser(userId).getIdToken(true);
    _requireCurrentUser(userId);

    final response = await _functions
        .httpsCallable(_updateEmailFunction)
        .call<Map<String, dynamic>>({_newEmailField: requestedEmail});

    final updatedEmail = response.data[FirestoreFields.email];

    if (response.data[_successField] != true ||
        updatedEmail is! String ||
        updatedEmail.trim().toLowerCase() != requestedEmail) {
      throw FirebaseFunctionsException(
        code: FirebaseErrorCodes.internal,
        message: '',
      );
    }

    if (requestedEmail != currentEmail) {
      try {
        final activeUser = _requireCurrentUser(userId);

        await activeUser.reauthenticateWithCredential(
          EmailAuthProvider.credential(
            email: updatedEmail,
            password: currentPassword,
          ),
        );

        _requireCurrentUser(userId);
      } on FirebaseAuthException {
        throw FirebaseFunctionsException(
          code: FirebaseErrorCodes.emailUpdatedSessionRefreshFailed,
          message: '',
        );
      }
    }

    _requireCurrentUser(userId);

    return profile.copyWith(name: updatedName, email: updatedEmail);
  }

  Future<void> _updateStudentFields(
    String userId,
    Map<String, dynamic> fields,
  ) async {
    final studentRef = _studentRef(userId);

    await _firestore.runTransaction<void>(
      (transaction) async {
        final snapshot = await transaction.get(studentRef);
        _requireCurrentUser(userId);

        if (!snapshot.exists) {
          throw FirebaseAuthException(
            code: FirebaseErrorCodes.studentProfileMissing,
          );
        }

        transaction.update(studentRef, fields);
      },
      timeout: _writeTimeout,
      maxAttempts: 1,
    );

    _requireCurrentUser(userId);
  }

  @override
  Future<void> signOut() async {
    final userId = currentUserId;
    if (userId == null) return;

    final studentRef = _studentRef(userId);

    await _firestore.runTransaction<void>(
      (transaction) async {
        final studentSnapshot = await transaction.get(studentRef);
        _requireCurrentUser(userId);

        if (!studentSnapshot.exists) return;
        if (studentSnapshot.data()?[FirestoreFields.isLoggedIn] == false) {
          return;
        }

        transaction.update(studentRef, {FirestoreFields.isLoggedIn: false});
      },
      timeout: _writeTimeout,
      maxAttempts: 1,
    );

    _requireCurrentUser(userId);
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount({required String currentPassword}) async {
    final userId = currentUserId;
    if (userId == null) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    final user = await _reauthenticate(
      userId: userId,
      currentPassword: currentPassword,
    );

    await user.getIdToken(true);
    _requireCurrentUser(userId);

    final result = await _functions
        .httpsCallable(_deleteAccountFunction)
        .call<Map<String, dynamic>>();

    if (result.data[_successField] != true) {
      throw FirebaseFunctionsException(
        code: FirebaseErrorCodes.internal,
        message: '',
      );
    }

    if (currentUserId == userId) {
      try {
        await _auth.signOut();
      } catch (_) {
        // The server has already confirmed account deletion.
      }
    }
  }

  Future<User> _reauthenticate({
    required String userId,
    required String currentPassword,
  }) async {
    final user = _requireCurrentUser(userId);
    final email = user.email;

    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.operationNotAllowed);
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);

    return _requireCurrentUser(userId);
  }

  User _requireCurrentUser(String userId) {
    final user = _auth.currentUser;

    if (user == null || user.uid != userId) {
      throw FirebaseAuthException(code: FirebaseErrorCodes.unauthenticated);
    }

    return user;
  }
}
