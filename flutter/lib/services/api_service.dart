/// api_service.dart
/// API 服务层，负责与后端 REST API (http://localhost:3000/api) 通信。
/// 提供认证、分类/摊位/食物、优惠券、订单、积分、商家等接口。
/// 使用 http 包发送请求，使用 shared_preferences 管理 token。

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  ApiService._();
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;

  /// 后端 API 基础地址
  /// Android 模拟器使用 10.0.2.2 映射到宿主机 localhost
  /// iOS 模拟器可直接使用 localhost
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  /// SharedPreferences 中存储 token 和用户数据的键名
  static const String _tokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  /// 请求超时时间
  static const Duration _timeout = Duration(seconds: 15);

  // ===========================================================================
  // Token 管理
  // ===========================================================================

  /// 获取当前存储的认证 token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// 保存认证 token 到 SharedPreferences
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// 清除认证 token
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userDataKey);
  }

  /// 保存用户数据 (JSON 字符串) 到 SharedPreferences
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(userData));
  }

  /// 从 SharedPreferences 读取用户数据
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userDataKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// 构建请求头 (含认证 token)
  static Future<Map<String, String>> _buildHeaders({
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // ===========================================================================
  // 通用 HTTP 请求方法 (公开，供其他 service 调用自定义端点)
  // ===========================================================================

  /// 通用 GET 请求
  Future<dynamic> getRequest(String endpoint, {Map<String, dynamic>? queryParams}) async {
    return _get(endpoint, queryParams: queryParams);
  }

  /// 通用 POST 请求
  Future<dynamic> postRequest(String endpoint, {Map<String, dynamic>? body}) async {
    return _post(endpoint, body: body);
  }

  /// 通用 PUT 请求
  Future<dynamic> putRequest(String endpoint, {Map<String, dynamic>? body}) async {
    return _put(endpoint, body: body);
  }

  // ===========================================================================
  // HTTP 请求辅助方法 (内部使用)
  // ===========================================================================

  /// 发送 GET 请求
  Future<dynamic> _get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    final uri = _buildUri(endpoint, queryParams);
    final headers = await _buildHeaders();

    final response = await http.get(uri, headers: headers).timeout(_timeout);
    return _handleResponse(response);
  }

  /// 发送 POST 请求
  Future<dynamic> _post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _buildUri(endpoint);
    final headers = await _buildHeaders();

    final response = await http
        .post(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
        .timeout(_timeout);
    return _handleResponse(response);
  }

  /// 发送 PUT 请求
  Future<dynamic> _put(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _buildUri(endpoint);
    final headers = await _buildHeaders();

    final response = await http
        .put(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
        .timeout(_timeout);
    return _handleResponse(response);
  }

  /// 发送 DELETE 请求
  Future<dynamic> _delete(String endpoint, {Map<String, dynamic>? queryParams}) async {
    final uri = _buildUri(endpoint, queryParams);
    final headers = await _buildHeaders();

    final response = await http.delete(uri, headers: headers).timeout(_timeout);
    return _handleResponse(response);
  }

  /// 构建 URI (拼接 baseUrl + endpoint + query 参数)
  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    if (queryParams == null || queryParams.isEmpty) {
      return Uri.parse('$base$path');
    }

    // 过滤值为 null 的参数
    final filtered = <String, String>{};
    queryParams.forEach((key, value) {
      if (value != null) {
        filtered[key] = value.toString();
      }
    });

    return Uri.parse('$base$path').replace(queryParameters: filtered);
  }

  /// 处理 HTTP 响应，解析 JSON 并检查状态码
  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    // 尝试解析 JSON 响应体
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        // 非 JSON 响应，使用原始文本
        data = response.body;
      }
    }

    // 检查 HTTP 状态码
    if (statusCode >= 200 && statusCode < 300) {
      return data;
    }

    // 错误处理：提取错误消息
    String errorMessage;
    if (data is Map<String, dynamic>) {
      errorMessage = data['message'] ??
          data['error'] ??
          data['msg'] ??
          '请求失败 (HTTP $statusCode)';
    } else {
      errorMessage = '请求失败 (HTTP $statusCode)';
    }

    // 401 未授权：清除 token
    if (statusCode == 401) {
      clearToken();
      throw ApiException('登录已过期，请重新登录', statusCode);
    }

    throw ApiException(errorMessage, statusCode);
  }

  // ===========================================================================
  // 认证接口
  // ===========================================================================

  /// 用户登录
  /// [username] 用户名或邮箱
  /// [password] 密码
  /// 返回包含 token 和用户信息的 Map
  Future<Map<String, dynamic>> login(String username, String password) async {
    final data = await _post('/auth/login', body: {
      'username': username,
      'password': password,
    });

    // 登录成功后保存 token
    if (data is Map<String, dynamic>) {
      final token = data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        await saveToken(token);
      }
      // 保存用户数据
      final userData = data['user'] as Map<String, dynamic>?;
      if (userData != null) {
        await saveUserData(userData);
      }
      return data;
    }

    throw ApiException('登录响应格式错误', 0);
  }

  /// 用户注册
  /// [name] 姓名
  /// [email] 邮箱
  /// [password] 密码
  /// [phone] 手机号
  /// 返回包含 token 和用户信息的 Map
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    final data = await _post('/auth/register', body: {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
    });

    // 注册成功后保存 token
    if (data is Map<String, dynamic>) {
      final token = data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        await saveToken(token);
      }
      // 保存用户数据
      final userData = data['user'] as Map<String, dynamic>?;
      if (userData != null) {
        await saveUserData(userData);
      }
      return data;
    }

    throw ApiException('注册响应格式错误', 0);
  }

  // ===========================================================================
  // 分类和摊位接口
  // ===========================================================================

  /// 获取所有分类
  Future<List<dynamic>> getCategories() async {
    final data = await _get('/categories');
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  /// 获取摊位列表
  /// [category] 可选分类筛选
  Future<List<dynamic>> getStalls({String? category}) async {
    final data = await _get('/stalls', queryParams: {
      if (category != null) 'category': category,
    });
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  /// 根据 ID 获取单个摊位
  Future<Map<String, dynamic>> getStallById(int id) async {
    final data = await _get('/stalls/$id');
    if (data is Map<String, dynamic>) {
      // 兼容 { data: {...} } 格式
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    throw ApiException('获取摊位信息失败', 0);
  }

  /// 获取食物列表
  /// [category] 可选分类筛选
  /// [search] 可选搜索关键词
  /// [popular] 是否只获取热门食物
  Future<List<dynamic>> getFoods({
    String? category,
    String? search,
    bool? popular,
  }) async {
    final data = await _get('/foods', queryParams: {
      if (category != null) 'category': category,
      if (search != null) 'search': search,
      if (popular != null) 'popular': popular,
    });
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  /// 根据 ID 获取单个食物
  Future<Map<String, dynamic>> getFoodById(int id) async {
    final data = await _get('/foods/$id');
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    throw ApiException('获取食物信息失败', 0);
  }

  // ===========================================================================
  // 优惠券接口
  // ===========================================================================

  /// 获取优惠券列表
  Future<List<dynamic>> getCoupons() async {
    final data = await _get('/coupons');
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  // ===========================================================================
  // 订单接口
  // ===========================================================================

  /// 创建订单
  /// [orderData] 订单数据 (包含商品、金额、支付方式等)
  /// 返回包含订单 ID、取餐码等信息的 Map
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    final data = await _post('/orders', body: orderData);
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    throw ApiException('创建订单失败', 0);
  }

  /// 获取用户订单列表
  Future<List<dynamic>> getOrders() async {
    final data = await _get('/orders');
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  // ===========================================================================
  // 积分接口
  // ===========================================================================

  /// 获取用户积分信息
  Future<Map<String, dynamic>> getRewards() async {
    final data = await _get('/rewards');
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    throw ApiException('获取积分信息失败', 0);
  }

  // ===========================================================================
  // 商家接口
  // ===========================================================================

  /// 获取商家订单列表
  /// [status] 可选状态筛选
  Future<List<dynamic>> getMerchantOrders({String? status}) async {
    final data = await _get('/merchant/orders', queryParams: {
      if (status != null) 'status': status,
    });
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  /// 获取商家仪表盘数据
  Future<Map<String, dynamic>> getMerchantDashboard() async {
    final data = await _get('/merchant/dashboard');
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    throw ApiException('获取商家仪表盘失败', 0);
  }

  /// 获取商家销售数据
  Future<List<dynamic>> getMerchantSales() async {
    final data = await _get('/merchant/sales');
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  /// 获取商家热销商品
  Future<List<dynamic>> getMerchantTopSelling() async {
    final data = await _get('/merchant/top-selling');
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List;
    }
    return [];
  }

  // ===========================================================================
  // JSON 类型转换辅助方法 (静态)
  // 供 auth_service、order_provider 等将 API JSON 转换为模型对象使用
  // ===========================================================================

  /// 将动态值安全转换为 double
  static double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    if (value is num) return value.toDouble();
    return 0.0;
  }

  /// 将动态值安全转换为 int
  static int parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  /// 将动态值安全转换为 bool
  static bool parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  /// 将动态值安全转换为字符串
  static String parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  /// 将动态值安全转换为 List<String>
  static List<String> parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e?.toString() ?? '').toList();
    }
    return [];
  }

  /// 将动态值安全转换为 DateTime
  /// 支持 ISO 8601 字符串、时间戳 (毫秒/秒)、null
  static DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      // 判断是秒还是毫秒
      if (value > 1e12) {
        // 毫秒时间戳
        return DateTime.fromMillisecondsSinceEpoch(value);
      } else {
        // 秒时间戳
        return DateTime.fromMillisecondsSinceEpoch(value * 1000);
      }
    }
    if (value is double) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    return null;
  }
}

/// API 异常类
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
