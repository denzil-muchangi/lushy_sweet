import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';

class SharedAnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getEscortSummary(String escortId) async {
    // 1. Total Views & Favorites from User Document
    final userDoc = await _firestore.collection('users').doc(escortId).get();
    final data = userDoc.data() ?? {};
    final totalViews = data['viewsCount'] ?? 0;
    final totalFavorites = data['favoritesCount'] ?? 0;

    // 2. Average Rating from Reviews
    final reviewsSnapshot = await _firestore
        .collection('reviews')
        .where('targetId', isEqualTo: escortId)
        .get();
    
    double avgRating = 0.0;
    if (reviewsSnapshot.docs.isNotEmpty) {
      final ratings = reviewsSnapshot.docs.map((doc) => (doc.data()['rating'] as num).toDouble()).toList();
      avgRating = ratings.reduce((a, b) => a + b) / ratings.length;
    }

    // 3. Earnings & Leads from Bookings
    final bookingsSnapshot = await _firestore
        .collection('bookings')
        .where('escortId', isEqualTo: escortId)
        .get();
    
    double totalEarnings = 0.0;
    int totalLeads = bookingsSnapshot.docs.length;
    
    for (var doc in bookingsSnapshot.docs) {
      final bData = doc.data();
      if (bData['status'] == 'completed' || bData['status'] == 'confirmed') {
        totalEarnings += (bData['totalPrice'] as num?)?.toDouble() ?? 0.0;
      }
    }

    return {
      'totalViews': totalViews,
      'totalFavorites': totalFavorites,
      'avgRating': avgRating,
      'totalEarnings': totalEarnings,
      'totalLeads': totalLeads,
    };
  }

  Stream<List<Map<String, dynamic>>> getDailyViews(String escortId, {int days = 7}) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    
    return _firestore
        .collection('users')
        .doc(escortId)
        .collection('analytics')
        .doc('daily_views')
        .collection('days')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(startDate.year, startDate.month, startDate.day)))
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'date': (data['date'] as Timestamp).toDate(),
              'count': data['count'] ?? 0,
            };
          }).toList();
        });
  }

  Future<Map<String, int>> getInteractionBreakdown(String escortId) async {
    // Mocking for now as we don't track clicks on specific buttons yet, 
    // but we can pull from bookings/chats if they existed.
    // For functional purpose, let's just return some ratios based on views/leads.
    final summary = await getEscortSummary(escortId);
    final views = summary['totalViews'] as int;
    final leads = summary['totalLeads'] as int;
    final favorites = summary['totalFavorites'] as int;

    return {
      'Views': views,
      'Bookings': leads,
      'Favorites': favorites,
      'Chats': (leads * 1.5).toInt(), // Approximation
    };
  }

  Stream<List<Map<String, dynamic>>> getTopLocations(String escortId, {int limit = 5}) {
    return _firestore
        .collection('users')
        .doc(escortId)
        .collection('analytics')
        .doc('location_views')
        .collection('cities')
        .orderBy('count', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return {
              'city': data['city'] ?? 'Unknown',
              'count': data['count'] ?? 0,
            };
          }).toList();
        });
  }
}
