/// auth_provider.dart
/// State management for authentication using Provider.
/// Manages user session, login/logout state, and profile data.

import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get errorMessage => _errorMessage;
  bool get isInitialized => _isInitialized;

  // ---------------------------------------------------------------------------
  // Initialize auth state listener
  // ---------------------------------------------------------------------------
  void initAuthListener() {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        await _loadUserProfile(firebaseUser.uid);
        // Save FCM token
        await NotificationService().saveTokenToUser(firebaseUser.uid);
      } else {
        _user = null;
        _isInitialized = true;
        notifyListeners();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Load user profile from Firestore
  // ---------------------------------------------------------------------------
  Future<void> _loadUserProfile(String uid) async {
    try {
      final user = await _authService.getUser(uid);
      _user = user;
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Up
  // ---------------------------------------------------------------------------
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String campusId,
    required String campusName,
    String phone = '',
    bool isMerchant = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        campusId: campusId,
        campusName: campusName,
        phone: phone,
        isMerchant: isMerchant,
      );
      _user = user;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Sign In
  // ---------------------------------------------------------------------------
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await _authService.signIn(
        email: email,
        password: password,
      );
      _user = user;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Out
  // ---------------------------------------------------------------------------
  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _user = null;
    _setLoading(false);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Reset Password
  // ---------------------------------------------------------------------------
  Future<bool> resetPassword(String email) async {
    _clearError();
    try {
      await _authService.resetPassword(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Update Profile
  // ---------------------------------------------------------------------------
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
    String? campusId,
    String? campusName,
  }) async {
    if (_user == null) return;

    await _authService.updateProfile(
      uid: _user!.id,
      name: name,
      phone: phone,
      avatarUrl: avatarUrl,
      campusId: campusId,
      campusName: campusName,
    );

    _user = _user!.copyWith(
      name: name,
      phone: phone,
      avatarUrl: avatarUrl,
      campusId: campusId,
      campusName: campusName,
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Refresh User Data
  // ---------------------------------------------------------------------------
  Future<void> refreshUser() async {
    if (_user == null) return;
    final user = await _authService.getUser(_user!.id);
    if (user != null) {
      _user = user;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Toggle Favorite Stall
  // ---------------------------------------------------------------------------
  Future<void> toggleFavoriteStall(String stallId) async {
    if (_user == null) return;
    await _authService.toggleFavoriteStall(_user!.id, stallId);

    final favorites = List<String>.from(_user!.favoriteStallIds);
    if (favorites.contains(stallId)) {
      favorites.remove(stallId);
    } else {
      favorites.add(stallId);
    }
    _user = _user!.copyWith(favoriteStallIds: favorites);
    notifyListeners();
  }

  bool isFavoriteStall(String stallId) {
    return _user?.favoriteStallIds.contains(stallId) ?? false;
  }

  // ---------------------------------------------------------------------------
  // Add Loyalty Points (called after order completion)
  // ---------------------------------------------------------------------------
  Future<void> addLoyaltyPoints({
    required int points,
    required double amountSpent,
  }) async {
    if (_user == null) return;
    await _authService.updateLoyaltyPoints(
      uid: _user!.id,
      pointsEarned: points,
      amountSpent: amountSpent,
    );
    await refreshUser();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
