import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProvider with ChangeNotifier {
  final SharedAuthService _authService = SharedAuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AdminProvider() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
      _authService.user.listen((User? user) {
        if (user != null) {
          _checkRole(user.uid);
        } else {
          _isAuthenticated = false;
          _isAdmin = false;
          _safeNotifyListeners();
        }
      });
    });
  }

  void _safeNotifyListeners() {
    final scheduler = WidgetsBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks || 
        scheduler.schedulerPhase == SchedulerPhase.midFrameMicrotasks) {
      scheduler.addPostFrameCallback((_) {
        if (hasListeners) _safeNotifyListeners();
      });
    } else {
      _safeNotifyListeners();
    }
  }

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated && _isAdmin;

  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> _checkAuth() async {
    final user = _authService.currentUser;
    if (user != null) {
      await _checkRole(user.uid);
    }
  }

  Future<void> _checkRole(String uid) async {
    _isLoading = true;
    _safeNotifyListeners();
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final userData = UserModel.fromFirestore(doc);
        _isAdmin = userData.isAdmin;
        _isAuthenticated = true;
      } else {
        _isAdmin = false;
        _isAuthenticated = false;
      }
    } catch (e) {
      debugPrint("Error checking admin role: $e");
      _isAdmin = false;
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final credential = await _authService.signIn(email, password);
      if (credential?.user != null) {
        // Force check the role immediately after sign in
        final doc = await _firestore.collection('users').doc(credential!.user!.uid).get();
        if (doc.exists) {
          final userData = UserModel.fromFirestore(doc);
          if (userData.isAdmin) {
            _isAdmin = true;
            _isAuthenticated = true;
            _safeNotifyListeners();
            return null; // Success
          }
        }
        // If we reach here, either doc doesn't exist or user is not admin
        await _authService.signOut();
        return "Access denied. You do not have administrator privileges.";
      }
      return "Invalid credentials.";
    } catch (e) {
      debugPrint("Admin login error: $e");
      return e.toString();
    }
  }

  Future<String?> register(String email, String password, String name) async {
    try {
      final credential = await _authService.signUp(
        email: email,
        password: password,
        firstName: name,
        role: 'admin',
      );
      if (credential?.user != null) {
        // SharedAuthService.signUp already saves the user to Firestore,
        // but it might not set all the fields we want (like isAdmin is derived from role).
        // Actually UserModel.fromFirestore checks role == 'admin'.
        
        _isAdmin = true;
        _isAuthenticated = true;
        _safeNotifyListeners();
        return null; // Success
      }
      return "Registration failed.";
    } catch (e) {
      debugPrint("Admin registration error: $e");
      return e.toString();
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      final credential = await _authService.signInWithGoogle();
      if (credential?.user != null) {
        final doc = await _firestore.collection('users').doc(credential!.user!.uid).get();
        if (doc.exists) {
          final userData = UserModel.fromFirestore(doc);
          if (userData.isAdmin) {
            _isAdmin = true;
            _isAuthenticated = true;
            _safeNotifyListeners();
            return null;
          }
          await _authService.signOut();
          return "Access denied. You do not have administrator privileges.";
        } else {
          // Create new admin user
          final user = UserModel(
            uid: credential!.user!.uid,
            email: credential!.user!.email ?? '',
            firstName: credential!.user!.displayName,
            photoUrl: credential!.user!.photoURL,
            role: 'admin',
            createdAt: DateTime.now(),
          );
          await _firestore.collection('users').doc(user.uid).set(user.toFirestore());
          _isAdmin = true;
          _isAuthenticated = true;
          _safeNotifyListeners();
          return null;
        }
      }
      return "Sign in cancelled.";
    } catch (e) {
      debugPrint("Admin Google login error: $e");
      return e.toString();
    }
  }

  Future<String?> signInWithApple() async {
    try {
      final credential = await _authService.signInWithApple();
      if (credential?.user != null) {
        final doc = await _firestore.collection('users').doc(credential!.user!.uid).get();
        if (doc.exists) {
          final userData = UserModel.fromFirestore(doc);
          if (userData.isAdmin) {
            _isAdmin = true;
            _isAuthenticated = true;
            _safeNotifyListeners();
            return null;
          }
          await _authService.signOut();
          return "Access denied. You do not have administrator privileges.";
        } else {
          // Create new admin user
          final user = UserModel(
            uid: credential!.user!.uid,
            email: credential!.user!.email ?? '',
            firstName: credential!.user!.displayName,
            role: 'admin',
            createdAt: DateTime.now(),
          );
          await _firestore.collection('users').doc(user.uid).set(user.toFirestore());
          _isAdmin = true;
          _isAuthenticated = true;
          _safeNotifyListeners();
          return null;
        }
      }
      return "Sign in cancelled.";
    } catch (e) {
      debugPrint("Admin Apple login error: $e");
      return e.toString();
    }
  }

  void logout() async {
    await _authService.signOut();
  }
}
