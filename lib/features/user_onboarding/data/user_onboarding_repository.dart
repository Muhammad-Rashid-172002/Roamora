import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../domain/onboarding_profile.dart';
import '../domain/verification_capture.dart';

class UserOnboardingException implements Exception {
  const UserOnboardingException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'UserOnboardingException($code): $message';
}

class UserOnboardingRepository {
  UserOnboardingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw const UserOnboardingException(
        'not-authenticated',
        'No authenticated user found.',
      );
    }
    return user.uid;
  }

  Future<void> submitOnboarding({
    required OnboardingProfile profile,
    required VerificationCapture verification,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const UserOnboardingException(
        'not-authenticated',
        'No authenticated user found.',
      );
    }

    try {
      final uid = user.uid;
      final verificationId = _firestore.collection('verificationRequests').doc().id;

      final idFrontUrl = await _uploadPrivateImage(
        file: verification.idFront,
        path: 'identity/$uid/$verificationId/id_front.jpg',
      );

      final idBackUrl = await _uploadPrivateImage(
        file: verification.idBack,
        path: 'identity/$uid/$verificationId/id_back.jpg',
      );

      final selfieUrl = await _uploadPrivateImage(
        file: verification.liveSelfie,
        path: 'identity/$uid/$verificationId/live_selfie.jpg',
      );

      final userRef = _firestore.collection('users').doc(uid);
      final verificationRef =
          _firestore.collection('verificationRequests').doc(verificationId);

      final existing = await userRef.get();
      final batch = _firestore.batch();

      final userData = <String, dynamic>{
        ...profile.toMap(),
        'uid': uid,
        'email': user.email,
        'displayName': user.displayName,
        'verificationRequestId': verificationId,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (!existing.exists) {
        userData['createdAt'] = FieldValue.serverTimestamp();
      }

      batch.set(userRef, userData, SetOptions(merge: true));

      batch.set(verificationRef, {
        'userId': uid,
        'role': profile.role.name,
        'documentType': 'national_id_card',
        'idFrontUrl': idFrontUrl,
        'idBackUrl': idBackUrl,
        'liveSelfieUrl': selfieUrl,
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
        'reviewedAt': null,
        'reviewedBy': null,
        'rejectionReason': null,
      });

      await batch.commit();
    } on FirebaseException catch (e) {
      throw UserOnboardingException(
        e.code,
        e.message ?? 'Firebase could not submit onboarding.',
      );
    } catch (e) {
      if (e is UserOnboardingException) rethrow;
      throw UserOnboardingException('unknown', e.toString());
    }
  }

  Stream<VerificationReviewState> watchVerificationState() {
    return _firestore.collection('users').doc(_uid).snapshots().map((doc) {
      final data = doc.data() ?? const <String, dynamic>{};

      return VerificationReviewState(
        role: data['role'] as String?,
        status: data['verificationStatus'] as String? ?? 'pending',
        rejectionReason: data['verificationRejectionReason'] as String?,
      );
    });
  }

  Future<String> _uploadPrivateImage({
    required File file,
    required String path,
  }) async {
    final ref = _storage.ref(path);

    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return task.ref.getDownloadURL();
  }
}

class VerificationReviewState {
  const VerificationReviewState({
    required this.role,
    required this.status,
    required this.rejectionReason,
  });

  final String? role;
  final String status;
  final String? rejectionReason;
}
