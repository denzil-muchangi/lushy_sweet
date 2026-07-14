library shared;

export 'src/services/auth_service.dart';
export 'src/services/storage_service.dart';
export 'src/services/location_service.dart';
export 'src/services/ad_service.dart';
export 'src/services/verification_service.dart';
export 'src/services/favorite_service.dart';
export 'src/services/history_service.dart';
export 'src/services/review_service.dart';
export 'src/services/referral_service.dart';
export 'src/services/chat_service.dart';
export 'src/services/notification_service.dart';
export 'src/services/booking_service.dart';
export 'src/services/translation_service.dart';
export 'src/services/currency_service.dart';
export 'src/services/analytics_service.dart';
export 'src/models/user_model.dart';
export 'src/models/review_model.dart';
export 'src/models/verification_request_model.dart';
export 'src/models/chat_model.dart';
export 'src/models/notification_model.dart';
export 'src/models/booking_model.dart';

import 'package:flutter/material.dart';

/// User roles in the system
enum UserRole { client, escort, admin }

/// A shared class for Lushy Sweet apps.
class SharedConstants {
  static const String appName = "Lushy Sweet";
}

/// Shared Firebase helper (example)
class SharedFirebase {
  static Future<void> initialize() async {
    // Add Firebase.initializeApp() here after adding firebase_core dependency
    debugPrint("Initializing Shared Firebase...");
  }
}
