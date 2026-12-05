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

  Widget _trend(BuildContext context, L10n s) {
    final scans = state.history.where((h) => h.kind == 'scan').toList().reversed.toList();
    final pts = scans.length > 12 ? scans.sublist(scans.length - 12) : scans;
    final maxV = pts.isEmpty ? 1 : pts.map((e) => e.bytes).reduce((a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('trend'), style: ClearspaceTheme.text(context, s.t('trend'), weight: FontWeight.w700, size: 15)),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: pts.map((p) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        height: 8 + 72 * (maxV == 0 ? 0 : p.bytes / maxV),
                        decoration: BoxDecoration(color: ClearspaceTheme.tealDeep, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Text(pts.length < 2 ? s.t('trendHint') : '${formatBytes(pts.first.bytes)} → ${formatBytes(pts.last.bytes)}',
              style: ClearspaceTheme.text(context, 'x', size: 12, color: ClearspaceTheme.graphiteSoft)),
        ]),
      ),
    );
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
              itemCount: state.history.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                if (i == 0) return _trend(context, s);
                final h = state.history[i - 1];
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
