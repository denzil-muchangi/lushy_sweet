class Escort {
  final String id;
  final String name;
  final int age;
  final String city;
  final String gender;
  final String rate;
  final String imageUrl;
  final bool isVerified;
  final bool isIndependent;
  final bool isInCall;
  final bool isOutCall;
  final bool isHighEnd;
  final bool isOnline;
  final int reviewsCount;
  final double? latitude;
  final double? longitude;
  final Map<String, dynamic>? professionalProfile;

  Escort({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    this.gender = 'Female',
    required this.rate,
    required this.imageUrl,
    this.isVerified = false,
    this.isIndependent = false,
    this.isInCall = false,
    this.isOutCall = false,
    this.isHighEnd = false,
    this.isOnline = false,
    this.reviewsCount = 0,
    this.latitude,
    this.longitude,
    this.professionalProfile,
  });

  factory Escort.fromFirestore(String id, Map<String, dynamic> data) {
    final images = data['images'] as List<dynamic>?;
    final profProfile = data['professionalProfile'] as Map<String, dynamic>?;
    final gallery = profProfile?['gallery'] as List<dynamic>?;
    
    // Attempt to get name/age/city from professionalProfile if not in root
    final details = profProfile?['details'] as Map<String, dynamic>?;
    final rates = profProfile?['rates'] as Map<String, dynamic>?;

    // Priority: 1. professionalProfile details, 2. root 'name' (common in ads), 3. username (privacy-safe fallback)
    String name = details?['Name'] ?? data['name'] ?? data['username'] ?? 'Escort';

    String imageUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=400';
    
    // Privacy: Only use professional photos for the public profile.
    // NEVER fall back to root photoUrl/photoURL as those are the user's private client photos.
    if (gallery != null && gallery.isNotEmpty && gallery.first?.toString().isNotEmpty == true) {
      imageUrl = gallery.first.toString();
    } else if (images != null && images.isNotEmpty && images.first?.toString().isNotEmpty == true) {
      imageUrl = images.first.toString();
    } else if (data['escortPhotoUrl'] != null && data['escortPhotoUrl'].toString().isNotEmpty) {
      imageUrl = data['escortPhotoUrl'];
    }
    
    // If we still have a generic default or empty, try to use a styled placeholder
    if (imageUrl.contains('unsplash.com') && (data['photoUrl'] == null && data['escortPhotoUrl'] == null)) {
      imageUrl = 'https://placehold.co/400x300/212121/gold?text=${name.replaceAll(' ', '+')}';
    }
    
    return Escort(
      id: id,
      name: name,
      age: int.tryParse(details?['Age']?.toString() ?? '') ?? data['age'] ?? 0,
      city: details?['City'] ?? data['city'] ?? 'Unknown',
      gender: details?['Gender'] ?? data['gender'] ?? 'Female',
      rate: data['rate'] != null ? '\$${data['rate']}/hr' : (rates?['1 Hour (In-call)'] != null ? '\$${rates!['1 Hour (In-call)']}/hr' : '\$0/hr'),
      imageUrl: imageUrl,
      isVerified: data['isVerified'] == true,
      isIndependent: data['isIndependent'] == true,
      isInCall: data['isInCall'] == true,
      isOutCall: data['isOutCall'] == true,
      isHighEnd: data['isHighEnd'] == true,
      isOnline: data['isOnline'] == true,
      reviewsCount: data['reviewsCount'] ?? 0,
      latitude: data['latitude'] is num ? (data['latitude'] as num).toDouble() : null,
      longitude: data['longitude'] is num ? (data['longitude'] as num).toDouble() : null,
      professionalProfile: profProfile,
    );
  }
}
