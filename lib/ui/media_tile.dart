import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../src/models.dart';
import '../src/state.dart';
import '../src/theme.dart';

/// Grid tile showing a media thumbnail with a selection corner.
class MediaTile extends StatelessWidget {
  final AppState state;
  final MediaItem item;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final String? badge; // e.g. 'NEWEST'

  const MediaTile({
    super.key,
    required this.state,
    required this.item,
    required this.selected,
    required this.onToggle,
    this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? onToggle,
      onLongPress: onToggle,
      child: Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: FutureBuilder<Uint8List?>(
            future: state.store.thumbnail(item.id, size: 300),
            builder: (context, snap) {
              final d = snap.data;
              if (d == null) {
                return Container(
                  color: ClearspaceTheme.teal.withValues(alpha: 0.18),
                  child: Icon(
                    item.isVideo ? Icons.videocam_outlined : Icons.photo_outlined,
                    color: ClearspaceTheme.graphiteSoft,
                  ),
                );
              }
              return Image.memory(d, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
            },
          ),
        ),
        if (item.isVideo)
          const Positioned(
            bottom: 6, left: 6,
            child: Icon(Icons.play_circle_fill, size: 18, color: Colors.white),
          ),
        if (badge != null)
          Positioned(
            top: 6, left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: ClearspaceTheme.tealDeep, borderRadius: BorderRadius.circular(6)),
              child: Text(badge!,
                  style: const TextStyle(fontFamily: 'PlexMono', fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        Positioned(
          top: 6, right: 6,
          child: GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? ClearspaceTheme.tealDeep : Colors.white.withValues(alpha: 0.85),
                border: Border.all(color: selected ? ClearspaceTheme.tealDeep : ClearspaceTheme.graphiteSoft, width: 1.5),
              ),
              child: selected ? const Icon(Icons.check, size: 15, color: Colors.white) : null,
            ),
          ),
        ),
      ]),
    );
  }
}
