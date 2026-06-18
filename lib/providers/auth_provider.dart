import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  /// Validasi lokal/dummy — tidak terhubung ke backend.
  ///
  /// Kredensial demo:
  /// - Email: user@mymovies.com
  /// - Password: 123456
  bool login({required String email, required String password}) {
    _errorMessage = null;

    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty || trimmedPassword.isEmpty) {
      _errorMessage = 'Email dan password wajib diisi.';
      notifyListeners();
      return false;
    }

    final emailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(trimmedEmail);
    if (!emailValid) {
      _errorMessage = 'Format email tidak valid.';
      notifyListeners();
      return false;
    }

    if (trimmedPassword.length < 6) {
      _errorMessage = 'Password minimal 6 karakter.';
      notifyListeners();
      return false;
    }

    if (trimmedEmail != 'user@mymovies.com' || trimmedPassword != '123456') {
      _errorMessage = 'Email atau password salah.';
      notifyListeners();
      return false;
    }

    _isAuthenticated = true;
    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();
  }
}
