import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';

class SharedReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SharedNotificationService _notificationService = SharedNotificationService();

  Future<List<ReviewModel>> getReviewsByAuthor(String authorId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('authorId', isEqualTo: authorId)
        .get();

    final reviews = snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList();
    reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reviews;
  }

  Future<List<ReviewModel>> getReviewsForTarget(String targetId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('targetId', isEqualTo: targetId)
        .get();

    final reviews = snapshot.docs.map((doc) => ReviewModel.fromFirestore(doc)).toList();
    reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return reviews;
  }

  Future<void> addReview(ReviewModel review) async {
    await _firestore.collection('reviews').add(review.toFirestore());
    
    // Update target user's review count and rating
    await _firestore.collection('users').doc(review.targetId).update({
      'reviewsCount': FieldValue.increment(1),
    });

    // Notify the target user (escort)
    final authorDoc = await _firestore.collection('users').doc(review.authorId).get();
    final authorName = authorDoc.data()?['displayName'] ?? 'A client';

    await _notificationService.sendNotification(
      NotificationModel(
        id: '',
        userId: review.targetId,
        title: 'New Review',
        body: '$authorName left you a ${review.rating}-star review: "${review.comment}"',
        timestamp: DateTime.now(),
        type: NotificationType.review,
        data: {'authorId': review.authorId},
      ),
    );
  }
}
