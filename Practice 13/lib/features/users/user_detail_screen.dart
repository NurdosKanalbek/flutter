import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _launch(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No app can open this')));
  }

  Future<void> _copyToken(BuildContext context) async {
    final token = await context.read<SecureStore>().readToken();
    if (!context.mounted) return;
    if (token == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No token stored')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: token));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Token copied')));
  }

  @override
  Widget build(BuildContext context) {
    final website = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                user.name.isNotEmpty ? user.name[0] : '?',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            '@${user.username} (ID: ${user.id})',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(user.email),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () =>
                      _launch(context, Uri(scheme: 'mailto', path: user.email)),
                ),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  subtitle: Text(user.phone),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _launch(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
                ),
                if (website != null)
                  ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: const Text('Website'),
                    subtitle: Text(website),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () =>
                        _launch(context, Uri.parse('https://$website')),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text('${user.address.suite}, ${user.address.street}'),
              subtitle: Text(
                '${user.address.city}, ${user.address.zipcode}\n'
                'Geo: (${user.address.geo.lat}, ${user.address.geo.lng})',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.business_outlined),
              title: Text(user.company.name),
              subtitle: Text(user.company.catchPhrase),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _copyToken(context),
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard'),
            ),
          ],
        ],
      ),
    );
  }
}
