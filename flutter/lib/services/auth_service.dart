/// auth_service.dart
/// Handles user authentication: sign up, sign in, sign out, password reset,
/// and profile management via Firebase Auth and Firestore.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import 'firebase_service.dart';
import '../utils/constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;
  AuthService._();

  final FirebaseAuth _auth = FirebaseService.auth;
  final FirebaseFirestore _db = FirebaseService.firestore;

  // ---------------------------------------------------------------------------
  // Auth State Stream
  // ---------------------------------------------------------------------------
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool get isLoggedIn => _auth.currentUser != null;

  // ---------------------------------------------------------------------------
  // Sign Up with Email & Password
  // ---------------------------------------------------------------------------
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String name,
    required String campusId,
    required String campusName,
    String phone = '',
    bool isMerchant = false,
  }) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final User? user = credential.user;
      if (user == null) throw Exception('Failed to create user');

      // Create user document in Firestore
      final appUser = AppUser(
        id: user.uid,
        email: email.trim(),
        name: name.trim(),
        phone: phone,
        campusId: campusId,
        campusName: campusName,
        isMerchant: isMerchant,
        createdAt: DateTime.now(),
        lastActiveAt: DateTime.now(),
      );

      await FirebaseService.usersRef.doc(user.uid).set(appUser.toMap());

      // Send email verification
      await user.sendEmailVerification();

      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Sign In with Email & Password
  // ---------------------------------------------------------------------------
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final User? user = credential.user;
      if (user == null) throw Exception('Sign in failed');

      // Fetch user profile from Firestore
      final doc = await FirebaseService.usersRef.doc(user.uid).get();
      if (!doc.exists) {
        throw Exception('User profile not found');
      }

      final appUser = AppUser.fromMap(user.uid, doc.data() as Map<String, dynamic>);

      // Update last active time
      await FirebaseService.usersRef.doc(user.uid).update({
        'lastActiveAt': FieldValue.serverTimestamp(),
      });

      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Out
  // ---------------------------------------------------------------------------
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---------------------------------------------------------------------------
  // Password Reset
  // ---------------------------------------------------------------------------
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Update Profile
  // ---------------------------------------------------------------------------
  Future<void> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? avatarUrl,
    String? campusId,
    String? campusName,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (phone != null) updates['phone'] = phone;
    if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;
    if (campusId != null) updates['campusId'] = campusId;
    if (campusName != null) updates['campusName'] = campusName;

    await FirebaseService.usersRef.doc(uid).update(updates);
  }

  // ---------------------------------------------------------------------------
  // Update Loyalty Points
  // ---------------------------------------------------------------------------
  Future<void> updateLoyaltyPoints({
    required String uid,
    required int pointsEarned,
    required double amountSpent,
  }) async {
    await FirebaseService.usersRef.doc(uid).update({
      'loyaltyPoints': FieldValue.increment(pointsEarned),
      'totalPoints': FieldValue.increment(pointsEarned),
      'totalOrders': FieldValue.increment(1),
      'totalSpent': FieldValue.increment(amountSpent),
    });

    // Update tier based on total points
    final doc = await FirebaseService.usersRef.doc(uid).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final totalPoints = data['totalPoints'] ?? 0;
      final newTier = LoyaltyConfig.getTier(totalPoints);
      if (data['tier'] != newTier) {
        await FirebaseService.usersRef.doc(uid).update({'tier': newTier});
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Fetch User by UID
  // ---------------------------------------------------------------------------
  Future<AppUser?> getUser(String uid) async {
    final doc = await FirebaseService.usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(uid, doc.data() as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // Stream User Profile
  // ---------------------------------------------------------------------------
  Stream<AppUser?> streamUser(String uid) {
    return FirebaseService.usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    });
  }

  // ---------------------------------------------------------------------------
  // Toggle Favorite Stall
  // ---------------------------------------------------------------------------
  Future<void> toggleFavoriteStall(String uid, String stallId) async {
    final doc = await FirebaseService.usersRef.doc(uid).get();
    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;
    final favorites = List<String>.from(data['favoriteStallIds'] ?? []);

    if (favorites.contains(stallId)) {
      favorites.remove(stallId);
    } else {
      favorites.add(stallId);
    }

    await FirebaseService.usersRef.doc(uid).update({
      'favoriteStallIds': favorites,
    });
  }

  // ---------------------------------------------------------------------------
  // Delete Account
  // ---------------------------------------------------------------------------
  Future<void> deleteAccount(String uid) async {
    await FirebaseService.usersRef.doc(uid).delete();
    await _auth.currentUser?.delete();
  }

  // ---------------------------------------------------------------------------
  // Error Handling
  // ---------------------------------------------------------------------------
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
