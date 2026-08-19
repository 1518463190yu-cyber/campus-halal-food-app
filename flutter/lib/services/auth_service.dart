/// auth_service.dart
/// 用户认证服务，通过 ApiService 调用后端 REST API 完成登录/注册，
/// 并使用 SharedPreferences 持久化 token 和用户信息。

import 'api_service.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;
  AuthService._();

  final ApiService _api = ApiService();

  // ---------------------------------------------------------------------------
  // 登录状态检查
  // ---------------------------------------------------------------------------

  /// 检查用户是否已登录 (本地是否存在有效 token)
  Future<bool> get isLoggedIn async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }

  // ---------------------------------------------------------------------------
  // 登录
  // ---------------------------------------------------------------------------

  /// 用户登录
  /// 调用 ApiService.login，token 和用户数据会自动保存到 SharedPreferences
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // 调用后端登录接口 (用户名使用邮箱)
      final response = await _api.login(email, password);

      // 解析返回的用户数据
      final userData = response['user'] as Map<String, dynamic>? ?? response;
      final user = _parseUserFromApi(userData);

      // 确保用户数据已保存到本地
      await ApiService.saveUserData(userData);

      return user;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('登录失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 注册
  // ---------------------------------------------------------------------------

  /// 用户注册
  /// 调用 ApiService.register，token 和用户数据会自动保存到 SharedPreferences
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
      // 调用后端注册接口
      final response = await _api.register(name, email, password, phone);

      // 解析返回的用户数据
      final userData = response['user'] as Map<String, dynamic>? ?? response;

      // 补充注册时选择的校园信息 (后端可能未返回)
      userData['campusId'] = userData['campusId'] ?? campusId;
      userData['campusName'] = userData['campusName'] ?? campusName;
      userData['isMerchant'] = userData['isMerchant'] ?? isMerchant;

      final user = _parseUserFromApi(userData);

      // 保存用户数据到本地
      await ApiService.saveUserData(userData);

      return user;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('注册失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 登出
  // ---------------------------------------------------------------------------

  /// 用户登出，清除本地 token 和用户数据
  Future<void> signOut() async {
    await ApiService.clearToken();
  }

  // ---------------------------------------------------------------------------
  // 获取当前用户 (从本地存储恢复)
  // ---------------------------------------------------------------------------

  /// 从 SharedPreferences 读取当前登录的用户信息
  Future<AppUser?> getCurrentUser() async {
    final userData = await ApiService.getUserData();
    if (userData == null) return null;
    return _parseUserFromApi(userData);
  }

  // ---------------------------------------------------------------------------
  // 重置密码
  // ---------------------------------------------------------------------------

  /// 请求重置密码，调用后端接口发送重置邮件
  Future<void> resetPassword(String email) async {
    try {
      await _api.postRequest('/auth/reset-password', body: {
        'email': email.trim(),
      });
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('重置密码请求失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 更新用户资料
  // ---------------------------------------------------------------------------

  /// 更新用户资料，调用后端接口并同步本地存储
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

    try {
      // 调用后端更新接口
      await _api.putRequest('/users/profile', body: updates);

      // 同步更新本地存储的用户数据
      final userData = await ApiService.getUserData();
      if (userData != null) {
        userData.addAll(updates);
        await ApiService.saveUserData(userData);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('更新资料失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 更新积分
  // ---------------------------------------------------------------------------

  /// 更新用户积分，调用后端接口并同步本地存储
  Future<void> updateLoyaltyPoints({
    required String uid,
    required int pointsEarned,
    required double amountSpent,
  }) async {
    try {
      // 调用后端更新积分接口
      final response = await _api.putRequest('/users/loyalty-points', body: {
        'pointsEarned': pointsEarned,
        'amountSpent': amountSpent,
      });

      // 如果后端返回了更新后的用户数据，同步到本地
      Map<String, dynamic>? updatedUserData;
      if (response is Map<String, dynamic>) {
        updatedUserData = response['user'] as Map<String, dynamic>?;
      }

      if (updatedUserData != null) {
        await ApiService.saveUserData(updatedUserData);
      } else {
        // 后端未返回完整用户数据，本地乐观更新
        final userData = await ApiService.getUserData();
        if (userData != null) {
          userData['loyaltyPoints'] =
              ApiService.parseInt(userData['loyaltyPoints']) + pointsEarned;
          userData['totalPoints'] =
              ApiService.parseInt(userData['totalPoints']) + pointsEarned;
          userData['totalOrders'] =
              ApiService.parseInt(userData['totalOrders']) + 1;
          userData['totalSpent'] =
              ApiService.parseDouble(userData['totalSpent']) + amountSpent;

          // 根据总积分更新等级
          final totalPoints = ApiService.parseInt(userData['totalPoints']);
          userData['tier'] = LoyaltyConfig.getTier(totalPoints);

          await ApiService.saveUserData(userData);
        }
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('更新积分失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // 切换收藏摊位
  // ---------------------------------------------------------------------------

  /// 切换收藏摊位状态，调用后端接口并同步本地存储
  Future<void> toggleFavoriteStall(String uid, String stallId) async {
    try {
      // 调用后端收藏接口 (toggle 语义)
      await _api.postRequest('/users/favorites', body: {
        'stallId': stallId,
      });

      // 同步更新本地存储
      final userData = await ApiService.getUserData();
      if (userData != null) {
        final favorites =
            List<String>.from(userData['favoriteStallIds'] ?? []);
        if (favorites.contains(stallId)) {
          favorites.remove(stallId);
        } else {
          favorites.add(stallId);
        }
        userData['favoriteStallIds'] = favorites;
        await ApiService.saveUserData(userData);
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw Exception('更新收藏失败: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // API JSON → AppUser 转换
  // 不使用 AppUser.fromMap，因为它依赖 Firestore 的 Timestamp 类型；
  // REST API 返回的日期为 ISO 字符串或时间戳，需要用 ApiService 的辅助方法解析。
  // ---------------------------------------------------------------------------
  AppUser _parseUserFromApi(Map<String, dynamic> data) {
    return AppUser(
      id: ApiService.parseString(data['id']),
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      campusId: data['campusId'] ?? '',
      campusName: data['campusName'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      loyaltyPoints: ApiService.parseInt(data['loyaltyPoints']),
      totalPoints: ApiService.parseInt(data['totalPoints']),
      totalOrders: ApiService.parseInt(data['totalOrders']),
      totalSpent: ApiService.parseDouble(data['totalSpent']),
      tier: data['tier'] ?? 'Bronze',
      isMerchant: ApiService.parseBool(data['isMerchant']),
      favoriteStallIds: ApiService.parseStringList(data['favoriteStallIds']),
      savedCouponIds: ApiService.parseStringList(data['savedCouponIds']),
      createdAt: ApiService.parseDateTime(data['createdAt']),
      lastActiveAt: ApiService.parseDateTime(data['lastActiveAt']),
    );
  }
}
