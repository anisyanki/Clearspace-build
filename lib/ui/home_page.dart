import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'live_preview.dart';

class HomePage extends StatelessWidget {
  final AppState state;
  const HomePage({super.key, required this.state});

  String _stageLabel(L10n s, String stage) {
    switch (stage) {
      case 'hash': return s.t('stageHash');
      case 'phash': return s.t('stagePhash');
      default: return s.t('stageList');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final r = state.report;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('appName'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          if (state.scanError != null) _errorCard(context, s),
          if (state.permissionNote == 'limited' && state.hasPermission)
            _noteCard(context, s.t('limitedNote')),
          if (!state.hasPermission)
            _permissionCard(context, s)
          else if (state.scanning && r == null)
            _scanCard(context, s)
          else if (r == null)
            _firstScanCard(context, s)
          else ...[
            if (state.scanning) ...[
              _scanCard(context, s),
              const SizedBox(height: 12),
            ],
            if (!state.scanning && state.scanSeconds != null) ...[
              _doneBanner(context, s, r),
              const SizedBox(height: 12),
            ],
            _storageCard(context, s, r),
            const SizedBox(height: 12),
            _reclaimCard(context, s, r),
            const SizedBox(height: 12),
            _categoriesCard(context, s, r),
            const SizedBox(height: 12),
            _foldersCard(context, s),
            const SizedBox(height: 12),
            Text(s.t('calmNote'),
                style: ClearspaceTheme.text(context, s.t('calmNote'), size: 12, color: ClearspaceTheme.graphiteSoft, height: 1.5)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state.scanning ? null : () => state.runScan(),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(s.t('scanNow'), style: ClearspaceTheme.text(context, s.t('scanNow'), weight: FontWeight.w600)),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Text('${s.t('lastScan')}: ${_fmtDate(r.scannedAt)}',
                style: ClearspaceTheme.text(context, 'x', size: 12, color: ClearspaceTheme.graphiteSoft)),
          ],
        ],
      ),
    );
  }

  String _fmtDate(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  Widget _doneBanner(BuildContext context, L10n s, ScanReport r) {
    final msg = s.t('scanDone', {
      'sec': '${state.scanSeconds}',
      'groups': '${r.exactDupeGroups + r.similarGroups}',
    });
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClearspaceTheme.graphite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.check_circle_outline, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: ClearspaceTheme.text(context, msg, size: 13, color: Colors.white, weight: FontWeight.w600))),
      ]),
    );
  }

  Widget _noteCard(BuildContext context, String msg) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(msg, style: ClearspaceTheme.text(context, msg, size: 13, height: 1.5)),
        ),
      );

  Widget _errorCard(BuildContext context, L10n s) {
    final e = state.scanError!;
    final msg = e.startsWith('error:')
        ? '${s.t('scanFailed')}\n${e.substring(6).trim()}'
        : s.t('permDenied');
    return Card(
      color: const Color(0xFFFBE9E7),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(msg, style: ClearspaceTheme.text(context, msg, size: 13, height: 1.5)),
          const SizedBox(height: 8),
          Wrap(children: [
            TextButton(onPressed: () => state.runScan(), child: Text(s.t('retry'))),
            TextButton(onPressed: () => openAppSettings(), child: Text(s.t('openSettings'))),
          ]),
        ]),
      ),
    );
  }

  Widget _permissionCard(BuildContext context, L10n s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.photo_library_outlined, size: 40, color: ClearspaceTheme.graphite),
          const SizedBox(height: 12),
          Text(s.t('needPermission'),
              style: ClearspaceTheme.text(context, s.t('needPermission'), size: 17, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(s.t('needPermissionBody'),
              style: ClearspaceTheme.text(context, s.t('needPermissionBody'), color: ClearspaceTheme.graphiteSoft, height: 1.5)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
              onPressed: () => state.requestPermission(),
              child: Text(s.t('grantAccess'), style: ClearspaceTheme.text(context, s.t('grantAccess'), color: Colors.white)),
            ),
            TextButton(
              onPressed: () => openAppSettings(),
              child: Text(s.t('openSettings'), style: ClearspaceTheme.text(context, s.t('openSettings'), color: ClearspaceTheme.tealDeep)),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _scanCard(BuildContext context, L10n s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text(s.t('scanning'), style: ClearspaceTheme.text(context, s.t('scanning'), size: 17, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: state.scanTotal == 0 ? null : state.scanDone / state.scanTotal,
            backgroundColor: ClearspaceTheme.teal.withValues(alpha: 0.2),
            valueColor: const AlwaysStoppedAnimation(ClearspaceTheme.tealDeep),
          ),
          const SizedBox(height: 8),
          Text('${_stageLabel(s, state.scanStage)} — ${state.scanDone}/${state.scanTotal}${state.scanTotal > 0 ? ' (${(100 * state.scanDone / state.scanTotal).round()}%)' : ''}',
              style: ClearspaceTheme.mono(context, size: 12, color: ClearspaceTheme.graphiteSoft)),
          LivePreview(state: state),
          if (state.scanStage == 'phash')
            TextButton(
              onPressed: () => state.skipSimilarStep(),
              child: Text(s.t('skipStep'), style: ClearspaceTheme.text(context, s.t('skipStep'), color: ClearspaceTheme.tealDeep, weight: FontWeight.w600)),
            ),
        ]),
      ),
    );
  }

  Widget _firstScanCard(BuildContext context, L10n s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Icon(Icons.search_rounded, size: 40, color: ClearspaceTheme.graphite),
          const SizedBox(height: 12),
          Text(s.t('neverScanned'),
              style: ClearspaceTheme.text(context, s.t('neverScanned'), size: 16, weight: FontWeight.w600)),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: () => state.runScan(),
            child: Text(s.t('scanNow'), style: ClearspaceTheme.text(context, s.t('scanNow'), color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  Widget _storageCard(BuildContext context, L10n s, ScanReport r) {
    final usedPct = r.totalBytes == 0 ? 0.0 : r.usedBytes / r.totalBytes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(formatBytes(r.usedBytes),
              style: ClearspaceTheme.mono(context, size: 30, weight: FontWeight.w700, color: ClearspaceTheme.graphite)),
          const SizedBox(height: 2),
          Text('${s.t('used')} · ${formatBytes(r.freeBytes)} ${s.t('free')} · ${formatBytes(r.totalBytes)}',
              style: ClearspaceTheme.text(context, 'x', size: 13, color: ClearspaceTheme.graphiteSoft)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: usedPct.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: ClearspaceTheme.offWhite,
              valueColor: const AlwaysStoppedAnimation(ClearspaceTheme.graphite),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _reclaimCard(BuildContext context, L10n s, ScanReport r) {
    final reclaim = r.reclaimableBytes;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClearspaceTheme.teal.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        const Icon(Icons.cleaning_services_outlined, color: ClearspaceTheme.tealDeep),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            reclaim > 0
                ? '${formatBytes(reclaim)} ${s.t('canClear')}'
                : s.t('noDuplicates'),
            style: ClearspaceTheme.text(context, 'x', size: 14, weight: FontWeight.w600, color: ClearspaceTheme.tealDeep),
          ),
        ),
      ]),
    );
  }

  Widget _foldersCard(BuildContext context, L10n s) {
    final items = state.scanner?.items ?? const <MediaItem>[];
    if (items.isEmpty) return const SizedBox.shrink();
    final by = <String, int>{};
    for (final e in items) {
      final k = e.bucket.isNotEmpty
          ? e.bucket
          : (e.relativePath.isNotEmpty ? e.relativePath : '?');
      by[k] = (by[k] ?? 0) + e.sizeBytes;
    }
    final top = by.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxV = top.first.value == 0 ? 1 : top.first.value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('folders'), style: ClearspaceTheme.text(context, s.t('folders'), weight: FontWeight.w700, size: 15)),
          const SizedBox(height: 10),
          ...top.take(8).map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(e.key, overflow: TextOverflow.ellipsis, style: ClearspaceTheme.text(context, e.key, size: 13))),
                    Text(formatBytes(e.value), style: ClearspaceTheme.mono(context, size: 12, color: ClearspaceTheme.graphiteSoft)),
                  ]),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: e.value / maxV, minHeight: 5,
                      backgroundColor: ClearspaceTheme.offWhite,
                      valueColor: const AlwaysStoppedAnimation(ClearspaceTheme.tealDeep),
                    ),
                  ),
                ]),
              )),
        ]),
      ),
    );
  }

  Widget _categoriesCard(BuildContext context, L10n s, ScanReport r) {
    final rows = [
      (Icons.photo_outlined, s.t('photos'), r.photoCount, r.photoBytes),
      (Icons.videocam_outlined, s.t('videos'), r.videoCount, r.videoBytes),
      (Icons.screenshot_outlined, s.t('screenshots'), r.screenshotCount, r.screenshotBytes),
      (Icons.download_outlined, s.t('downloads'), r.downloadCount, r.downloadBytes),
      (Icons.copy_all_outlined, s.t('duplicates'), r.exactDupeGroups, r.exactDupeBytes),
      (Icons.collections_outlined, s.t('similar'), r.similarGroups, r.similarBytes),
      (Icons.sd_card_outlined, s.t('largeFiles'), r.largeFileCount, r.largeFileBytes),
    ];
    return Card(
      child: Column(
        children: rows.map((row) {
          final (icon, label, count, bytes) = row;
          return Column(children: [
            ListTile(
              leading: Icon(icon, color: ClearspaceTheme.graphite),
              title: Text(label, style: ClearspaceTheme.text(context, label, weight: FontWeight.w600, size: 14)),
              subtitle: Text('$count ${s.t('items')}',
                  style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
              trailing: Text(formatBytes(bytes),
                  style: ClearspaceTheme.mono(context, size: 14, color: ClearspaceTheme.graphite)),
            ),
            if (row != rows.last) const Divider(height: 1, indent: 56),
          ]);
        }).toList(),
      ),
    );
  }
}
