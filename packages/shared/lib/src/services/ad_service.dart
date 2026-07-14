import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SharedAdService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createAd(Map<String, dynamic> adData) async {
    try {
      await _firestore.collection('ads').add({
        'status': 'pending', // Default
        'favoritesCount': 0,
        'viewsCount': 0,
        'reviewsCount': 0,
        ...adData,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Create ad error: $e");
      rethrow;
    }
  }

  Future<void> updateAd(String adId, Map<String, dynamic> adData) async {
    try {
      await _firestore.collection('ads').doc(adId).update({
        ...adData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Update ad error: $e");
      rethrow;
    }
  }

  Future<void> deleteAd(String adId) async {
    try {
      await _firestore.collection('ads').doc(adId).delete();
    } catch (e) {
      debugPrint("Delete ad error: $e");
      rethrow;
    }
  }

  Future<void> boostAd(String adId) async {
    try {
      // Logic for boosting - could be updating a 'boostedUntil' timestamp
      await _firestore.collection('ads').doc(adId).update({
        'isBoosted': true,
        'boostedAt': FieldValue.serverTimestamp(),
        // For now, let's just push it to the top by updating createdAt
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Boost ad error: $e");
      rethrow;
    }
  }

  // Removed static caching to prevent stale error states
  Stream<List<Map<String, dynamic>>> getEscorts() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'escort')
        .snapshots()
        .handleError((e) => debugPrint("Firestore getEscorts error: $e"))
        .map((snapshot) => snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data(),
        }).toList());
  }

  Stream<List<Map<String, dynamic>>> getRecentAds() {
    // Note: This query requires a Firestore composite index (status, createdAt).
    // If it's loading forever, it might be due to a missing index.
    return _firestore
        .collection('ads')
        .where('status', isEqualTo: 'approved')
        .snapshots() // Temporarily removed orderBy to check if it's an index issue
        .handleError((e) => debugPrint("Firestore getRecentAds error: $e"))
        .map((snapshot) {
          final docs = snapshot.docs.map((doc) => {
            'id': doc.id,
            ...doc.data(),
          }).toList();
          // Sort locally to avoid index requirement for now
          docs.sort((a, b) {
            final aTime = a['createdAt'] as Timestamp?;
            final bTime = b['createdAt'] as Timestamp?;
            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime);
          });
          return docs.take(20).toList();
        });
  }

  Stream<List<Map<String, dynamic>>> getFeaturedEscorts() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'escort')
        .where('isHighEnd', isEqualTo: true)
        .limit(10)
        .snapshots()
        .handleError((e) => debugPrint("Firestore getFeaturedEscorts error: $e"))
        .map((snapshot) => snapshot.docs.map((doc) => {
          'id': doc.id,
          ...doc.data(),
        }).toList());
  }

  Stream<List<Map<String, dynamic>>> getUserAds(String userId) {
    return _firestore
        .collection('ads')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => {
            'id': doc.id,
            ...doc.data(),
          }).toList();
      // Sort locally to avoid needing a Firestore index immediately
      docs.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        if (aTime == null || bTime == null) return 0;
        return bTime.compareTo(aTime);
      });
      return docs;
    });
  }
}
