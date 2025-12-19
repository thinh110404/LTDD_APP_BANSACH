import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';
import '../widgets/theme_toggle_button.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class MainScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const MainScreen({super.key, required this.onThemeChanged});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final _profileKey = GlobalKey<State<ProfileScreen>>();
  bool _isProfileEditing = false;
  final _authService = AuthService();
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = await _authService.getCurrentUser();
    setState(() {
      _currentUser = user;
      _isLoading = false;
    });
  }

  String _getAppBarTitle() {
    if (_isLoading) return 'Ứng dụng eBook';
    
    switch (_currentIndex) {
      case 0:
        return 'Trang Chủ';
      case 1:
        if (_currentUser?.isAdmin == true) {
          return 'Quản Trị';
        }
        return 'Thông Tin';
      case 2:
        return 'Thông Tin';
      default:
        return 'Ứng dụng eBook';
    }
  }

  int _getTabCount() {
    if (_isLoading) return 2;
    return _currentUser?.isAdmin == true ? 3 : 2;
  }

  List<Widget> _getAppBarActions() {
    final actions = <Widget>[
      ThemeToggleButton(onThemeChanged: widget.onThemeChanged),
    ];

    // Thêm các action buttons của ProfileScreen khi ở tab Profile
    final profileIndex = _currentUser?.isAdmin == true ? 2 : 1;
    if (_currentIndex == profileIndex) {
      if (!_isProfileEditing) {
        actions.insert(
          0,
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                final state = _profileKey.currentState;
                if (state != null && state is State<ProfileScreen>) {
                  (state as dynamic).startEditing();
                }
              },
            ),
        );
      } else {
        actions.insertAll(
          0,
          [
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                final state = _profileKey.currentState;
                if (state != null && state is State<ProfileScreen>) {
                  (state as dynamic).saveUser();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                final state = _profileKey.currentState;
                if (state != null && state is State<ProfileScreen>) {
                  (state as dynamic).cancelEditing();
                }
              },
            ),
          ],
        );
      }
    }

    return actions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        automaticallyImplyLeading: false,
        actions: _getAppBarActions(),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentUser?.isAdmin == true
              ? IndexedStack(
                  index: _currentIndex,
                  children: [
                    const HomeScreen(),
                    const AdminScreen(),
                    ProfileScreen(
                      key: _profileKey,
                      onThemeChanged: widget.onThemeChanged,
                      onEditingStateChanged: (isEditing) {
                        setState(() {
                          _isProfileEditing = isEditing;
                        });
                      },
                    ),
                  ],
                )
              : IndexedStack(
                  index: _currentIndex,
                  children: [
                    const HomeScreen(),
                    ProfileScreen(
                      key: _profileKey,
                      onThemeChanged: widget.onThemeChanged,
                      onEditingStateChanged: (isEditing) {
                        setState(() {
                          _isProfileEditing = isEditing;
                        });
                      },
                    ),
                  ],
                ),
      bottomNavigationBar: _isLoading
          ? null
          : BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                  // Reset editing state khi chuyển tab
                  final profileIndex = _currentUser?.isAdmin == true ? 2 : 1;
                  if (index != profileIndex) {
                    _isProfileEditing = false;
                  }
                });
              },
              items: _currentUser?.isAdmin == true
                  ? const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: 'Trang Chủ',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.admin_panel_settings),
                        label: 'Quản Trị',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Thông Tin',
                      ),
                    ]
                  : const [
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home),
                        label: 'Trang Chủ',
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(Icons.person),
                        label: 'Thông Tin',
                      ),
                    ],
            ),
    );
  }
}

