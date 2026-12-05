import 'package:clearspace/src/models.dart';
import 'package:clearspace/src/scan.dart';
import 'package:flutter_test/flutter_test.dart';

/// Flat RGBA bytes for an 8x8 image from a luminance ramp.
List<int> rgba8x8(int Function(int i) lum) {
  final out = <int>[];
  for (var i = 0; i < 64; i++) {
    final l = lum(i);
    out.addAll([l, l, l, 255]);
  }
  return out;
}

void main() {
  group('formatBytes', () {
    test('zero and human sizes', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(512), '512 B');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(10 * 1024 * 1024), '10.0 MB');
      expect(formatBytes(3 * 1024 * 1024 * 1024), '3.0 GB');
    });
  });

  group('aHash + hamming', () {
    test('identical images hash identically (hamming 0)', () {
      final img = rgba8x8((i) => i % 256);
      final h1 = aHashFromRgba(img, 8, 8);
      final h2 = aHashFromRgba(List.from(img), 8, 8);
      expect(h1, h2);
      expect(hamming(h1, h2), 0);
    });

    test('inverted image is not similar', () {
      final img = rgba8x8((i) => i % 256);
      final inv = rgba8x8((i) => 255 - (i % 256));
      final d = hamming(aHashFromRgba(img, 8, 8), aHashFromRgba(inv, 8, 8));
      expect(d, greaterThan(Scanner.similarMaxDistance));
    });

    test('slightly brightened image stays within threshold', () {
      final img = rgba8x8((i) => i % 200);
      final bright = rgba8x8((i) => (i % 200) + 5);
      final d = hamming(aHashFromRgba(img, 8, 8), aHashFromRgba(bright, 8, 8));
      expect(d, lessThanOrEqualTo(Scanner.similarMaxDistance));
    });
  });

  group('DuplicateGroup', () {
    MediaItem item(String id, int size, int ts) => MediaItem(
        id: id, title: '$id.jpg', mimeType: 'image/jpeg', sizeBytes: size,
        modifiedMs: ts, createdMs: ts, relativePath: 'DCIM/Camera/',
        bucket: 'Camera', width: 100, height: 100);

    test('reclaimable = total minus largest', () {
      final g = DuplicateGroup(items: [item('a', 1000, 1), item('b', 1000, 2), item('c', 1000, 3)], exact: true, key: 'k');
      expect(g.reclaimableBytes, 2000);
    });

    test('suggestedKeep is newest', () {
      final g = DuplicateGroup(items: [item('a', 1000, 1), item('b', 1000, 9), item('c', 1000, 5)], exact: true, key: 'k');
      expect(g.suggestedKeep.id, 'b');
    });

    test('screenshot detection', () {
      expect(item('s', 1, 1).isScreenshot, isFalse);
      final shot = MediaItem(
          id: 's', title: 's.png', mimeType: 'image/png', sizeBytes: 1,
          modifiedMs: 1, createdMs: 1, relativePath: 'Pictures/Screenshots/',
          bucket: 'Screenshots', width: 10, height: 10);
      expect(shot.isScreenshot, isTrue);
    });

    test('JSON roundtrip', () {
      final m = item('x', 42, 99);
      final back = MediaItem.fromMap(m.toMap());
      expect(back.id, m.id);
      expect(back.sizeBytes, 42);
      expect(back.bucket, 'Camera');
    });
  });
}
