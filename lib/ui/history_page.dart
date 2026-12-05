import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/state.dart';
import '../src/theme.dart';

class HistoryPage extends StatelessWidget {
  final AppState state;
  const HistoryPage({super.key, required this.state});

  String _fmt(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabHistory'))),
      body: state.history.isEmpty
          ? Center(child: Text(s.t('emptyHistory'), style: ClearspaceTheme.text(context, s.t('emptyHistory'), size: 15, color: ClearspaceTheme.graphiteSoft)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final h = state.history[i];
                final isScan = h.kind == 'scan';
                final icon = isScan ? Icons.search_rounded : Icons.cleaning_services_outlined;
                final title = isScan ? s.t('historyScan') : s.t('historyCleanup');
                final sub = isScan
                    ? '${h.count} ${s.t('items')} · ${formatBytes(h.bytes)}'
                    : '${h.count} ${s.t('items')} · ${formatBytes(h.bytes)} ${s.t('canClear')}';
                return Card(
                  child: ListTile(
                    leading: Icon(icon, color: isScan ? ClearspaceTheme.graphite : ClearspaceTheme.tealDeep),
                    title: Text(title, style: ClearspaceTheme.text(context, title, weight: FontWeight.w600, size: 14)),
                    subtitle: Text(sub, style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
                    trailing: Text(_fmt(h.at), style: ClearspaceTheme.mono(context, size: 11, color: ClearspaceTheme.graphiteSoft)),
                  ),
                );
              },
            ),
    );
  }
}
