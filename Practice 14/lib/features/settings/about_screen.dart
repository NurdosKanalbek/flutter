import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Users')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          return ListView(
            children: [
              const SizedBox(height: 16),
              const Icon(Icons.people_alt_rounded, size: 72),
              const SizedBox(height: 12),
              Text(
                'Users',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  info == null
                      ? 'Reading version…'
                      : 'Version ${info.version} (${info.buildNumber})',
                ),
                subtitle: Text('$_mode · ${Env.name} · ${Env.host}'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: info == null
                      ? null
                      : '${info.version} (${info.buildNumber})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
