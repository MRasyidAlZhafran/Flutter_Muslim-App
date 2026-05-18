import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthViewModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();

  String? _error;
  bool _isLoading = false;

  String? get error => _error;
  bool get isLoading => _isLoading;

  // ========== CLEAR ==========
  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearForm() {
    emailController.clear();
    passwordController.clear();
    usernameController.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  // ========== LOGIN ==========
  Future<bool> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _error = "Email dan password wajib diisi";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (response.user != null) {
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = "Login gagal";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // Tangani error spesifik Supabase
      final errorMessage = e.toString();

      if (errorMessage.contains("Invalid login credentials")) {
        _error = "Email atau password salah";
      } else if (errorMessage.contains("email_not_confirmed")) {
        _error = "Email belum dikonfirmasi. Silakan cek inbox Anda.";
      } else if (errorMessage.contains("Email rate limit exceeded")) {
        _error = "Terlalu banyak percobaan. Coba lagi nanti.";
      } else if (errorMessage.contains("network") ||
          errorMessage.contains("SocketException")) {
        _error = "Koneksi internet bermasalah";
      } else {
        _error = "Terjadi kesalahan. Silakan coba lagi.";
      }

      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========== REGISTER ==========
  Future<bool> register() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        usernameController.text.isEmpty) {
      _error = "Semua field wajib diisi";
      notifyListeners();
      return false;
    }

    if (passwordController.text.length < 6) {
      _error = "Password minimal 6 karakter";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. REGISTER KE AUTH
      final response = await Supabase.instance.client.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        data: {
          'username': usernameController.text.trim(),
          'display_name': usernameController.text.trim(),
          'avatar_url': 'https://i.pravatar.cc/300?img=7',
        },
      );

      if (response.user != null) {
        // 2. BUAT PROFILE DI TABEL PROFILES
        await _createUserProfile(
          userId: response.user!.id,
          username: usernameController.text.trim(),
        );

        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = "Register gagal";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========== CREATE USER PROFILE ==========
  Future<void> _createUserProfile({
    required String userId,
    required String username,
  }) async {
    try {
      // Insert ke tabel profiles
      await Supabase.instance.client.from('profiles').insert({
        'id': userId,
        'username': username,
        'total_point': 0,
      });

      print('✅ Profile created for user: $username');
    } catch (e) {
      print('❌ Error creating profile: $e');
      // Jangan throw error, biar register tetap sukses
    }
  }

  // ========== LOGOUT ==========
  Future<void> logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      clearForm();
    } catch (e) {
      // Ignore logout errors
    }
  }

  // ========== GET USER INFO ==========
  User? get currentUser => Supabase.instance.client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  String? get userId => currentUser?.id;
  String? get userEmail => currentUser?.email;
  String? get username => currentUser?.userMetadata?['username'] as String?;
  String? get displayName => username ?? userEmail?.split('@').first;
  String? get avatarUrl => currentUser?.userMetadata?['avatar_url'] as String?;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    super.dispose();
  }

  // ========== UPDATE USERNAME ==========
  Future<bool> updateUsername(String newUsername) async {
    if (newUsername.isEmpty) {
      _error = "Nama tidak boleh kosong";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = currentUser;
      if (user == null) {
        _error = "User tidak ditemukan";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Ambil metadata yang sudah ada
      final currentMetadata = user.userMetadata ?? {};

      // Update di Supabase Auth
      final response = await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          data: {
            ...currentMetadata,
            'username': newUsername,
            'display_name': newUsername,
          },
        ),
      );

      if (response.user != null) {
        // Update juga di tabel profiles (jika ada)
        try {
          await Supabase.instance.client
              .from('profiles')
              .update({'username': newUsername})
              .eq('id', user.id);
        } catch (e) {
          print('⚠️ Gagal update profile di tabel: $e');
          // Tetap lanjut karena update di auth sudah berhasil
        }

        // Refresh session
        await Supabase.instance.client.auth.refreshSession();

        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = "Gagal update username";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
