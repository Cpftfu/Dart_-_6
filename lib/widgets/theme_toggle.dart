// lib/widgets/theme_toggle.dart
import 'package:flutter/material.dart';

class ThemeToggle extends StatelessWidget {
  final bool initialValue;
  final ValueChanged<bool> onThemeChanged;

  const ThemeToggle({
    super.key,
    required this.initialValue,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return SwitchListTile.adaptive(
      title: Text(
        'Темная тема',
        style: textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurface),
      ),
      subtitle: Text(
        initialValue 
            ? 'Используется темное оформление' 
            : 'Используется светлое оформление',
        style: textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      value: initialValue,
      onChanged: onThemeChanged,
      activeColor: theme.colorScheme.primary,
      secondary: Icon(
        initialValue ? Icons.dark_mode : Icons.light_mode,
        color: theme.colorScheme.primary,
      ),
    );
  }
}