import 'package:flutter/material.dart';
import '../services/theme_service.dart';
import '../widgets/theme_toggle.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onThemeChanged; // ← Добавлен параметр

  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _isDarkMode;
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final isDark = await _themeService.getIsDarkMode();
    if (mounted) {
      setState(() {
        _isDarkMode = isDark;
      });
    }
  }

  Future<void> _handleThemeChange(bool isDark) async {
    await _themeService.setDarkMode(isDark);
    
    // Обновляем локальное состояние
    if (mounted) {
      setState(() {
        _isDarkMode = isDark;
      });
    }
    
    // Уведомляем родительский виджет (MyApp) об изменении темы
    widget.onThemeChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Настройки',
          style: textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Внешний вид',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            // Используем вынесенный виджет ThemeToggle
            ThemeToggle(
              initialValue: _isDarkMode,
              onThemeChanged: _handleThemeChange,
            ),
            const Divider(height: 32, thickness: 1),
            Text(
              'О приложении',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
              title: Text(
                'Версия приложения',
                style: textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
              ),
              subtitle: Text(
                'v1.0.0',
                style: textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}