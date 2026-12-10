import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final controller = TextEditingController(
      text: settings.debugHost ?? Env.host,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Developer: API host'),
        content: TextField(
          controller: controller,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'jsonplaceholder.typicode.com',
            helperText: 'Host only, without https://',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, ''),
            child: const Text('Use build default'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!context.mounted || value == null) return;
    final host = value.trim();
    await settings.setDebugHost(host.isEmpty ? null : host);
    if (!context.mounted) return;
    await context.read<UsersModel>().load();
  }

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
          if (kDebugMode) ...[
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(
                settings.debugHost ?? '${Env.host} (build default)',
              ),
              onTap: () => unawaited(_editHost(context)),
            ),
          ],
          const SizedBox(height: 28),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text('Version, environment and licences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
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
