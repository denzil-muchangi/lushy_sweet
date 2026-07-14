import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  completed,
  declined
}

class BookingModel {
  final String id;
  final String clientId;
  final String escortId;
  final String escortName;
  final String? escortImageUrl;
  final String serviceType;
  final DateTime dateTime;
  final String duration;
  final String location;
  final String locationDetails;
  final BookingStatus status;
  final double totalPrice;
  final String currency;
  final String? notes;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.clientId,
    required this.escortId,
    required this.escortName,
    this.escortImageUrl,
    required this.serviceType,
    required this.dateTime,
    required this.duration,
    required this.location,
    required this.locationDetails,
    this.status = BookingStatus.pending,
    required this.totalPrice,
    required this.currency,
    this.notes,
    required this.createdAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      escortId: data['escortId'] ?? '',
      escortName: data['escortName'] ?? '',
      escortImageUrl: data['escortImageUrl'],
      serviceType: data['serviceType'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      duration: data['duration'] ?? '',
      location: data['location'] ?? '',
      locationDetails: data['locationDetails'] ?? '',
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => BookingStatus.pending,
      ),
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'USD',
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'clientId': clientId,
      'escortId': escortId,
      'escortName': escortName,
      'escortImageUrl': escortImageUrl,
      'serviceType': serviceType,
      'dateTime': Timestamp.fromDate(dateTime),
      'duration': duration,
      'location': location,
      'locationDetails': locationDetails,
      'status': status.name,
      'totalPrice': totalPrice,
      'currency': currency,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
