import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SharedHistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<String>> getRecentlyViewed(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('recently_viewed')
        .orderBy('viewedAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  Future<void> addToHistory(String userId, String escortId, {String? viewerCity}) async {
    try {
      final docRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('recently_viewed')
          .doc(escortId);

      await docRef.set({
        'viewedAt': FieldValue.serverTimestamp(),
      });

      // Increment view count on the ad/escort document
      await _updateViewCount(escortId);
      
      // Track daily view for analytics
      await _trackDailyView(escortId);

      // Track location for analytics
      if (viewerCity != null) {
        await _trackLocationView(escortId, viewerCity);
      }
    } catch (e) {
      debugPrint("Error adding to history: $e");
    }
  }

  Future<void> _trackLocationView(String escortId, String city) async {
    try {
      final locationRef = _firestore
          .collection('users')
          .doc(escortId)
          .collection('analytics')
          .doc('location_views')
          .collection('cities')
          .doc(city);

      await locationRef.set({
        'count': FieldValue.increment(1),
        'city': city,
        'lastViewed': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error tracking location view: $e");
    }
  }

  Future<void> _trackDailyView(String escortId) async {
    try {
      final now = DateTime.now();
      final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      
      final analyticsRef = _firestore
          .collection('users')
          .doc(escortId)
          .collection('analytics')
          .doc('daily_views')
          .collection('days')
          .doc(dateStr);

      await analyticsRef.set({
        'count': FieldValue.increment(1),
        'date': Timestamp.fromDate(DateTime(now.year, now.month, now.day)),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error tracking daily view: $e");
    }
  }

  Future<void> clearHistory(String userId) async {
    final collection = _firestore
        .collection('users')
        .doc(userId)
        .collection('recently_viewed');
    
    final snapshots = await collection.get();
    final batch = _firestore.batch();
    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> _updateViewCount(String escortId) async {
    try {
      final adRef = _firestore.collection('ads').doc(escortId);
      final userRef = _firestore.collection('users').doc(escortId);
      
      final batch = _firestore.batch();
      
      final adDoc = await adRef.get();
      if (adDoc.exists) {
        batch.update(adRef, {'viewsCount': FieldValue.increment(1)});
      }

      final userDoc = await userRef.get();
      if (userDoc.exists) {
        batch.update(userRef, {'viewsCount': FieldValue.increment(1)});
      }

      await batch.commit();
    } catch (e) {
      debugPrint("Error updating view count: $e");
    }
  }
}
