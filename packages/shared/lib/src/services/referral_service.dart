import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class SharedReferralService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> getOrCreateReferralCode(String uid) async {
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final data = userDoc.data();
    
    if (data != null && data['referralCode'] != null) {
      return data['referralCode'];
    }

    // Generate a new code: LUSHY + 5 random alphanumeric characters
    final newCode = 'LUSHY${_generateRandomString(5)}';
    
    await _firestore.collection('users').doc(uid).update({
      'referralCode': newCode,
    });
    
    return newCode;
  }

  String _generateRandomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))
    ));
  }

  Future<Map<String, dynamic>> getReferralStats(String uid) async {
    final referralsQuery = await _firestore
        .collection('referrals')
        .where('referrerId', isEqualTo: uid)
        .get();

    int totalInvited = referralsQuery.docs.length;
    int pending = referralsQuery.docs
        .where((doc) => doc.data()['status'] == 'pending')
        .length;

    // points are stored in user doc, but we can also calculate from completed referrals if needed
    // for now we'll just return counts
    return {
      'totalInvited': totalInvited,
      'pending': pending,
    };
  }

  Future<void> applyReferralCode(String referredUid, String code) async {
    if (code.trim().isEmpty) return;

    // Find the referrer with this code
    final referrerQuery = await _firestore
        .collection('users')
        .where('referralCode', isEqualTo: code.trim().toUpperCase())
        .limit(1)
        .get();

    if (referrerQuery.docs.isEmpty) {
      throw Exception('Invalid referral code');
    }

    final referrerDoc = referrerQuery.docs.first;
    final referrerId = referrerDoc.id;

    if (referrerId == referredUid) {
      throw Exception('You cannot refer yourself');
    }

    // Check if user has already been referred
    final existingReferral = await _firestore
        .collection('referrals')
        .where('referredId', isEqualTo: referredUid)
        .get();
    
    if (existingReferral.docs.isNotEmpty) {
      // User already applied a code
      return;
    }

    // Create referral record
    await _firestore.collection('referrals').add({
      'referrerId': referrerId,
      'referredId': referredUid,
      'code': code.trim().toUpperCase(),
      'status': 'completed',
      'createdAt': FieldValue.serverTimestamp(),
      'rewardPoints': 100, 
    });

    // Reward the referrer
    await _firestore.collection('users').doc(referrerId).update({
      'points': FieldValue.increment(100),
    });

    // Reward the referred user (optional, e.g., welcome bonus)
    await _firestore.collection('users').doc(referredUid).update({
      'points': FieldValue.increment(50),
    });
  }
}
