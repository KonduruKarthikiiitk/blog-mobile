import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PostsProvider with ChangeNotifier {
  ApiService? _apiService;
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;
  Map<String, dynamic>? _pagination;
  bool _isInitialized = false;

  PostsProvider() {
    _initializeApiService();
  }

  Future<void> _initializeApiService() async {
    final prefs = await SharedPreferences.getInstance();
    _apiService = ApiService(prefs);
    
    // Test connection on initialization
    final isConnected = await _apiService!.testConnection();
    if (!isConnected) {
      _error = 'Unable to connect to server. Please check your internet connection.';
    }
    
    _isInitialized = true;
  }

  List<Map<String, dynamic>> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;
  Map<String, dynamic>? get pagination => _pagination;

  Future<void> loadPosts({
    bool refresh = false,
    String? search,
    String? tag,
    String? author,
    String? sort = 'publishedAt',
    int? limit,
  }) async {
    // Wait for API service to be initialized
    while (!_isInitialized) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (refresh) {
      _currentPage = 1;
      _posts.clear();
      _hasMore = true;
      _pagination = null;
    }

    if (_isLoading) return;
    
    if (!_hasMore) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService!.getPosts(
        page: _currentPage,
        limit: limit ?? 10,
        search: search,
        tag: tag,
        author: author,
        sort: sort,
      );

      final newPosts = List<Map<String, dynamic>>.from(response['posts']);
      
      if (refresh) {
        _posts = newPosts;
      } else {
        _posts.addAll(newPosts);
      }

      _currentPage++;
      _pagination = response['pagination'];
      _hasMore = response['pagination']['hasNext'] ?? false;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> getPost(String slug) async {
    if (_apiService == null) return null;
    try {
      final response = await _apiService!.getPost(slug);
      return response['post'];
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> createPost(Map<String, dynamic> postData) async {
    if (_apiService == null) {
      return false;
    }
    
    try {
      await _apiService!.createPost(postData);
      await loadPosts(refresh: true);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePost(String id, Map<String, dynamic> postData) async {
    if (_apiService == null) return false;
    try {
      await _apiService!.updatePost(id, postData);
      await loadPosts(refresh: true);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePost(String id) async {
    if (_apiService == null) return false;
    try {
      await _apiService!.deletePost(id);
      _posts.removeWhere((post) => post['_id'] == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> likePost(String id) async {
    if (_apiService == null) return false;
    try {
      await _apiService!.likePost(id);
      // Update local post data
      final postIndex = _posts.indexWhere((post) => post['_id'] == id);
      if (postIndex != -1) {
        final post = _posts[postIndex];
        final isLiked = post['likes']?.contains(post['author']?['_id']) ?? false;
        if (isLiked) {
          post['likes']?.remove(post['author']?['_id']);
        } else {
          post['likes']?.add(post['author']?['_id']);
        }
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addComment(String id, String content) async {
    if (_apiService == null) return false;
    try {
      await _apiService!.addComment(id, content);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void setCurrentPage(int page) {
    _currentPage = page;
  }

  void reset() {
    _posts.clear();
    _isLoading = false;
    _error = null;
    _currentPage = 1;
    _hasMore = true;
    _pagination = null;
    notifyListeners();
  }
}
