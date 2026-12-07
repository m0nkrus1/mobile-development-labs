import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionText = info == null
              ? 'Loading...'
              : 'Version ${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text(versionText),
              ),
              ListTile(
                title: const Text('Build mode'),
                subtitle: Text(_buildMode),
              ),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text('${Env.name} — ${Env.host}'),
              ),
              ListTile(
                title: const Text('Licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(context: context),
              ),
            ],
          );
        },
      ),
    );
  }
}
