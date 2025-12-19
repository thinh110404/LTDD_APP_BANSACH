import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  // Đăng ký tài khoản mới
  Future<bool> register(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      
      List<User> users = [];
      if (usersJson != null) {
        final List<dynamic> usersList = json.decode(usersJson);
        users = usersList.map((u) => User.fromJson(u)).toList();
      }

      // Kiểm tra email đã tồn tại chưa
      if (users.any((u) => u.email == user.email)) {
        return false; // Email đã tồn tại
      }

      users.add(user);
      await prefs.setString(_usersKey, json.encode(
        users.map((u) => u.toJson()).toList(),
      ));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Đăng nhập
  Future<bool> login(String email, String matKhau) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      
      if (usersJson == null) return false;

      final List<dynamic> usersList = json.decode(usersJson);
      final users = usersList.map((u) => User.fromJson(u)).toList();

      // Tìm người dùng theo email
      User? user;
      try {
        user = users.firstWhere((u) => u.email == email);
      } catch (e) {
        return false; // Không tìm thấy email
      }

      // Kiểm tra mật khẩu - người dùng phải có mật khẩu để đăng nhập bằng cách này
      if (user.matKhau == null || user.matKhau != matKhau) {
        return false;
      }

      // Lưu thông tin người dùng hiện tại
      await prefs.setString(_currentUserKey, json.encode(user.toJson()));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Lấy thông tin người dùng hiện tại
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      
      if (userJson == null) return null;

      return User.fromJson(json.decode(userJson));
    } catch (e) {
      return null;
    }
  }

  // Cập nhật thông tin người dùng
  Future<bool> updateUser(User updatedUser) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      
      if (usersJson == null) return false;

      final List<dynamic> usersList = json.decode(usersJson);
      List<User> users = usersList.map((u) => User.fromJson(u)).toList();

      // Tìm và cập nhật người dùng
      final index = users.indexWhere((u) => u.email == updatedUser.email);
      if (index == -1) return false;

      users[index] = updatedUser;

      // Lưu lại danh sách người dùng
      await prefs.setString(_usersKey, json.encode(
        users.map((u) => u.toJson()).toList(),
      ));

      // Cập nhật người dùng hiện tại
      await prefs.setString(_currentUserKey, json.encode(updatedUser.toJson()));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Kiểm tra đã đăng nhập chưa
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  // Khởi tạo tài khoản admin mặc định
  Future<void> initializeAdmin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      
      List<User> users = [];
      if (usersJson != null) {
        final List<dynamic> usersList = json.decode(usersJson);
        users = usersList.map((u) => User.fromJson(u)).toList();
      }

      // Kiểm tra xem admin đã tồn tại chưa
      final adminExists = users.any((u) => u.email == 'admin@ebook.com');
      
      if (!adminExists) {
        final admin = User(
          email: 'admin@ebook.com',
          hoTen: 'Quản trị viên',
          soDienThoai: '0123456789',
          matKhau: 'admin123',
          role: 'admin',
        );
        users.add(admin);
        await prefs.setString(_usersKey, json.encode(
          users.map((u) => u.toJson()).toList(),
        ));
      }
    } catch (e) {
      print('Lỗi khởi tạo admin: $e');
    }
  }
}

