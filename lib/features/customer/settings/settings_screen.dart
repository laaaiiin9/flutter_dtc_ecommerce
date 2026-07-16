// UI screen for the settings feature.
import 'package:app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailOffers = false;
  bool _darkMode = false;
  String _selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Preferences", style: theme.textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text("Push Notifications"),
                    subtitle: const Text(
                      "Receive alerts about sales and orders",
                    ),
                    value: _pushNotifications,
                    activeThumbColor: theme.colorScheme.primary,
                    onChanged: (val) {
                      setState(() => _pushNotifications = val);
                    },
                  ),
                  const Divider(height: 1, indent: 16),
                  SwitchListTile(
                    title: const Text("Email Newsletter"),
                    subtitle: const Text(
                      "Special offers and product announcements",
                    ),
                    value: _emailOffers,
                    activeThumbColor: theme.colorScheme.primary,
                    onChanged: (val) {
                      setState(() => _emailOffers = val);
                    },
                  ),
                  const Divider(height: 1, indent: 16),
                  SwitchListTile(
                    title: const Text("Dark Theme Mode"),
                    subtitle: const Text(
                      "Adjust colors for nighttime browsing",
                    ),
                    value: _darkMode,
                    activeThumbColor: theme.colorScheme.primary,
                    onChanged: (val) {
                      setState(() => _darkMode = val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacing28),

            Text("System & Language", style: theme.textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Language", style: TextStyle(fontSize: 16)),
                    DropdownButton<String>(
                      value: _selectedLanguage,
                      underline: const SizedBox(),
                      items: ['English', 'Spanish', 'French', 'German']
                          .map(
                            (lang) => DropdownMenuItem(
                              value: lang,
                              child: Text(lang),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedLanguage = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacing28),

            Text("About App", style: theme.textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacing12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: const Text("Version"),
                    trailing: const Text(
                      "1.0.0 (Build 1)",
                      style: TextStyle(color: Colors.grey),
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 16),
                  ListTile(
                    title: const Text("Terms of Service"),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                    ),
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 16),
                  ListTile(
                    title: const Text("Privacy Policy"),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                    ),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
