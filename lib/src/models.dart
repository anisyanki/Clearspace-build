/// Clearspace data models. Pure Dart.

/// One photo, video or audio file visible through the OS media store.
class MediaItem {
  final String id; // media store id
  final String title;
  final String mimeType;
  final int sizeBytes;
  final int modifiedMs;
  final int createdMs;
  final String relativePath; // e.g. DCIM/Camera/, Pictures/Screenshots/
  final String bucket; // album/bucket display name
  final int width;
  final int height;
  final int durationSec; // videos/audio, 0 for images
  final bool isVideo;

  const MediaItem({
    required this.id,
    required this.title,
    required this.mimeType,
    required this.sizeBytes,
    required this.modifiedMs,
    required this.createdMs,
    required this.relativePath,
    required this.bucket,
    required this.width,
    required this.height,
    this.durationSec = 0,
    this.isVideo = false,
  });

  bool get isScreenshot =>
      relativePath.toLowerCase().contains('screenshot') ||
      bucket.toLowerCase().contains('screenshot');

  bool get isDownload => relativePath.toLowerCase().contains('download');

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
        'modifiedMs': modifiedMs,
        'createdMs': createdMs,
        'relativePath': relativePath,
        'bucket': bucket,
        'width': width,
        'height': height,
        'durationSec': durationSec,
        'isVideo': isVideo,
      };

  factory MediaItem.fromMap(Map<String, Object?> m) => MediaItem(
        id: m['id'] as String,
        title: (m['title'] as String?) ?? '',
        mimeType: (m['mimeType'] as String?) ?? '',
        sizeBytes: (m['sizeBytes'] as num).toInt(),
        modifiedMs: (m['modifiedMs'] as num).toInt(),
        createdMs: (m['createdMs'] as num?)?.toInt() ?? (m['modifiedMs'] as num).toInt(),
        relativePath: (m['relativePath'] as String?) ?? '',
        bucket: (m['bucket'] as String?) ?? '',
        width: (m['width'] as num?)?.toInt() ?? 0,
        height: (m['height'] as num?)?.toInt() ?? 0,
        durationSec: (m['durationSec'] as num?)?.toInt() ?? 0,
        isVideo: (m['isVideo'] as bool?) ?? false,
      );
}

/// A group of media that are exact duplicates (same content hash) or
/// visually similar (small perceptual-hash distance).
class DuplicateGroup {
  final List<MediaItem> items;
  final bool exact; // true = same bytes, false = visually similar
  final String key; // hash or phash cluster key

  const DuplicateGroup({required this.items, required this.exact, required this.key});

  /// Wasted space if all but one copy are removed (keep the newest).
  int get reclaimableBytes {
    if (items.length < 2) return 0;
    final sizes = items.map((e) => e.sizeBytes).toList()..sort();
    return sizes.sublist(0, sizes.length - 1).fold(0, (a, b) => a + b);
  }

  /// The copy we suggest keeping: newest first, largest as tiebreak.
  MediaItem get suggestedKeep {
    final sorted = List<MediaItem>.from(items)
      ..sort((a, b) {
        final byDate = b.modifiedMs.compareTo(a.modifiedMs);
        return byDate != 0 ? byDate : b.sizeBytes.compareTo(a.sizeBytes);
      });
    return sorted.first;
  }
}

/// Result of one device scan.
class ScanReport {
  final int scannedAt; // epoch ms
  final int totalBytes; // device storage
  final int freeBytes;
  final int photoCount;
  final int videoCount;
  final int photoBytes;
  final int videoBytes;
  final int screenshotCount;
  final int screenshotBytes;
  final int downloadCount;
  final int downloadBytes;
  final int exactDupeGroups;
  final int exactDupeBytes; // reclaimable
  final int similarGroups;
  final int similarBytes;
  final int largeFileCount;
  final int largeFileBytes;

  const ScanReport({
    required this.scannedAt,
    required this.totalBytes,
    required this.freeBytes,
    required this.photoCount,
    required this.videoCount,
    required this.photoBytes,
    required this.videoBytes,
    required this.screenshotCount,
    required this.screenshotBytes,
    required this.downloadCount,
    required this.downloadBytes,
    required this.exactDupeGroups,
    required this.exactDupeBytes,
    required this.similarGroups,
    required this.similarBytes,
    required this.largeFileCount,
    required this.largeFileBytes,
  });

  int get usedBytes => totalBytes - freeBytes;
  int get mediaBytes => photoBytes + videoBytes;
  int get reclaimableBytes => exactDupeBytes + similarBytes;

  Map<String, Object?> toMap() => {
        'scannedAt': scannedAt,
        'totalBytes': totalBytes,
        'freeBytes': freeBytes,
        'photoCount': photoCount,
        'videoCount': videoCount,
        'photoBytes': photoBytes,
        'videoBytes': videoBytes,
        'screenshotCount': screenshotCount,
        'screenshotBytes': screenshotBytes,
        'downloadCount': downloadCount,
        'downloadBytes': downloadBytes,
        'exactDupeGroups': exactDupeGroups,
        'exactDupeBytes': exactDupeBytes,
        'similarGroups': similarGroups,
        'similarBytes': similarBytes,
        'largeFileCount': largeFileCount,
        'largeFileBytes': largeFileBytes,
      };

  factory ScanReport.fromMap(Map<String, Object?> m) => ScanReport(
        scannedAt: (m['scannedAt'] as num).toInt(),
        totalBytes: (m['totalBytes'] as num).toInt(),
        freeBytes: (m['freeBytes'] as num).toInt(),
        photoCount: (m['photoCount'] as num).toInt(),
        videoCount: (m['videoCount'] as num).toInt(),
        photoBytes: (m['photoBytes'] as num).toInt(),
        videoBytes: (m['videoBytes'] as num).toInt(),
        screenshotCount: (m['screenshotCount'] as num).toInt(),
        screenshotBytes: (m['screenshotBytes'] as num).toInt(),
        downloadCount: (m['downloadCount'] as num).toInt(),
        downloadBytes: (m['downloadBytes'] as num).toInt(),
        exactDupeGroups: (m['exactDupeGroups'] as num).toInt(),
        exactDupeBytes: (m['exactDupeBytes'] as num).toInt(),
        similarGroups: (m['similarGroups'] as num).toInt(),
        similarBytes: (m['similarBytes'] as num).toInt(),
        largeFileCount: (m['largeFileCount'] as num).toInt(),
        largeFileBytes: (m['largeFileBytes'] as num).toInt(),
      );
}

/// Human byte formatting: 1.5 GB, 240 MB, 12 KB.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var v = bytes / 1024.0;
  var u = 0;
  while (v >= 1024 && u < units.length - 1) {
    v /= 1024.0;
    u++;
  }
  final s = v >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return '$s ${units[u]}';
}

/// 64-bit average-hash from raw RGBA pixels (w*h*4 bytes, any size).
/// Pure function for testability.
int aHashFromRgba(List<int> rgba, int w, int h) {
  // Downsample to 8x8 by nearest sampling, average luminance.
  final lum = <int>[];
  for (var y = 0; y < 8; y++) {
    for (var x = 0; x < 8; x++) {
      final sx = (x * w / 8).floor().clamp(0, w - 1);
      final sy = (y * h / 8).floor().clamp(0, h - 1);
      final i = (sy * w + sx) * 4;
      if (i + 2 >= rgba.length) {
        lum.add(0);
        continue;
      }
      lum.add((rgba[i] * 299 + rgba[i + 1] * 587 + rgba[i + 2] * 114) ~/ 1000);
    }
  }
  final mean = lum.fold(0, (a, b) => a + b) ~/ 64;
  var hash = 0;
  for (final l in lum) {
    hash = (hash << 1) | (l >= mean ? 1 : 0);
  }
  return hash;
}

int hamming(int a, int b) {
  // Unsigned shift: hashes are 64-bit, and an arithmetic >> on a negative
  // int never reaches 0 (infinite loop).
  var x = a ^ b;
  var n = 0;
  while (x != 0) {
    n += x & 1;
    x >>>= 1;
  }
  return n;
}
