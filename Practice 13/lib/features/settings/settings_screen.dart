import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities =
        context
            .watch<UsersModel>()
            .items
            .map((user) => user.address.city)
            .toSet()
            .toList()
          ..sort();
    final selectedCity = cities.contains(settings.city) ? settings.city : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Saved before the next app launch'),
            value: settings.dark,
            onChanged: settings.setDark,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: selectedCity,
            decoration: const InputDecoration(
              labelText: 'City filter',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All cities')),
              for (final city in cities)
                DropdownMenuItem(value: city, child: Text(city)),
            ],
            onChanged: settings.setCity,
          ),
          const SizedBox(height: 28),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            subtitle: const Text('Delete the token from secure storage'),
            onTap: () async {
              final navigator = Navigator.of(context);
              await context.read<AuthModel>().logout();
              if (!context.mounted) return;
              navigator.pop();
            },
          ),
        ],
      ),
    );
  }
}
