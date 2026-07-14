import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';

class SharedBookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SharedNotificationService _notificationService = SharedNotificationService();

  Future<String> createBooking(BookingModel booking) async {
    final docRef = await _firestore.collection('bookings').add(booking.toFirestore());
    
    // Notify the escort
    await _notificationService.sendNotification(
      NotificationModel(
        id: '',
        userId: booking.escortId,
        title: 'New Booking Request',
        body: 'You have a new booking request for ${booking.serviceType} on ${booking.dateTime.toString().split('.')[0]}',
        timestamp: DateTime.now(),
        type: NotificationType.booking,
        data: {'bookingId': docRef.id},
      ),
    );

    return docRef.id;
  }

  Stream<List<BookingModel>> getClientBookings(String clientId) {
    return _firestore
        .collection('bookings')
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList();
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    });
  }

  Stream<List<BookingModel>> getEscortBookings(String escortId) {
    return _firestore
        .collection('bookings')
        .where('escortId', isEqualTo: escortId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList();
      docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return docs;
    });
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    await _firestore.collection('bookings').doc(bookingId).update({
      'status': status.name,
    });

    // Notify the client about the status change
    final bookingDoc = await _firestore.collection('bookings').doc(bookingId).get();
    final booking = BookingModel.fromFirestore(bookingDoc);

    await _notificationService.sendNotification(
      NotificationModel(
        id: '',
        userId: booking.clientId,
        title: 'Booking Update',
        body: 'Your booking for ${booking.serviceType} has been ${status.name}',
        timestamp: DateTime.now(),
        type: NotificationType.booking,
        data: {'bookingId': bookingId},
      ),
    );
  }
}
