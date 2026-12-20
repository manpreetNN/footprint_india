import 'package:flutter/material.dart';

import '../footprint_app.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.language,
    required this.themeMode,
    required this.readingScale,
    required this.isAuthenticated,
    required this.onSignOut,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onReadingScaleChanged,
  });

  final String language;
  final String themeMode;
  final double readingScale;
  final bool isAuthenticated;
  final VoidCallback onSignOut;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String> onThemeChanged;
  final ValueChanged<double> onReadingScaleChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'YOUR EXPERIENCE',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: const Text('Language'),
                  subtitle: const Text('Place reports and app language'),
                  trailing: DropdownButton<String>(
                    value: language,
                    underline: const SizedBox.shrink(),
                    items: appLanguages
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.$2,
                            child: Text(item.$1),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) onLanguageChanged(value);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Appearance'),
                  trailing: DropdownButton<String>(
                    value: themeMode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'dark', child: Text('Dark')),
                      DropdownMenuItem(value: 'light', child: Text('Light')),
                      DropdownMenuItem(value: 'system', child: Text('System')),
                    ],
                    onChanged: (value) {
                      if (value != null) onThemeChanged(value);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'READING COMFORT',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Story text size'),
                  Slider(
                    value: readingScale.clamp(.85, 1.3),
                    min: .85,
                    max: 1.3,
                    divisions: 9,
                    label: '${(readingScale * 100).round()}%',
                    onChanged: onReadingScaleChanged,
                  ),
                  Text(
                    'Preview: Stories should feel comfortable to read.',
                    style: TextStyle(fontSize: 15 * readingScale, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (isAuthenticated) ...[
            Text('ACCOUNT', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                subtitle: const Text('Sign out from this device'),
                onTap: onSignOut,
              ),
            ),
            const SizedBox(height: 22),
          ],
          Text('ABOUT', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.auto_stories_outlined),
                  title: Text('Footprint India'),
                  subtitle: Text('Stories that bring places closer.'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined),
                  title: Text('Your travel notes'),
                  subtitle: Text('Stored with your account or guest profile.'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
