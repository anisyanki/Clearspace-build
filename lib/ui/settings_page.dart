import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/state.dart';
import '../src/theme.dart';

class SettingsPage extends StatelessWidget {
  final AppState state;
  const SettingsPage({super.key, required this.state});

  String _langLabel(L10n s) {
    switch (state.localeCode) {
      case 'ar': return s.t('langAr');
      case 'fr': return s.t('langFr');
      case 'en': return s.t('langEn');
      default: return s.t('langAuto');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabSettings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.language_rounded, color: ClearspaceTheme.graphite),
              title: Text(s.t('language'), style: ClearspaceTheme.text(context, s.t('language'), weight: FontWeight.w600, size: 15)),
              trailing: DropdownButton<String>(
                value: state.localeCode,
                underline: const SizedBox.shrink(),
                items: [
                  DropdownMenuItem(value: '', child: Text(s.t('langAuto'), style: ClearspaceTheme.text(context, s.t('langAuto'), size: 14))),
                  DropdownMenuItem(value: 'en', child: Text(s.t('langEn'), style: ClearspaceTheme.text(context, s.t('langEn'), size: 14))),
                  DropdownMenuItem(value: 'ar', child: Text(s.t('langAr'), style: ClearspaceTheme.text(context, s.t('langAr'), size: 14))),
                  DropdownMenuItem(value: 'fr', child: Text(s.t('langFr'), style: ClearspaceTheme.text(context, s.t('langFr'), size: 14))),
                ],
                onChanged: (v) => state.setLocaleCode(v ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('about'), style: ClearspaceTheme.text(context, s.t('about'), size: 16, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(s.t('aboutBody'),
                    style: ClearspaceTheme.text(context, s.t('aboutBody'), size: 13, color: ClearspaceTheme.graphiteSoft, height: 1.6)),
                const SizedBox(height: 12),
                Row(children: [
                  Text('${s.t('version')} ', style: ClearspaceTheme.text(context, s.t('version'), size: 13)),
                  Text('0.1.0', style: ClearspaceTheme.mono(context, size: 13, color: ClearspaceTheme.graphiteSoft)),
                ]),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
