class User {
  final String email;
  final String hoTen;
  final String soDienThoai;
  String? matKhau;
  final String role; // 'user' hoặc 'admin'

  User({
    required this.email,
    required this.hoTen,
    required this.soDienThoai,
    this.matKhau,
    this.role = 'user',
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'hoTen': hoTen,
      'soDienThoai': soDienThoai,
      'matKhau': matKhau ?? '',
      'role': role,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'] as String,
      hoTen: json['hoTen'] as String,
      soDienThoai: json['soDienThoai'] as String,
      matKhau: json['matKhau'] as String?,
      role: json['role'] as String? ?? 'user',
    );
  }

  User copyWith({
    String? email,
    String? hoTen,
    String? soDienThoai,
    String? matKhau,
    String? role,
  }) {
    return User(
      email: email ?? this.email,
      hoTen: hoTen ?? this.hoTen,
      soDienThoai: soDienThoai ?? this.soDienThoai,
      matKhau: matKhau ?? this.matKhau,
      role: role ?? this.role,
    );
  }

  bool get isAdmin => role == 'admin';
}

