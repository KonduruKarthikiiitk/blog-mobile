import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  late ApiService _apiService;
  late SharedPreferences _prefs;
  Map<String, dynamic>? _user;
  String? _token;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;
  bool _userLoaded = false;

  AuthProvider({required SharedPreferences prefs}) {
    _prefs = prefs;
    _apiService = ApiService(prefs);
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _token = _prefs.getString('token');
    if (_token != null) {
      _isAuthenticated = true;
      await loadUser();
    }
  }

  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get userLoaded => _userLoaded;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      _token = response['token'];
      _user = response['user'];
      _isAuthenticated = true;
      
      await _prefs.setString('token', _token!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(userData);
      _token = response['token'];
      _user = response['user'];
      _isAuthenticated = true;
      
      await _prefs.setString('token', _token!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadUser() async {
    if (_token == null || _userLoaded) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.getMe();
      _user = response['user'];
      _isAuthenticated = true;
      _userLoaded = true;
    } catch (e) {
      if (e.toString().contains('401') || e.toString().contains('unauthorized')) {
        await logout();
      } else {
        _error = e.toString();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.updateProfile(profileData);
      _user = response['user'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _isAuthenticated = false;
    _isLoading = false;
    _error = null;
    _userLoaded = false;
    
    await _prefs.remove('token');
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearAuth() {
    _user = null;
    _token = null;
    _isAuthenticated = false;
    _isLoading = false;
    _error = null;
    _userLoaded = false;
    notifyListeners();
  }
}
