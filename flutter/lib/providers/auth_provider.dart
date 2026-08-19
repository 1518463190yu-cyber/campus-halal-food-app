/// auth_provider.dart
/// 认证状态管理，使用 Provider。
/// 通过 AuthService 调用后端 REST API 完成登录/注册，
/// 登录后保存用户信息和 token 到 SharedPreferences。

import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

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
  // 初始化：从 SharedPreferences 恢复登录会话
  // 替代原先的 Firebase authStateChanges 监听。
  // 方法名保持 initAuthListener 不变，以兼容 main.dart 中的调用。
  // ---------------------------------------------------------------------------
  Future<void> initAuthListener() async {
    try {
      // 检查本地是否存在有效 token
      final loggedIn = await _authService.isLoggedIn;
      if (loggedIn) {
        // 从本地存储恢复用户信息
        final user = await _authService.getCurrentUser();
        _user = user;
      } else {
        _user = null;
      }
    } catch (e) {
      // 恢复失败，清除可能残留的无效 token
      await ApiService.clearToken();
      _user = null;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 登录
  // ---------------------------------------------------------------------------
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // 调用 AuthService.signIn，token 和用户数据会自动保存到 SharedPreferences
      final user = await _authService.signIn(
        email: email,
        password: password,
      );
      _user = user;
      _setLoading(false);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 注册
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
      // 调用 AuthService.signUp，token 和用户数据会自动保存到 SharedPreferences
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
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 登出
  // ---------------------------------------------------------------------------
  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    _user = null;
    _setLoading(false);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 重置密码
  // ---------------------------------------------------------------------------
  Future<bool> resetPassword(String email) async {
    _clearError();
    try {
      await _authService.resetPassword(email);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // 更新用户资料
  // ---------------------------------------------------------------------------
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
    String? campusId,
    String? campusName,
  }) async {
    if (_user == null) return;

    try {
      await _authService.updateProfile(
        uid: _user!.id,
        name: name,
        phone: phone,
        avatarUrl: avatarUrl,
        campusId: campusId,
        campusName: campusName,
      );

      // 本地同步更新用户对象
      _user = _user!.copyWith(
        name: name,
        phone: phone,
        avatarUrl: avatarUrl,
        campusId: campusId,
        campusName: campusName,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // 刷新用户数据 (从本地存储重新读取)
  // ---------------------------------------------------------------------------
  Future<void> refreshUser() async {
    if (_user == null) return;
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _user = user;
        notifyListeners();
      }
    } catch (e) {
      // 静默处理刷新失败
    }
  }

  // ---------------------------------------------------------------------------
  // 切换收藏摊位
  // ---------------------------------------------------------------------------
  Future<void> toggleFavoriteStall(String stallId) async {
    if (_user == null) return;

    try {
      await _authService.toggleFavoriteStall(_user!.id, stallId);

      // 本地同步更新收藏列表
      final favorites = List<String>.from(_user!.favoriteStallIds);
      if (favorites.contains(stallId)) {
        favorites.remove(stallId);
      } else {
        favorites.add(stallId);
      }
      _user = _user!.copyWith(favoriteStallIds: favorites);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  bool isFavoriteStall(String stallId) {
    return _user?.favoriteStallIds.contains(stallId) ?? false;
  }

  // ---------------------------------------------------------------------------
  // 增加积分 (下单成功后调用)
  // ---------------------------------------------------------------------------
  Future<void> addLoyaltyPoints({
    required int points,
    required double amountSpent,
  }) async {
    if (_user == null) return;

    try {
      // 调用 AuthService 更新积分 (会同步更新本地存储)
      await _authService.updateLoyaltyPoints(
        uid: _user!.id,
        pointsEarned: points,
        amountSpent: amountSpent,
      );

      // 从本地存储重新读取最新用户数据
      await refreshUser();
    } catch (e) {
      // 静默处理积分更新失败
    }
  }

  // ---------------------------------------------------------------------------
  // 私有辅助方法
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
