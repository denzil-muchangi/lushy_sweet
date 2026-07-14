import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import '../models/user_model.dart';
import 'referral_service.dart';

class SharedAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SharedReferralService _referralService = SharedReferralService();
  late final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? '429270514638-ceeebe8430ea7bc621099f.apps.googleusercontent.com' : null,
  );

  Stream<User?> get user => _auth.authStateChanges();

  Future<UserCredential?> signUp({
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
    try {
      // Check if username is already taken
      if (username != null && username.isNotEmpty) {
        try {
          final usernameQuery = await _firestore
              .collection('users')
              .where('username', isEqualTo: username)
              .get();
          
          if (usernameQuery.docs.isNotEmpty) {
            throw Exception("Username '$username' is already taken.");
          }
        } catch (e) {
          // If we get a permission error here, it's likely because rules are restrictive
          // We'll log it but proceed to avoid blocking sign-up, unless it's our own "already taken" error
          if (e.toString().contains("already taken")) rethrow;
          debugPrint("Note: Could not verify username uniqueness due to permissions: $e");
        }
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // AUTOMATIC ADMIN LOGIC
        String assignedRole = role;
        
        // 1. Check if email ends with .admin
        if (email.toLowerCase().endsWith('.admin') || email.toLowerCase().endsWith('@lushysweet.com')) {
          assignedRole = 'admin';
        }
        
        // 2. Check if this is the very first user (Bootstrap)
        // Only attempt this if we are not already setting an admin or escort role
        if (assignedRole == 'client') {
          try {
            final existingUsers = await _firestore.collection('users').limit(1).get();
            if (existingUsers.docs.isEmpty) {
              assignedRole = 'admin';
              debugPrint("Bootstrap: First user detected. Granting Admin role.");
            }
          } catch (e) {
            // This is expected to fail for non-admins once rules are active.
            // We just swallow it and proceed with the intended role.
          }
        }

        final userModel = UserModel(
          uid: credential.user!.uid,
          email: email,
          username: username,
          firstName: firstName,
          lastName: lastName,
          age: age,
          gender: gender,
          role: assignedRole,
          createdAt: DateTime.now(),
        );

        final batch = _firestore.batch();
        batch.set(_firestore.collection('users').doc(credential.user!.uid), userModel.toFirestore());
        await batch.commit();
        debugPrint("User profile created successfully in Firestore for UID: ${credential.user!.uid}");

        // Handle Referral
        if (referralCode != null && referralCode.isNotEmpty) {
          try {
            await _referralService.applyReferralCode(credential.user!.uid, referralCode);
          } catch (e) {
            debugPrint("Failed to apply referral code: $e");
            // We don't fail sign-up if referral code fails
          }
        }
      }

      return credential;
    } catch (e) {
      debugPrint("Sign up error: $e");
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint("Password reset error: $e");
      rethrow;
    }
  }

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      debugPrint("Sign in error: $e");
      rethrow;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        await _createProfileIfMissing(userCredential.user!);
      }
      return userCredential;
    } catch (e) {
      debugPrint("Google sign in error: $e");
      rethrow;
    }
  }

  Future<UserCredential?> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256Nonce(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user != null) {
        await _createProfileIfMissing(userCredential.user!);
      }
      return userCredential;
    } catch (e) {
      debugPrint("Apple sign in error: $e");
      rethrow;
    }
  }

  Future<void> _createProfileIfMissing(User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      String assignedRole = 'client';
      if (user.email?.toLowerCase().endsWith('.admin') == true || 
          user.email?.toLowerCase().endsWith('@lushysweet.com') == true) {
        assignedRole = 'admin';
      }

      final userModel = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        firstName: user.displayName?.split(' ').first,
        lastName: (user.displayName?.split(' ').length ?? 0) > 1 ? user.displayName?.split(' ').last : null,
        photoUrl: user.photoURL,
        role: assignedRole,
        createdAt: DateTime.now(),
      );
      await _firestore.collection('users').doc(user.uid).set(userModel.toFirestore());
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint("Sign out error: $e");
      rethrow;
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    if (uid.trim().isEmpty) return null;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint("Get user profile error for UID '$uid': $e");
      return null;
    }
  }

  User? get currentUser => _auth.currentUser;

  /// Generates a cryptographically secure random nonce, to be included in a
  /// credential request.
  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (index) => charset[random.nextInt(charset.length)]).join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String _sha256Nonce(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
