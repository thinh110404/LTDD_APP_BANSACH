import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;
  final Function(bool)? onEditingStateChanged;

  const ProfileScreen({
    super.key,
    required this.onThemeChanged,
    this.onEditingStateChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  User? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _obscurePassword = true;

  final _emailController = TextEditingController();
  final _hoTenController = TextEditingController();
  final _soDienThoaiController = TextEditingController();
  final _matKhauController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _hoTenController.dispose();
    _soDienThoaiController.dispose();
    _matKhauController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    final user = await _authService.getCurrentUser();
    setState(() {
      _currentUser = user;
      _isLoading = false;
      if (user != null) {
        _emailController.text = user.email;
        _hoTenController.text = user.hoTen;
        _soDienThoaiController.text = user.soDienThoai;
        _matKhauController.text = user.matKhau ?? '';
      }
    });
  }

  void _setEditing(bool value) {
    setState(() {
      _isEditing = value;
    });
    widget.onEditingStateChanged?.call(value);
  }

  Future<void> _updateUser() async {
    if (_formKey.currentState!.validate() && _currentUser != null) {
      // Chỉ cập nhật mật khẩu nếu người dùng nhập mật khẩu mới
      // Nếu là người dùng Google (matKhau == null), giữ nguyên null
      String? newMatKhau;
      if (_currentUser!.matKhau != null) {
        // Người dùng có mật khẩu, cho phép cập nhật
        newMatKhau = _matKhauController.text.isNotEmpty 
            ? _matKhauController.text 
            : _currentUser!.matKhau;
      } else {
        // Người dùng Google, giữ nguyên null
        newMatKhau = null;
      }

      final updatedUser = _currentUser!.copyWith(
        hoTen: _hoTenController.text.trim(),
        soDienThoai: _soDienThoaiController.text.trim(),
        matKhau: newMatKhau,
      );

      final success = await _authService.updateUser(updatedUser);

      if (success) {
        _setEditing(false);
        setState(() {
          _currentUser = updatedUser;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thông tin thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thông tin thất bại!'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => LoginScreen(
            onThemeChanged: widget.onThemeChanged,
          ),
        ),
        (route) => false,
      );
    }
  }

  void startEditing() {
    _setEditing(true);
  }

  void cancelEditing() {
    _setEditing(false);
    _loadUserInfo(); // Reset về giá trị ban đầu
  }

  void saveUser() {
    _updateUser();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser == null) {
      return const Center(
        child: Text('Không tìm thấy thông tin người dùng'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
              const Center(
                child: CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 50),
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _emailController,
                enabled: false, // Email không được chỉnh sửa
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hoTenController,
                enabled: _isEditing,
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập họ tên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _soDienThoaiController,
                enabled: _isEditing,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  if (value.length < 10) {
                    return 'Số điện thoại không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _matKhauController,
                enabled: _isEditing && _currentUser?.matKhau != null,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: _currentUser?.matKhau == null 
                      ? 'Mật khẩu (Đăng nhập bằng Google)' 
                      : 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: _isEditing && _currentUser?.matKhau != null
                      ? IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  helperText: _currentUser?.matKhau == null
                      ? 'Bạn đang đăng nhập bằng Google, không thể đổi mật khẩu'
                      : null,
                ),
                validator: (value) {
                  // Chỉ validate mật khẩu nếu người dùng có mật khẩu (không phải Google)
                  if (_currentUser?.matKhau != null) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập mật khẩu';
                    }
                    if (value.length < 6) {
                      return 'Mật khẩu phải có ít nhất 6 ký tự';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Đăng Xuất'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

