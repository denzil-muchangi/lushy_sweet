import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/shared.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProvider with ChangeNotifier, WidgetsBindingObserver {
  final SharedAuthService _authService = SharedAuthService();
  final SharedLocationService _locationService = SharedLocationService();
  final SharedFavoriteService _favoriteService = SharedFavoriteService();
  final SharedHistoryService _historyService = SharedHistoryService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  UserModel? _userModel;
  UserModel? get userModel => _userModel;
  StreamSubscription? _userSubscription;
  StreamSubscription? _favoritesSubscription;
  StreamSubscription? _historySubscription;
  StreamSubscription? _authSubscription;
  List<String> _favoriteIds = [];
  List<String> get favoriteIds => _favoriteIds;
  List<String> _recentlyViewedIds = [];
  List<String> get recentlyViewedIds => _recentlyViewedIds;
  String? _currentUid;

  bool _isDisposed = false;

  UserProvider() {
    WidgetsBinding.instance.addObserver(this);
    
    // Defer initialization to after the first frame to avoid Web engine assertions
    // which occur if state changes happen while the engine is setting up.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_isDisposed) return;
      
      // On Web, give the engine an extra moment to settle after a hot restart
      if (kIsWeb) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
      
      if (!_isDisposed) {
        _initAuthListener();
      }
    });
  }

  void _initAuthListener() {
    // Set initial state
    final currentUser = _authService.currentUser;
    _isAuthenticated = currentUser != null;
    if (_isAuthenticated) {
      _onUserLoggedIn(currentUser!.uid);
    }

    // Listen to auth state changes
    _authSubscription?.cancel();
    _authSubscription = _authService.user.listen((User? user) async {
      if (_isDisposed) return;
      _isAuthenticated = user != null;
      if (_isAuthenticated) {
        await _onUserLoggedIn(user!.uid);
      } else {
        _onUserLoggedOut();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isAuthenticated) {
      final uid = _authService.currentUser?.uid;
      if (uid != null) {
        _updateAutoLocation(uid);
      }
    }
  }

  Future<void> _onUserLoggedIn(String uid) async {
    if (_currentUid == uid || _isDisposed) return;
    _currentUid = uid;
    
    // Stagger listener starts to prevent Firestore JS SDK assertion errors on Web
    _listenToUserData(uid);
    await Future.delayed(const Duration(milliseconds: 200));
    if (_currentUid != uid || _isDisposed) return;
    _listenToFavorites(uid);
    await Future.delayed(const Duration(milliseconds: 200));
    if (_currentUid != uid || _isDisposed) return;
    _listenToHistory(uid);
    _updateAutoLocation(uid);
  }

  void _onUserLoggedOut() {
    _currentUid = null;
    _userSubscription?.cancel();
    _favoritesSubscription?.cancel();
    _historySubscription?.cancel();
    _userModel = null;
    _favoriteIds = [];
    _recentlyViewedIds = [];
    _safeNotifyListeners();
  }

  Future<void> _updateAutoLocation(String uid) async {
    if (uid.trim().isEmpty) return;
    try {
      final userLocation = await _locationService.detectLocation();
      if (userLocation != null) {
        await _firestore.collection('users').doc(uid).set({
          'location': userLocation.toString(),
          'city': userLocation.city,
          'country': userLocation.country,
          'countryCode': userLocation.countryCode,
          'userCurrency': userLocation.currency,
          'latitude': userLocation.latitude,
          'longitude': userLocation.longitude,
        }, SetOptions(merge: true));
      } else if (_userModel?.location == null) {
        // Fallback to a safe default if no location exists yet
        await _firestore.collection('users').doc(uid).set({
          'location': 'London, United Kingdom',
          'city': 'London',
          'country': 'United Kingdom',
          'countryCode': 'GB',
          'userCurrency': 'GBP',
          'latitude': 51.5074,
          'longitude': -0.1278,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("Error updating auto location: $e");
    }
  }

  void _listenToUserData(String uid) {
    if (uid.trim().isEmpty) return;
    _userSubscription?.cancel();
    _userSubscription = _firestore.collection('users').doc(uid).snapshots().listen(
      (doc) {
        if (_isDisposed) return;
        if (doc.exists) {
          final newModel = UserModel.fromFirestore(doc);
          final oldRole = _role;
          
          _userModel = newModel;
          
          // Sync role enum with model string
          if (_userModel!.role == 'escort') {
            _role = UserRole.escort;
          } else if (_userModel!.role == 'admin') {
            _role = UserRole.admin;
          } else {
            _role = UserRole.client;
          }

          // Reset index if role changed via remote update to prevent out of bounds errors
          if (oldRole != _role) {
            _currentIndex = 0;
          }

          _safeNotifyListeners();
        } else {
          debugPrint("User document does not exist yet for UID: $uid");
        }
      },
      onError: (e) => debugPrint("Error listening to user data: $e"),
    );
  }

  void _listenToFavorites(String uid) {
    if (uid.trim().isEmpty) return;
    _favoritesSubscription?.cancel();
    _favoritesSubscription = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .listen(
      (snapshot) {
        if (_isDisposed) return;
        _favoriteIds = snapshot.docs.map((doc) => doc.id).toList();
        _safeNotifyListeners();
      },
      onError: (e) => debugPrint("Error listening to favorites: $e"),
    );
  }

  void _listenToHistory(String uid) {
    if (uid.trim().isEmpty) return;
    _historySubscription?.cancel();
    _historySubscription = _historyService.getRecentlyViewed(uid).listen(
      (ids) {
        if (_isDisposed) return;
        _recentlyViewedIds = ids;
        _safeNotifyListeners();
      },
      onError: (e) => debugPrint("Error listening to history: $e"),
    );
  }

  void _safeNotifyListeners() {
    if (_isDisposed || !hasListeners) return;
    
    final scheduler = WidgetsBinding.instance;
    
    // Web Engine Guard: Never notify if the root widget isn't attached or views are disposed.
    // This is the most reliable way to avoid "Trying to render a disposed EngineFlutterView".
    if (kIsWeb) {
      if (!scheduler.framesEnabled) return;
      // Double check window/dispatcher state if possible
      try {
        if (PlatformDispatcher.instance.views.isEmpty) return;
      } catch (_) {
        return;
      }
    }

    if (scheduler.schedulerPhase != SchedulerPhase.idle) {
      scheduler.addPostFrameCallback((_) {
        if (!_isDisposed && hasListeners) {
          try {
            notifyListeners();
          } catch (e) {
            // Silence framework errors during hot restart teardown
          }
        }
      });
    } else {
      if (kIsWeb) {
        Future.microtask(() {
          if (!_isDisposed && hasListeners) {
            try {
              notifyListeners();
            } catch (e) {
              // Silence framework errors during hot restart teardown
            }
          }
        });
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> addToHistory(String escortId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    final viewerCity = _userModel?.city;
    await _historyService.addToHistory(uid, escortId, viewerCity: viewerCity);
  }

  Future<void> clearHistory() async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _historyService.clearHistory(uid);
  }

  bool isFavorited(String escortId) => _favoriteIds.contains(escortId);

  Future<void> toggleFavorite(String escortId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) throw Exception("User not logged in");
    
    // Optimistic update
    final wasFavorited = _favoriteIds.contains(escortId);
    if (wasFavorited) {
      _favoriteIds.remove(escortId);
    } else {
      _favoriteIds.add(escortId);
    }
    _safeNotifyListeners();

    try {
      await _favoriteService.toggleFavorite(uid, escortId);
    } catch (e) {
      // Rollback on error
      if (wasFavorited) {
        if (!_favoriteIds.contains(escortId)) _favoriteIds.add(escortId);
      } else {
        _favoriteIds.remove(escortId);
      }
      _safeNotifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    _userSubscription?.cancel();
    _favoritesSubscription?.cancel();
    _historySubscription?.cancel();
    super.dispose();
  }

  Future<void> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    int? age,
    String? gender,
    String? bio,
    String? location,
    String? city,
    String? country,
    String? countryCode,
    String? userCurrency,
    String? phoneNumber,
    String? photoUrl,
    String? escortPhotoUrl,
    String? role,
    String? language,
    String? themeMode,
    bool? highContrast,
    bool? animationsEnabled,
    bool? isHighEnd,
    bool? isVerified,
    bool? isOnline,
    DateTime? lastOnline,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? professionalProfile,
  }) async {
    if (_userModel == null) return;

    final updatedModel = _userModel!.copyWith(
      username: username,
      firstName: firstName,
      lastName: lastName,
      age: age,
      gender: gender,
      bio: bio,
      location: location,
      city: city,
      country: country,
      countryCode: countryCode,
      userCurrency: userCurrency,
      phoneNumber: phoneNumber,
      photoUrl: photoUrl,
      escortPhotoUrl: escortPhotoUrl,
      role: role,
      language: language,
      themeMode: themeMode,
      highContrast: highContrast,
      animationsEnabled: animationsEnabled,
      isHighEnd: isHighEnd,
      isVerified: isVerified,
      isOnline: isOnline,
      lastOnline: lastOnline,
      latitude: latitude,
      longitude: longitude,
      professionalProfile: professionalProfile,
    );

    await _firestore.collection('users').doc(_userModel!.uid).update(updatedModel.toFirestore());
    // We don't need to manually update _userModel or _role here because 
    // the stream listener will pick up the changes from Firestore.
  }

  String? get effectivePhotoUrl => _userModel?.effectivePhotoUrl;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  UserRole _role = UserRole.client;
  UserRole get role => _role;

  Locale get locale {
    final lang = _userModel?.language ?? 'English';
    switch (lang) {
      case 'Spanish': return const Locale('es');
      case 'French': return const Locale('fr');
      case 'German': return const Locale('de');
      case 'Italian': return const Locale('it');
      case 'Portuguese': return const Locale('pt');
      case 'Russian': return const Locale('ru');
      case 'Chinese': return const Locale('zh');
      case 'Arabic': return const Locale('ar');
      case 'Japanese': return const Locale('ja');
      case 'Korean': return const Locale('ko');
      case 'Turkish': return const Locale('tr');
      case 'Dutch': return const Locale('nl');
      case 'Greek': return const Locale('el');
      case 'Hindi': return const Locale('hi');
      default: return const Locale('en');
    }
  }

  ThemeMode get themeMode {
    final mode = _userModel?.themeMode ?? 'dark';
    switch (mode) {
      case 'light': return ThemeMode.light;
      case 'system': return ThemeMode.system;
      default: return ThemeMode.dark;
    }
  }

  bool get highContrast => _userModel?.highContrast ?? false;
  bool get animationsEnabled => _userModel?.animationsEnabled ?? true;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  bool get isEscort => _role == UserRole.escort;
  bool get isClient => _role == UserRole.client;

  void setIndex(int index) {
    _currentIndex = index;
    _safeNotifyListeners();
  }

  Future<void> toggleRole({bool persist = false}) async {
    final oldRole = _role;
    _role = _role == UserRole.client ? UserRole.escort : UserRole.client;
    // Reset index when switching roles to avoid index out of bounds if we change tab count
    _currentIndex = 0;
    _safeNotifyListeners();

    if (persist && _userModel != null) {
      try {
        final newRoleString = _role == UserRole.escort ? 'escort' : 'client';
        await _firestore.collection('users').doc(_userModel!.uid).update({'role': newRoleString});
      } catch (e) {
        // Rollback on error
        _role = oldRole;
        _safeNotifyListeners();
        rethrow;
      }
    }
  }

  void setRole(UserRole role) {
    _role = role;
    _currentIndex = 0;
    _safeNotifyListeners();
  }

  Future<void> toggleOnlineStatus() async {
    if (_userModel == null) return;
    final newStatus = !(_userModel!.isOnline);
    await updateProfile(
      isOnline: newStatus,
      lastOnline: DateTime.now(),
    );
  }

  Future<void> login(String email, String password) async {
    await _authService.signIn(email, password);
  }

  Future<void> signup({
    required String email,
    required String password,
    String? username,
    String? firstName,
    String? lastName,
    int? age,
    String? gender,
    String? referralCode,
    String role = 'client',
  }) async {
    await _authService.signUp(
      email: email,
      password: password,
      username: username,
      firstName: firstName,
      lastName: lastName,
      age: age,
      gender: gender,
      referralCode: referralCode,
      role: role,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> signInWithGoogle() async {
    await _authService.signInWithGoogle();
  }

  Future<void> signInWithApple() async {
    await _authService.signInWithApple();
  }

  Future<void> logout() async {
    await _authService.signOut();
    _currentIndex = 0;
  }
}
