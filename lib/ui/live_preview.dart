import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../src/l10n.dart';
import '../src/models.dart';
import '../src/state.dart';
import '../src/theme.dart';

/// Live scan preview: thumbnails being compared right now and duplicate
/// groups as they are found.
class LivePreview extends StatelessWidget {
  final AppState state;
  const LivePreview({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    final sc = state.scanner;
    if (sc == null) return const SizedBox.shrink();
    final chunk = sc.currentChunk;
    final groups = sc.exactDupes.reversed.take(3).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (chunk.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(s.t('comparingNow'),
            style: ClearspaceTheme.text(context, s.t('comparingNow'), size: 12, color: ClearspaceTheme.graphiteSoft)),
        const SizedBox(height: 6),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: chunk.map((e) => Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: _Thumb(key: ValueKey('c${e.id}'), state: state, item: e, size: 44),
                )).toList(),
          ),
        ),
      ],
      if (groups.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text('${s.t('foundSoFar')}: ${sc.exactDupes.length}',
            style: ClearspaceTheme.text(context, s.t('foundSoFar'), size: 12, weight: FontWeight.w600, color: ClearspaceTheme.tealDeep)),
        const SizedBox(height: 6),
        ...groups.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                ...g.items.take(3).map((e) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: _Thumb(key: ValueKey('g${e.id}'), state: state, item: e, size: 36),
                    )),
                const SizedBox(width: 6),
                Text('${g.items.length}x · ${formatBytes(g.reclaimableBytes)}',
                    style: ClearspaceTheme.mono(context, size: 12, color: ClearspaceTheme.graphite)),
              ]),
            )),
      ],
    ]);
  }
}

class _Thumb extends StatefulWidget {
  final AppState state;
  final MediaItem item;
  final double size;
  const _Thumb({super.key, required this.state, required this.item, required this.size});
  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  late final Future<Uint8List?> f =
      widget.state.store.thumbnail(widget.item.id, size: 96);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: FutureBuilder<Uint8List?>(
          future: f,
          builder: (c, snap) => snap.data == null
              ? Container(color: ClearspaceTheme.teal.withValues(alpha: 0.2))
              : Image.memory(snap.data!, fit: BoxFit.cover, gaplessPlayback: true),
        ),
      ),
    );
  }
}
