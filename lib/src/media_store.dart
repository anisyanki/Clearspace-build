import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:photo_manager/photo_manager.dart';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'models.dart';

/// Wraps photo_manager (OS media store) and a tiny native channel for
/// filesystem storage stats. No network anywhere.
class MediaStoreService {
  static const _channel = MethodChannel('clearspace/storage');

  Future<({int total, int free})> storageStats() async {
    try {
      final r = await _channel.invokeMethod<Map>('stats');
      if (r != null) {
        return (
          total: (r['total'] as num).toInt(),
          free: (r['free'] as num).toInt()
        );
      }
    } catch (_) {}
    return (total: 0, free: 0);
  }

  /// Triggers the Android system prompt (READ_MEDIA_IMAGES/VIDEO on 13+,
  /// READ_EXTERNAL_STORAGE below), then confirms through photo_manager.
  Future<PermissionState> requestPermission() async {
    try {
      await [ph.Permission.photos, ph.Permission.videos].request();
      await ph.Permission.storage.request();
    } catch (_) {}
    return PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission:
            AndroidPermission(type: RequestType.common, mediaLocation: false),
      ),
    );
  }

  /// Silent check: never shows a prompt.
  Future<bool> hasPermission() async {
    try {
      final a = await ph.Permission.photos.status;
      final b = await ph.Permission.storage.status;
      return a.isGranted || a.isLimited || b.isGranted;
    } catch (_) {
      return false;
    }
  }

  static bool _ok(PermissionState p) =>
      p == PermissionState.authorized || p == PermissionState.limited;

  /// All images and videos, newest first, paged to stay fast on big libraries.
  Future<List<MediaItem>> fetchAllMedia({
    void Function(int done, int total)? onProgress,
  }) async {
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      hasAll: true,
      onlyAll: true,
      filterOption: FilterOptionGroup(orders: [
        const OrderOption(type: OrderOptionType.createDate, asc: false),
      ]),
    );
    if (paths.isEmpty) return [];
    final all = paths.first;
    final total = await all.assetCountAsync;
    final out = <MediaItem>[];
    const pageSize = 200;
    for (var start = 0; start < total; start += pageSize) {
      final assets = await all.getAssetListRange(start: start, end: start + pageSize);
      for (final a in assets) {
        out.add(await _toItem(a));
      }
      onProgress?.call(out.length, total);
    }
    return out;
  }

  Future<MediaItem> _toItem(AssetEntity a) async {
    var size = 0;
    try {
      final f = await a.originFile;
      size = (await f?.length()) ?? 0;
    } catch (_) {}
    return MediaItem(
      id: a.id,
      title: a.title ?? '',
      mimeType: a.mimeType ?? '',
      sizeBytes: size,
      modifiedMs: a.modifiedDateTime.millisecondsSinceEpoch,
      createdMs: a.createDateTime.millisecondsSinceEpoch,
      relativePath: a.relativePath ?? '',
      bucket: '',
      width: a.width,
      height: a.height,
      durationSec: a.duration,
      isVideo: a.type == AssetType.video,
    );
  }

  /// SHA-256 of the file content, or null if unreadable.
  Future<String?> contentHash(MediaItem item) async {
    try {
      final asset = await AssetEntity.fromId(item.id);
      final f = await asset?.originFile;
      if (f == null) return null;
      final bytes = await f.readAsBytes();
      return sha256.convert(bytes).toString();
    } catch (_) {
      return null;
    }
  }

  /// 64-bit average hash from the media store thumbnail (fast, no full decode).
  Future<int?> perceptualHash(MediaItem item) async {
    try {
      final asset = await AssetEntity.fromId(item.id);
      final thumb = await asset?.thumbnailDataWithSize(
        const ThumbnailSize(64, 64),
        quality: 80,
      );
      if (thumb == null) return null;
      final decoded = img.decodeImage(thumb);
      if (decoded == null) return null;
      final rgba = decoded.getBytes(order: img.ChannelOrder.rgba);
      return aHashFromRgba(rgba, decoded.width, decoded.height);
    } catch (_) {
      return null;
    }
  }

  /// Thumbnail bytes for UI.
  Future<Uint8List?> thumbnail(String id, {int size = 200}) async {
    try {
      final asset = await AssetEntity.fromId(id);
      return await asset?.thumbnailDataWithSize(
        ThumbnailSize(size, size),
        quality: 85,
      );
    } catch (_) {
      return null;
    }
  }

  /// Delete with the system confirmation dialog (Android 11+). The user
  /// always confirms in the OS dialog; we never delete silently.
  Future<bool> deleteWithSystemConfirm(List<String> ids) async {
    try {
      final res = await PhotoManager.editor.deleteWithIds(ids);
      return res.isNotEmpty;
    } on PlatformException {
      return false;
    }
  }
}
