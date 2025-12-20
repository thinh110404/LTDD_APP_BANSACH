import 'package:flutter/material.dart';
import '../services/theme_service.dart';

class ThemeToggleButton extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const ThemeToggleButton({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton> {
  final _themeService = ThemeService();
  ThemeMode _currentThemeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final themeMode = await _themeService.getThemeMode();
    if (mounted) {
      setState(() {
        _currentThemeMode = themeMode;
      });
    }
  }

  Future<void> _toggleTheme() async {
    ThemeMode newThemeMode;
    if (_currentThemeMode == ThemeMode.light) {
      newThemeMode = ThemeMode.dark;
    } else if (_currentThemeMode == ThemeMode.dark) {
      newThemeMode = ThemeMode.light;
    } else {
      // Nếu là system, chuyển sang light
      newThemeMode = ThemeMode.light;
    }

    await _themeService.saveThemeMode(newThemeMode);
    if (mounted) {
      setState(() {
        _currentThemeMode = newThemeMode;
      });
      widget.onThemeChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newThemeMode == ThemeMode.dark
                ? 'Đã chuyển sang chế độ tối'
                : 'Đã chuyển sang chế độ sáng',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _currentThemeMode == ThemeMode.dark
            ? Icons.dark_mode
            : Icons.light_mode,
      ),
      tooltip: _currentThemeMode == ThemeMode.dark
          ? 'Chế độ tối'
          : 'Chế độ sáng',
      onPressed: _toggleTheme,
    );
  }
}

