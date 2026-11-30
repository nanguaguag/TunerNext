import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';

/// Screen displaying application information, version, source code repository, and licenses.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.aboutApp ?? 'About')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        children: [
          // Centered Header: App Icon, Name, Version
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.tune,
                    size: 44,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  l10n?.appName ?? 'Tuner',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'v1.0.0',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28.0),
          const Divider(),
          const SizedBox(height: 12.0),

          // Project Repository
          ListTile(
            leading: const Icon(Icons.code_outlined),
            title: Text(l10n?.sourceCode ?? 'Source Code Repository'),
            subtitle: const Text('https://github.com/daniel-freiermuth/Tuner'),
            trailing: IconButton(
              icon: const Icon(Icons.copy_outlined, size: 20),
              tooltip: l10n?.copy ?? 'Copy',
              onPressed: () {
                Clipboard.setData(
                  const ClipboardData(
                    text: 'https://github.com/daniel-freiermuth/Tuner',
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('https://github.com/daniel-freiermuth/Tuner'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),

          // License
          ListTile(
            leading: const Icon(Icons.gavel_outlined),
            title: Text(l10n?.license ?? 'License'),
            subtitle: Text(
              l10n?.licenseGpl ?? 'GNU General Public License v3.0 (GPLv3)',
            ),
            trailing: const Icon(Icons.info_outline, size: 20),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(
                    l10n?.licenseGplShort ?? 'GNU General Public License v3.0',
                  ),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Tuner is free software: you can redistribute it and/or modify '
                      'it under the terms of the GNU General Public License as published by '
                      'the Free Software Foundation, either version 3 of the License, or '
                      '(at your option) any later version.\n\n'
                      'Tuner is distributed in the hope that it will be useful, '
                      'but WITHOUT ANY WARRANTY; without even the implied warranty of '
                      'MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the '
                      'GNU General Public License for more details.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(l10n?.dismiss ?? 'Close'),
                    ),
                  ],
                ),
              );
            },
          ),

          // Complete Third-Party Licenses
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n?.thirdPartyLicenses ?? 'Third-Party Licenses'),
            subtitle: Text(
              l10n?.thirdPartyLicensesSummary ??
                  'Open-source software licenses and copyright notices',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: l10n?.appName ?? 'Tuner',
                applicationVersion: '1.0.0',
                applicationIcon: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.tune,
                    size: 44,
                    color: theme.colorScheme.primary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
