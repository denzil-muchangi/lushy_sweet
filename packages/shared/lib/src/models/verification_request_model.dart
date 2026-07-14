import 'package:cloud_firestore/cloud_firestore.dart';

enum VerificationStatus { pending, approved, rejected }

class VerificationRequestModel {
  final String id;
  final String userId;
  final String userName;
  final String idImageUrl;
  final String selfieImageUrl;
  final VerificationStatus status;
  final DateTime createdAt;
  final String? rejectionReason;

  VerificationRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.idImageUrl,
    required this.selfieImageUrl,
    this.status = VerificationStatus.pending,
    required this.createdAt,
    this.rejectionReason,
  });

  factory VerificationRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return VerificationRequestModel(
      id: doc.id,
      userId: data['userId']?.toString() ?? '',
      userName: data['userName']?.toString() ?? '',
      idImageUrl: data['idImageUrl']?.toString() ?? '',
      selfieImageUrl: data['selfieImageUrl']?.toString() ?? '',
      status: VerificationStatus.values.firstWhere(
        (e) => e.name == (data['status']?.toString() ?? 'pending'),
        orElse: () => VerificationStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      rejectionReason: data['rejectionReason']?.toString(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'idImageUrl': idImageUrl,
      'selfieImageUrl': selfieImageUrl,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'rejectionReason': rejectionReason,
    };
  }
}
