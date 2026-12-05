import 'dart:isolate';
import 'models.dart';
import 'media_store.dart';

/// Scan pipeline: fetch media, group exact duplicates by (size, sha256),
/// then cluster visually similar photos by perceptual hash distance.
class Scanner {
  final MediaStoreService store;
  Scanner(this.store);

  List<MediaItem> items = [];
  List<DuplicateGroup> exactDupes = [];
  List<DuplicateGroup> similarPhotos = [];
  List<MediaItem> largeFiles = [];
  List<MediaItem> screenshots = [];
  List<MediaItem> oldDownloads = [];
  List<MediaItem> whatsapp = [];

  static const largeThreshold = 50 * 1024 * 1024; // 50 MB
  static const oldDownloadAgeDays = 180;
  static const similarMaxDistance = 6;
  static const similarScanCap = 2000;
  bool cancelSimilar = false;
  List<MediaItem> currentChunk = [];

  Future<ScanReport> run({
    void Function(String stage, int done, int total)? onProgress,
    void Function(ScanReport partial)? onPartial,
  }) async {
    final stats = await store.storageStats();
    // Dashboard numbers show immediately, before any listing or hashing.
    onPartial?.call(ScanReport(
      scannedAt: DateTime.now().millisecondsSinceEpoch,
      totalBytes: stats.total, freeBytes: stats.free,
      photoCount: 0, videoCount: 0, photoBytes: 0, videoBytes: 0,
      screenshotCount: 0, screenshotBytes: 0, downloadCount: 0, downloadBytes: 0,
      exactDupeGroups: 0, exactDupeBytes: 0, similarGroups: 0, similarBytes: 0,
      largeFileCount: 0, largeFileBytes: 0));
    items = await store.fetchAllMedia(
      onProgress: (d, t) => onProgress?.call('list', d, t),
    );

    screenshots = items.where((e) => !e.isVideo && e.isScreenshot).toList();
    final cutoff = DateTime.now().millisecondsSinceEpoch -
        const Duration(days: oldDownloadAgeDays).inMilliseconds;
    oldDownloads = items
        .where((e) => e.isDownload && e.modifiedMs < cutoff)
        .toList()
      ..sort((a, b) => a.modifiedMs.compareTo(b.modifiedMs));
    whatsapp = items
        .where((e) =>
            e.relativePath.toLowerCase().contains('whatsapp') ||
            e.bucket.toLowerCase().contains('whatsapp'))
        .toList()
      ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    largeFiles = items.where((e) => e.sizeBytes >= largeThreshold).toList()
      ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));

    final photoItems0 = items.where((e) => !e.isVideo).toList();
    final videoItems0 = items.where((e) => e.isVideo).toList();
    ScanReport build() => ScanReport(
          scannedAt: DateTime.now().millisecondsSinceEpoch,
          totalBytes: stats.total,
          freeBytes: stats.free,
          photoCount: photoItems0.length,
          videoCount: videoItems0.length,
          photoBytes: photoItems0.fold(0, (a, e) => a + e.sizeBytes),
          videoBytes: videoItems0.fold(0, (a, e) => a + e.sizeBytes),
          screenshotCount: screenshots.length,
          screenshotBytes: screenshots.fold(0, (a, e) => a + e.sizeBytes),
          downloadCount: oldDownloads.length,
          downloadBytes: oldDownloads.fold(0, (a, e) => a + e.sizeBytes),
          exactDupeGroups: exactDupes.length,
          exactDupeBytes: exactDupes.fold(0, (a, g) => a + g.reclaimableBytes),
          similarGroups: similarPhotos.length,
          similarBytes: similarPhotos.fold(0, (a, g) => a + g.reclaimableBytes),
          largeFileCount: largeFiles.length,
          largeFileBytes: largeFiles.fold(0, (a, e) => a + e.sizeBytes),
        );
    exactDupes = [];
    similarPhotos = [];
    onPartial?.call(build()); // quick wins are visible right away

    // Exact duplicates: only hash files that share size AND media kind.
    exactDupes = [];
    final byKey = <String, List<MediaItem>>{};
    for (final e in items) {
      if (e.sizeBytes == 0) continue;
      final k = '${e.isVideo ? 'v' : 'i'}:${e.sizeBytes}';
      (byKey[k] ??= []).add(e);
    }
    final candidates = byKey.values.where((g) => g.length > 1).toList();
    var done = 0;
    final totalCandidates =
        candidates.fold(0, (a, g) => a + g.length);
    for (final group in candidates) {
      // Step 1: cheap head+tail fingerprint, 6 files at a time.
      final fp = <String, List<MediaItem>>{};
      for (var i = 0; i < group.length; i += 6) {
        final chunk = group.sublist(i, i + 6 > group.length ? group.length : i + 6);
        currentChunk = chunk;
        final res = await Future.wait(chunk.map(store.quickFingerprint));
        for (var k = 0; k < chunk.length; k++) {
          final h = res[k];
          if (h != null) (fp[h] ??= []).add(chunk[k]);
        }
        done += chunk.length;
        onProgress?.call('hash', done, totalCandidates);
      }
      // Step 2: full hash (background isolate) only where fingerprints match.
      for (final cand in fp.values.where((g) => g.length > 1)) {
        final byHash = <String, List<MediaItem>>{};
        final res = await Future.wait(cand.map(store.contentHash));
        for (var k = 0; k < cand.length; k++) {
          final h = res[k];
          if (h != null) (byHash[h] ??= []).add(cand[k]);
        }
        byHash.forEach((hash, members) {
          if (members.length > 1) {
            exactDupes.add(DuplicateGroup(items: members, exact: true, key: hash));
          }
        });
      }
    }
    exactDupes.sort((a, b) => b.reclaimableBytes.compareTo(a.reclaimableBytes));

    // Similar photos (images only, not already exact dupes).
    similarPhotos = [];
    final exactIds = exactDupes.expand((g) => g.items.map((e) => e.id)).toSet();
    // Cap the pairwise pass at 5000 photos (12.5M comparisons ~1-2s).
    // Exact-duplicate detection above is not capped.
    final photos = items
        .where((e) => !e.isVideo && !exactIds.contains(e.id) && e.sizeBytes > 0)
        .take(similarScanCap)
        .toList();
    final hashes = <(MediaItem, int)>[];
    for (var i = 0; i < photos.length && !cancelSimilar; i += 8) {
      final chunk = photos.sublist(i, i + 8 > photos.length ? photos.length : i + 8);
      currentChunk = chunk;
      final res = await Future.wait(chunk.map(store.perceptualHash));
      for (var k = 0; k < chunk.length; k++) {
        final h = res[k];
        if (h != null) hashes.add((chunk[k], h));
      }
      onProgress?.call('phash', i + chunk.length, photos.length);
    }
    // Union-find over close hashes, in a background isolate.
    final raw = hashes.map((e) => e.$2).toList();
    final parent = await _clusterIso(raw, similarMaxDistance);
    int find(int i) => parent[i] == i ? i : (parent[i] = find(parent[i]));
    final clusters = <int, List<MediaItem>>{};
    for (var i = 0; i < hashes.length; i++) {
      (clusters[find(i)] ??= []).add(hashes[i].$1);
    }
    similarPhotos = clusters.values
        .where((g) => g.length > 1)
        .map((g) => DuplicateGroup(items: g, exact: false, key: 'sim'))
        .toList()
      ..sort((a, b) => b.reclaimableBytes.compareTo(a.reclaimableBytes));

    return build();
  }
}

/// Union-find clustering of 64-bit hashes within [maxDist] bits.
List<int> _cluster(List<int> hashes, int maxDist) {
  final parent = List<int>.generate(hashes.length, (i) => i);
  int find(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  for (var i = 0; i < hashes.length; i++) {
    for (var j = i + 1; j < hashes.length; j++) {
      if (hamming(hashes[i], hashes[j]) <= maxDist) {
        final ri = find(i), rj = find(j);
        if (ri != rj) parent[ri] = rj;
      }
    }
  }
  return List<int>.generate(hashes.length, find);
}

Future<List<int>> _clusterIso(List<int> hashes, int maxDist) =>
    Isolate.run(() => _cluster(hashes, maxDist));
