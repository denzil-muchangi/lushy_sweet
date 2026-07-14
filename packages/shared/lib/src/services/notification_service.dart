import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class SharedNotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        // .orderBy('timestamp', descending: true) // Temporarily disabled to check for index issue
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
      // Sort locally to avoid Firestore index requirements during development
      docs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return docs;
    });
  }

  Future<void> markAsRead(String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).delete();
  }

  Future<void> sendNotification(NotificationModel notification) async {
    await _firestore.collection('notifications').add(notification.toFirestore());
  }

  static final Map<String, Stream<int>> _unreadCountStreams = {};

  Stream<int> getUnreadCount(String userId) {
    if (!_unreadCountStreams.containsKey(userId)) {
      _unreadCountStreams[userId] = _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .snapshots()
          .map((snapshot) => snapshot.docs.length)
          .asBroadcastStream();
    }
    return _unreadCountStreams[userId]!;
  }
}
