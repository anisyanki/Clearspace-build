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

  static const largeThreshold = 50 * 1024 * 1024; // 50 MB
  static const oldDownloadAgeDays = 180;
  static const similarMaxDistance = 6;
  static const similarScanCap = 5000;

  Future<ScanReport> run({
    void Function(String stage, int done, int total)? onProgress,
  }) async {
    final stats = await store.storageStats();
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
    largeFiles = items.where((e) => e.sizeBytes >= largeThreshold).toList()
      ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));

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
      final byHash = <String, List<MediaItem>>{};
      for (final e in group) {
        final h = await store.contentHash(e);
        if (h != null) (byHash[h] ??= []).add(e);
        done++;
        if (done % 10 == 0) onProgress?.call('hash', done, totalCandidates);
      }
      byHash.forEach((hash, members) {
        if (members.length > 1) {
          exactDupes.add(DuplicateGroup(items: members, exact: true, key: hash));
        }
      });
    }
    exactDupes.sort((a, b) => b.reclaimableBytes.compareTo(a.reclaimableBytes));

    // Similar photos (images only, not already exact dupes).
    similarPhotos = [];
    final exactIds = exactDupes.expand((g) => g.items.map((e) => e.id)).toSet();
    // Cap the pairwise pass at 5000 photos (12.5M comparisons ~1-2s).
    // Exact-duplicate detection above is not capped.
    final photos = items
        .where((e) => !e.isVideo && !exactIds.contains(e.id) && e.sizeBytes > 0)
        .take(5000)
        .toList();
    final hashes = <(MediaItem, int)>[];
    for (var i = 0; i < photos.length; i++) {
      final h = await store.perceptualHash(photos[i]);
      if (h != null) hashes.add((photos[i], h));
      if (i % 25 == 0) onProgress?.call('phash', i, photos.length);
    }
    // Union-find over close hashes.
    final parent = List<int>.generate(hashes.length, (i) => i);
    int find(int i) => parent[i] == i ? i : (parent[i] = find(parent[i]));
    for (var i = 0; i < hashes.length; i++) {
      for (var j = i + 1; j < hashes.length; j++) {
        if (hamming(hashes[i].$2, hashes[j].$2) <= similarMaxDistance) {
          final ri = find(i), rj = find(j);
          if (ri != rj) parent[ri] = rj;
        }
      }
    }
    final clusters = <int, List<MediaItem>>{};
    for (var i = 0; i < hashes.length; i++) {
      (clusters[find(i)] ??= []).add(hashes[i].$1);
    }
    similarPhotos = clusters.values
        .where((g) => g.length > 1)
        .map((g) => DuplicateGroup(items: g, exact: false, key: 'sim'))
        .toList()
      ..sort((a, b) => b.reclaimableBytes.compareTo(a.reclaimableBytes));

    final photoItems = items.where((e) => !e.isVideo).toList();
    final videoItems = items.where((e) => e.isVideo).toList();
    return ScanReport(
      scannedAt: DateTime.now().millisecondsSinceEpoch,
      totalBytes: stats.total,
      freeBytes: stats.free,
      photoCount: photoItems.length,
      videoCount: videoItems.length,
      photoBytes: photoItems.fold(0, (a, e) => a + e.sizeBytes),
      videoBytes: videoItems.fold(0, (a, e) => a + e.sizeBytes),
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
  }
}
