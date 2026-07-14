import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SharedFavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<String>> getFavorites(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  Future<void> toggleFavorite(String userId, String escortId) async {
    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(escortId);

    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
      // Optionally decrement favorite count on the escort/ad document
      await _updateFavoriteCount(escortId, -1);
    } else {
      await docRef.set({
        'addedAt': FieldValue.serverTimestamp(),
      });
      await _updateFavoriteCount(escortId, 1);
    }
  }

  Future<bool> isFavorited(String userId, String escortId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(escortId)
        .get();
    return doc.exists;
  }

  Future<void> _updateFavoriteCount(String escortId, int change) async {
    try {
      // Update the user document if it exists (for total profile favorites)
      final userRef = _firestore.collection('users').doc(escortId);
      final userDoc = await userRef.get();
      if (userDoc.exists && userDoc.data()?['role'] == 'escort') {
        await userRef.update({
          'favoritesCount': FieldValue.increment(change),
        });
      }

      // Also try to update 'ads' if it exists, though in this app 
      // favorites are primarily linked to the user/escort ID.
      final adRef = _firestore.collection('ads').doc(escortId);
      final adDoc = await adRef.get();
      if (adDoc.exists) {
        await adRef.update({
          'favoritesCount': FieldValue.increment(change),
        });
      }
    } catch (e) {
      debugPrint("Error updating favorite count: $e");
    }
  }
}
