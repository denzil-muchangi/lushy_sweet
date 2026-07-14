import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String? username;
  final String? firstName;
  final String? lastName;
  final int? age;
  final String? gender;
  final String? photoUrl;
  final String? escortPhotoUrl;
  final String? bio;
  final String? location;
  final String? city;
  final String? country;
  final String? countryCode;
  final String? userCurrency;
  final String? phoneNumber;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final int favoritesCount;
  final int reviewsCount;
  final int points;
  final bool isGold;
  final bool isVerified;
  final bool isHighEnd;
  final bool isOnline;
  final DateTime? lastOnline;
  final int viewsCount;
  final String? referralCode;
  final String? language;
  final String role; // 'client', 'escort', 'admin'
  final Map<String, dynamic>? professionalProfile;
  final String themeMode; // 'dark', 'light', 'system'
  final bool highContrast;
  final bool animationsEnabled;

  UserModel({
    required this.uid,
    required this.email,
    this.username,
    this.firstName,
    this.lastName,
    this.age,
    this.gender,
    this.photoUrl,
    this.escortPhotoUrl,
    this.bio,
    this.location,
    this.city,
    this.country,
    this.countryCode,
    this.userCurrency,
    this.phoneNumber,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.favoritesCount = 0,
    this.reviewsCount = 0,
    this.points = 0,
    this.isGold = false,
    this.isVerified = false,
    this.isHighEnd = false,
    this.isOnline = false,
    this.lastOnline,
    this.viewsCount = 0,
    this.referralCode,
    this.language = 'English',
    this.role = 'client',
    this.professionalProfile,
    this.themeMode = 'dark',
    this.highContrast = false,
    this.animationsEnabled = true,
  });

  String? get effectivePhotoUrl {
    if (role == 'escort') {
      // Privacy: Strictly use escort-specific photo for public view
      return (escortPhotoUrl != null && escortPhotoUrl!.isNotEmpty) ? escortPhotoUrl : null;
    }
    // Clients and Admins use their primary photoUrl
    return (photoUrl != null && photoUrl!.isNotEmpty) ? photoUrl : null;
  }

  String get displayName {
    if (role == 'escort') {
      if (professionalProfile != null) {
        final profName = professionalProfile!['details']?['Name'];
        if (profName != null && profName.toString().isNotEmpty) {
          return profName.toString();
        }
      }
      // Escorts must use a stage name or fallback to username. NEVER real name.
      return username ?? 'Escort';
    }
    
    // Privacy: For clients and admins, prefer username if available to keep real name private.
    // However, the user specifically noted these are DIFFERENT fields.
    if (username != null && username!.isNotEmpty) {
      return username!;
    }

    return firstName != null 
      ? '$firstName ${lastName ?? ''}'.trim() 
      : email.split('@')[0];
  }

  bool get isAdmin => role == 'admin';

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      uid: data['uid']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      username: data['username']?.toString(),
      firstName: data['firstName']?.toString(),
      lastName: data['lastName']?.toString(),
      age: data['age'] is int ? data['age'] : null,
      gender: data['gender']?.toString(),
      photoUrl: data['photoUrl']?.toString(),
      escortPhotoUrl: data['escortPhotoUrl']?.toString(),
      bio: data['bio']?.toString(),
      location: data['location']?.toString(),
      city: data['city']?.toString(),
      country: data['country']?.toString(),
      countryCode: data['countryCode']?.toString(),
      userCurrency: data['userCurrency']?.toString(),
      phoneNumber: data['phoneNumber']?.toString(),
      latitude: data['latitude'] is num ? (data['latitude'] as num).toDouble() : null,
      longitude: data['longitude'] is num ? (data['longitude'] as num).toDouble() : null,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      favoritesCount: data['favoritesCount'] is int ? data['favoritesCount'] : 0,
      reviewsCount: data['reviewsCount'] is int ? data['reviewsCount'] : 0,
      points: data['points'] is int ? data['points'] : 0,
      isGold: data['isGold'] == true,
      isVerified: data['isVerified'] == true,
      isHighEnd: data['isHighEnd'] == true,
      isOnline: data['isOnline'] == true,
      lastOnline: (data['lastOnline'] as Timestamp?)?.toDate(),
      viewsCount: data['viewsCount'] is int ? data['viewsCount'] : 0,
      referralCode: data['referralCode']?.toString(),
      language: data['language']?.toString() ?? 'English',
      role: data['role']?.toString() ?? 'client',
      professionalProfile: data['professionalProfile'] as Map<String, dynamic>?,
      themeMode: data['themeMode']?.toString() ?? 'dark',
      highContrast: data['highContrast'] == true,
      animationsEnabled: data['animationsEnabled'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'age': age,
      'gender': gender,
      'photoUrl': photoUrl,
      'escortPhotoUrl': escortPhotoUrl,
      'bio': bio,
      'location': location,
      'city': city,
      'country': country,
      'countryCode': countryCode,
      'userCurrency': userCurrency,
      'phoneNumber': phoneNumber,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'favoritesCount': favoritesCount,
      'reviewsCount': reviewsCount,
      'points': points,
      'isGold': isGold,
      'isVerified': isVerified,
      'isHighEnd': isHighEnd,
      'isOnline': isOnline,
      'lastOnline': lastOnline != null ? Timestamp.fromDate(lastOnline!) : null,
      'viewsCount': viewsCount,
      'referralCode': referralCode,
      'language': language,
      'role': role,
      'professionalProfile': professionalProfile,
      'themeMode': themeMode,
      'highContrast': highContrast,
      'animationsEnabled': animationsEnabled,
    };
  }

  UserModel copyWith({
    String? username,
    String? firstName,
    String? lastName,
    int? age,
    String? gender,
    String? photoUrl,
    String? escortPhotoUrl,
    String? bio,
    String? location,
    String? city,
    String? country,
    String? countryCode,
    String? userCurrency,
    String? phoneNumber,
    double? latitude,
    double? longitude,
    int? favoritesCount,
    int? reviewsCount,
    int? points,
    bool? isGold,
    bool? isVerified,
    bool? isHighEnd,
    bool? isOnline,
    DateTime? lastOnline,
    int? viewsCount,
    String? referralCode,
    String? language,
    String? role,
    Map<String, dynamic>? professionalProfile,
    String? themeMode,
    bool? highContrast,
    bool? animationsEnabled,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      photoUrl: photoUrl ?? this.photoUrl,
      escortPhotoUrl: escortPhotoUrl ?? this.escortPhotoUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      city: city ?? this.city,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
      userCurrency: userCurrency ?? this.userCurrency,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt,
      favoritesCount: favoritesCount ?? this.favoritesCount,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      points: points ?? this.points,
      isGold: isGold ?? this.isGold,
      isVerified: isVerified ?? this.isVerified,
      isHighEnd: isHighEnd ?? this.isHighEnd,
      isOnline: isOnline ?? this.isOnline,
      lastOnline: lastOnline ?? this.lastOnline,
      viewsCount: viewsCount ?? this.viewsCount,
      referralCode: referralCode ?? this.referralCode,
      language: language ?? this.language,
      role: role ?? this.role,
      professionalProfile: professionalProfile ?? this.professionalProfile,
      themeMode: themeMode ?? this.themeMode,
      highContrast: highContrast ?? this.highContrast,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
    );
  }
}
