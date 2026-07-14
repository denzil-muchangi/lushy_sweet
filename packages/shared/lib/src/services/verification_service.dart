import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/verification_request_model.dart';

class SharedVerificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitVerificationRequest(VerificationRequestModel request) async {
    await _firestore
        .collection('verification_requests')
        .doc(request.userId)
        .set(request.toFirestore());
  }

  Stream<VerificationRequestModel?> getRequestForUser(String userId) {
    return _firestore
        .collection('verification_requests')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? VerificationRequestModel.fromFirestore(doc) : null);
  }

  Stream<List<VerificationRequestModel>> getPendingRequests() {
    return _firestore
        .collection('verification_requests')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => VerificationRequestModel.fromFirestore(doc))
            .toList());
  }

  Future<void> updateRequestStatus(String userId, VerificationStatus status,
      {String? rejectionReason}) async {
    final batch = _firestore.batch();

    final requestRef = _firestore.collection('verification_requests').doc(userId);
    batch.update(requestRef, {
      'status': status.name,
      'rejectionReason': rejectionReason,
    });

    if (status == VerificationStatus.approved) {
      final userRef = _firestore.collection('users').doc(userId);
      batch.update(userRef, {'isVerified': true});
    }

    await batch.commit();
  }
}
