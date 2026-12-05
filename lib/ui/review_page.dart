import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/state.dart';
import '../src/theme.dart';
import 'media_tile.dart';

/// Category chooser + per-category group review with selection and
/// system-confirmed deletion. Nothing deletes without the OS dialog.
class ReviewPage extends StatelessWidget {
  final AppState state;
  const ReviewPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final sc = state.scanner;
    final r = state.report;
    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabReview'))),
      body: sc == null || r == null
          ? Center(
              child: Text(s.t('scanFirst'),
                  textAlign: TextAlign.center,
                  style: ClearspaceTheme.text(context, s.t('scanFirst'), size: 15, color: ClearspaceTheme.graphiteSoft)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _quickClean(context, s, sc),
                _tile(context, s, Icons.chat_outlined, s.t('whatsappMedia'),
                    '${sc.whatsapp.length} ${s.t('items')} · ${formatBytes(sc.whatsapp.fold(0, (a, e) => a + e.sizeBytes))}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlatReviewPage(state: state, items: sc.whatsapp, titleKey: 'whatsappMedia')))),
                _tile(context, s, Icons.copy_all_outlined, s.t('duplicates'),
                    '${sc.exactDupes.length} ${s.t('groups')} · ${formatBytes(sc.exactDupes.fold(0, (a, g) => a + g.reclaimableBytes))} ${s.t('canClear')}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => GroupReviewPage(state: state, groups: sc.exactDupes, exact: true)))),
                _tile(context, s, Icons.collections_outlined, s.t('similar'),
                    '${sc.similarPhotos.length} ${s.t('groups')} · ${formatBytes(sc.similarPhotos.fold(0, (a, g) => a + g.reclaimableBytes))} ${s.t('canClear')}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => GroupReviewPage(state: state, groups: sc.similarPhotos, exact: false)))),
                _tile(context, s, Icons.screenshot_outlined, s.t('screenshots'),
                    '${sc.screenshots.length} ${s.t('items')} · ${formatBytes(sc.screenshots.fold(0, (a, e) => a + e.sizeBytes))}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlatReviewPage(state: state, items: sc.screenshots, titleKey: 'screenshots')))),
                _tile(context, s, Icons.download_outlined, s.t('downloads'),
                    '${sc.oldDownloads.length} ${s.t('items')} · ${formatBytes(sc.oldDownloads.fold(0, (a, e) => a + e.sizeBytes))}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlatReviewPage(state: state, items: sc.oldDownloads, titleKey: 'downloads')))),
                _tile(context, s, Icons.sd_card_outlined, s.t('largeFiles'),
                    '${sc.largeFiles.length} ${s.t('items')} · ${formatBytes(sc.largeFiles.fold(0, (a, e) => a + e.sizeBytes))}',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => FlatReviewPage(state: state, items: sc.largeFiles, titleKey: 'largeFiles')))),
              ],
            ),
    );
  }

  Widget _quickClean(BuildContext context, L10n s, dynamic sc) {
    final List<DuplicateGroup> groups = sc.exactDupes;
    final extra = <MediaItem>[];
    for (final g in groups) {
      final keep = g.suggestedKeep.id;
      extra.addAll(g.items.where((e) => e.id != keep));
    }
    if (extra.isEmpty) return const SizedBox.shrink();
    final bytes = extra.fold(0, (a, e) => a + e.sizeBytes);
    return Card(
      color: ClearspaceTheme.teal.withValues(alpha: 0.16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.t('quickClean'), style: ClearspaceTheme.text(context, s.t('quickClean'), weight: FontWeight.w700, size: 15)),
          const SizedBox(height: 6),
          Text(s.t('quickCleanBody'), style: ClearspaceTheme.text(context, s.t('quickCleanBody'), size: 12, color: ClearspaceTheme.graphiteSoft, height: 1.5)),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: () async {
              final go = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(s.t('confirmDeleteTitle')),
                  content: Text(s.t('confirmDelete', {'count': '${extra.length}', 'size': formatBytes(bytes)})),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.t('cancel'))),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.t('delete'))),
                  ],
                ),
              );
              if (go != true) return;
              final freed = await state.deleteItems(extra);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(freed == null
                      ? s.t('deleteCancelled')
                      : s.t('deletedMsg', {'count': '${extra.length}', 'size': formatBytes(freed)}))));
            },
            child: Text('${s.t('delete')} · ${extra.length} · ${formatBytes(bytes)}',
                style: const TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  Widget _tile(BuildContext context, L10n s, IconData icon, String title, String sub, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: ClearspaceTheme.graphite),
        title: Text(title, style: ClearspaceTheme.text(context, title, weight: FontWeight.w700, size: 15)),
        subtitle: Text(sub, style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
        trailing: const Icon(Icons.chevron_right_rounded, color: ClearspaceTheme.graphiteSoft),
        onTap: onTap,
      ),
    );
  }
}

/// Duplicate/similar groups: one page per group with keep-newest suggestion.
class GroupReviewPage extends StatefulWidget {
  final AppState state;
  final List<DuplicateGroup> groups;
  final bool exact;
  const GroupReviewPage({super.key, required this.state, required this.groups, required this.exact});
  @override
  State<GroupReviewPage> createState() => _GroupReviewPageState();
}

class _GroupReviewPageState extends State<GroupReviewPage> {
  int groupIndex = 0;
  final Set<String> selected = {};

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final groups = widget.groups;
    if (groups.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.exact ? s.t('duplicates') : s.t('similar'))),
        body: Center(child: Text(s.t('noDuplicates'), style: ClearspaceTheme.text(context, s.t('noDuplicates'), size: 15))),
      );
    }
    final group = groups[groupIndex.clamp(0, groups.length - 1)];
    final suggested = group.suggestedKeep;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.exact ? s.t('exactGroup') : s.t('similarGroup')} · ${s.t('groupOf', {'a': '${groupIndex + 1}', 'b': '${groups.length}'})}'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              selected
                ..clear()
                ..addAll(group.items.where((e) => e.id != suggested.id).map((e) => e.id));
            }),
            child: Text(s.t('keepNewest'),
                style: ClearspaceTheme.text(context, s.t('keepNewest'), size: 13, weight: FontWeight.w600, color: ClearspaceTheme.tealDeep)),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${group.items.length} ${s.t('items')} · ${formatBytes(group.reclaimableBytes)} ${s.t('canClear')}',
              style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: group.items.length,
            itemBuilder: (context, i) {
              final item = group.items[i];
              return MediaTile(
                state: widget.state,
                item: item,
                selected: selected.contains(item.id),
                badge: item.id == suggested.id ? s.t('newest') : null,
                onToggle: () => setState(() {
                  if (selected.contains(item.id)) {
                    selected.remove(item.id);
                  } else {
                    selected.add(item.id);
                  }
                }),
              );
            },
          ),
        ),
        _deleteBar(context, s, () => group.items.where((e) => selected.contains(e.id)).toList(), onDone: () {
          setState(() {
            selected.clear();
            if (groups.length <= 1) {
              Navigator.pop(context);
            } else if (groupIndex >= groups.length - 1) {
              groupIndex = 0;
            }
          });
        }, onSkip: groups.length > 1
            ? () => setState(() => groupIndex = (groupIndex + 1) % groups.length)
            : null),
      ]),
    );
  }

  Widget _deleteBar(BuildContext context, L10n s, List<MediaItem> Function() getSel, {VoidCallback? onDone, VoidCallback? onSkip}) {
    final sel = getSel();
    final bytes = sel.fold(0, (a, e) => a + e.sizeBytes);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
      child: SafeArea(
        child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
          if (onSkip != null)
            TextButton(
              onPressed: onSkip,
              child: Text(s.t('nextGroup'), style: ClearspaceTheme.text(context, s.t('nextGroup'), size: 13, color: ClearspaceTheme.graphiteSoft)),
            ),
          Text('${sel.length} ${s.t('selected')}', style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: sel.isEmpty ? null : () => _confirmAndDelete(context, s, sel, onDone),
            child: Text('${s.t('delete')} · ${formatBytes(bytes)}',
                style: ClearspaceTheme.text(context, s.t('delete'), size: 13, color: Colors.white, weight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, L10n s, List<MediaItem> sel, VoidCallback? onDone) async {
    final bytes = sel.fold(0, (a, e) => a + e.sizeBytes);
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.t('confirmDeleteTitle'), style: ClearspaceTheme.text(c, s.t('confirmDeleteTitle'), weight: FontWeight.w700)),
        content: Text(s.t('confirmDelete', {'count': '${sel.length}', 'size': formatBytes(bytes)}),
            style: ClearspaceTheme.text(c, 'x', height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.t('cancel'), style: ClearspaceTheme.text(c, s.t('cancel'), color: ClearspaceTheme.graphiteSoft))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.t('delete'), style: ClearspaceTheme.text(c, s.t('delete'), color: Colors.white)),
          ),
        ],
      ),
    );
    if (go != true) return;
    final freed = await widget.state.deleteItems(sel);
    if (!context.mounted) return;
    if (freed == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('deleteCancelled'))));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(s.t('deletedMsg', {'count': '${sel.length}', 'size': formatBytes(freed)}))));
      onDone?.call();
    }
  }
}

/// Flat category review (screenshots / old downloads / large files): one grid, multi-select, delete.
class FlatReviewPage extends StatefulWidget {
  final AppState state;
  final List<MediaItem> items;
  final String titleKey;
  const FlatReviewPage({super.key, required this.state, required this.items, required this.titleKey});
  @override
  State<FlatReviewPage> createState() => _FlatReviewPageState();
}

class _FlatReviewPageState extends State<FlatReviewPage> {
  final Set<String> selected = {};

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final items = widget.items;
    return Scaffold(
      appBar: AppBar(title: Text(s.t(widget.titleKey))),
      body: items.isEmpty
          ? Center(child: Text(s.t('nothingHere'), style: ClearspaceTheme.text(context, s.t('nothingHere'), size: 15)))
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(children: [
                  Text('${items.length} ${s.t('items')}',
                      style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() {
                      if (selected.length == items.length) {
                        selected.clear();
                      } else {
                        selected.addAll(items.map((e) => e.id));
                      }
                    }),
                    child: Text(selected.length == items.length ? s.t('clearAll') : s.t('selectAll'),
                        style: ClearspaceTheme.text(context, s.t('selectAll'), size: 13, color: ClearspaceTheme.tealDeep, weight: FontWeight.w600)),
                  ),
                ]),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return MediaTile(
                      state: widget.state,
                      item: item,
                      selected: selected.contains(item.id),
                      onToggle: () => setState(() {
                        if (selected.contains(item.id)) {
                          selected.remove(item.id);
                        } else {
                          selected.add(item.id);
                        }
                      }),
                    );
                  },
                ),
              ),
              _bar(context, s),
            ]),
    );
  }

  Widget _bar(BuildContext context, L10n s) {
    final sel = widget.items.where((e) => selected.contains(e.id)).toList();
    final bytes = sel.fold(0, (a, e) => a + e.sizeBytes);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
      child: SafeArea(
        child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
          Text('${sel.length} ${s.t('selected')}', style: ClearspaceTheme.text(context, '0', size: 12, color: ClearspaceTheme.graphiteSoft)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: sel.isEmpty ? null : () => _confirmAndDelete(context, s, sel),
            child: Text('${s.t('delete')} · ${formatBytes(bytes)}',
                style: ClearspaceTheme.text(context, s.t('delete'), size: 13, color: Colors.white, weight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, L10n s, List<MediaItem> sel) async {
    final bytes = sel.fold(0, (a, e) => a + e.sizeBytes);
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.t('confirmDeleteTitle'), style: ClearspaceTheme.text(c, s.t('confirmDeleteTitle'), weight: FontWeight.w700)),
        content: Text(s.t('confirmDelete', {'count': '${sel.length}', 'size': formatBytes(bytes)}),
            style: ClearspaceTheme.text(c, 'x', height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.t('cancel'), style: ClearspaceTheme.text(c, s.t('cancel'), color: ClearspaceTheme.graphiteSoft))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ClearspaceTheme.graphite),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.t('delete'), style: ClearspaceTheme.text(c, s.t('delete'), color: Colors.white)),
          ),
        ],
      ),
    );
    if (go != true) return;
    final freed = await widget.state.deleteItems(sel);
    if (!context.mounted) return;
    setState(() {
      selected.clear();
      widget.items.removeWhere((e) => sel.map((x) => x.id).contains(e.id));
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(freed == null
            ? s.t('deleteCancelled')
            : s.t('deletedMsg', {'count': '${sel.length}', 'size': formatBytes(freed)}))));
  }
}
