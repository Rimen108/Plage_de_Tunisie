import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class ThemeSwitchTile extends StatelessWidget {
  const ThemeSwitchTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDarkMode;

    return SwitchListTile(
      value: isDark,
      onChanged: (value) => theme.toggleTheme(value),
      secondary: Icon(
        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: const Text('Mode sombre'),
      subtitle: Text(
        isDark
            ? 'Le thème nuit est activé'
            : 'Le thème clair est activé',
      ),
      activeThumbColor: Theme.of(context).colorScheme.primary,
    );
  }
}
