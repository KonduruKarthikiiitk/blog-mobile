import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://blogs-backend-ktdg.onrender.com/api';
  late SharedPreferences _prefs;

  ApiService(SharedPreferences prefs) {
    _prefs = prefs;
  }

  String? get _token => _prefs.getString('token');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // Test connectivity to backend
  Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/health'),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final data = json.decode(response.body);
        return data;
      } catch (e) {
        throw Exception('Invalid JSON response from server');
      }
    } else {
      String errorMessage = 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
      try {
        final data = json.decode(response.body);
        errorMessage = data['message'] ?? errorMessage;
      } catch (e) {
        // Error parsing error response body
      }
      throw Exception(errorMessage);
    }
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: json.encode({'email': email, 'password': password}),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: json.encode(userData),
      );
      return _handleResponse(response);
    } catch (e) {
      // Re-throw with more context
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: _headers,
      body: json.encode(profileData),
    );
    return _handleResponse(response);
  }

  // Posts endpoints
  Future<Map<String, dynamic>> getPosts({
    int page = 1,
    int limit = 10,
    String? search,
    String? tag,
    String? author,
    String? sort = 'publishedAt',
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      'sort': sort,
      if (search != null) 'search': search,
      if (tag != null) 'tag': tag,
      if (author != null) 'author': author,
    };

    final uri = Uri.parse('$baseUrl/posts').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getPost(String slug) async {
    final response = await http.get(
      Uri.parse('$baseUrl/posts/$slug'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> createPost(Map<String, dynamic> postData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: _headers,
      body: json.encode(postData),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> updatePost(String id, Map<String, dynamic> postData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/posts/$id'),
      headers: _headers,
      body: json.encode(postData),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> deletePost(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/posts/$id'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> likePost(String id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts/$id/like'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> addComment(String id, String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts/$id/comments'),
      headers: _headers,
      body: json.encode({'content': content}),
    );
    return _handleResponse(response);
  }

  // Users endpoints
  Future<Map<String, dynamic>> getUser(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/$id'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> getUserPosts(String id, {
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null) 'status': status,
    };

    final uri = Uri.parse('$baseUrl/users/$id/posts').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    return _handleResponse(response);
  }

  // Upload API
  Future<Map<String, dynamic>> uploadImage(String imagePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload/image'));
    request.headers.addAll(_headers);
    request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }
}
