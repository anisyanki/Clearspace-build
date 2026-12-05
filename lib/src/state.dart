import 'package:photo_manager/photo_manager.dart' show PermissionState;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'media_store.dart';
import 'models.dart';
import 'scan.dart';

class HistoryEntry {
  final int at;
  final String kind; // 'scan' | 'cleanup'
  final int bytes; // media total for scan, freed for cleanup
  final int count;
  const HistoryEntry(this.at, this.kind, this.bytes, this.count);
  Map<String, Object?> toMap() => {'at': at, 'kind': kind, 'bytes': bytes, 'count': count};
  factory HistoryEntry.fromMap(Map<String, Object?> m) => HistoryEntry(
      (m['at'] as num).toInt(), m['kind'] as String,
      (m['bytes'] as num).toInt(), (m['count'] as num).toInt());
}

class AppState extends ChangeNotifier {
  final MediaStoreService store = MediaStoreService();
  Scanner? scanner;
  ScanReport? report;
  bool scanning = false;
  String scanStage = 'list';
  int scanDone = 0;
  int scanTotal = 0;
  bool hasPermission = false;
  bool loaded = false;
  String? scanError;
  int? scanSeconds;
  DateTime? _scanStart;
  String? permissionNote;
  bool onboarded = false;
  String localeCode = '';
  List<HistoryEntry> history = [];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    localeCode = prefs.getString('localeCode') ?? 'ar';
    onboarded = prefs.getBool('onboarded') ?? false;
    final histRaw = prefs.getString('history');
    if (histRaw != null) {
      try {
        history = (jsonDecode(histRaw) as List)
            .map((e) => HistoryEntry.fromMap(Map<String, Object?>.from(e)))
            .toList();
      } catch (_) {}
    }
    final repRaw = prefs.getString('lastReport');
    if (repRaw != null) {
      try {
        report = ScanReport.fromMap(Map<String, Object?>.from(jsonDecode(repRaw)));
      } catch (_) {}
    }
    hasPermission = await store.hasPermission();
    loaded = true;
    notifyListeners();
  }

  Future<void> setLocaleCode(String c) async {
    localeCode = c;
    (await SharedPreferences.getInstance()).setString('localeCode', c);
    notifyListeners();
  }

  Future<void> setOnboarded() async {
    onboarded = true;
    (await SharedPreferences.getInstance()).setBool('onboarded', true);
    notifyListeners();
  }

  Future<bool> requestPermission() async {
    try {
      final p = await store.requestPermission();
      hasPermission = p == PermissionState.authorized || p == PermissionState.limited;
      permissionNote = hasPermission ? null : 'denied';
      if (p == PermissionState.limited) permissionNote = 'limited';
    } catch (e) {
      hasPermission = false;
      permissionNote = 'error: $e';
    }
    notifyListeners();
    return hasPermission;
  }

  Future<void> _saveHistory() async {
    (await SharedPreferences.getInstance())
        .setString('history', jsonEncode(history.map((e) => e.toMap()).toList()));
  }

  void skipSimilarStep() {
    scanner?.cancelSimilar = true;
    notifyListeners();
  }

  Future<void> runScan() async {
    if (scanning) return;
    scanError = null;
    if (!hasPermission) {
      await requestPermission();
      if (!hasPermission) {
        scanError = permissionNote ?? 'denied';
        notifyListeners();
        return;
      }
    }
    scanning = true;
    scanSeconds = null;
    _scanStart = DateTime.now();
    scanStage = 'list';
    scanDone = 0;
    scanTotal = 0;
    notifyListeners();
    scanner = Scanner(store);
    ScanReport rep;
    try {
      rep = await scanner!.run(onProgress: (stage, done, total) {
        scanStage = stage;
        scanDone = done;
        scanTotal = total;
        notifyListeners();
      }, onPartial: (partial) {
        report = partial;
        notifyListeners();
      });
    } catch (e) {
      scanning = false;
      scanError = 'error: $e';
      notifyListeners();
      return;
    }
    report = rep;
    scanning = false;
    scanSeconds = DateTime.now().difference(_scanStart ?? DateTime.now()).inSeconds;
    history.insert(0, HistoryEntry(rep.scannedAt, 'scan', rep.mediaBytes, rep.photoCount + rep.videoCount));
    if (history.length > 60) history = history.sublist(0, 60);
    await _saveHistory();
    (await SharedPreferences.getInstance()).setString('lastReport', jsonEncode(rep.toMap()));
    notifyListeners();
  }

  /// Delete the selected items through the OS confirmation dialog.
  /// Returns bytes freed (estimated) or null when cancelled/failed.
  Future<int?> deleteItems(List<MediaItem> items) async {
    if (items.isEmpty) return null;
    final ok = await store.deleteWithSystemConfirm(items.map((e) => e.id).toList());
    if (!ok) return null;
    final freed = items.fold(0, (a, e) => a + e.sizeBytes);
    final ids = items.map((e) => e.id).toSet();
    scanner?.items.removeWhere((e) => ids.contains(e.id));
    scanner?.exactDupes = scanner?.exactDupes
            .map((g) => DuplicateGroup(
                items: g.items.where((e) => !ids.contains(e.id)).toList(),
                exact: g.exact,
                key: g.key))
            .where((g) => g.items.length > 1)
            .toList() ??
        [];
    scanner?.similarPhotos = scanner?.similarPhotos
            .map((g) => DuplicateGroup(
                items: g.items.where((e) => !ids.contains(e.id)).toList(),
                exact: g.exact,
                key: g.key))
            .where((g) => g.items.length > 1)
            .toList() ??
        [];
    scanner?.screenshots.removeWhere((e) => ids.contains(e.id));
    scanner?.oldDownloads.removeWhere((e) => ids.contains(e.id));
    scanner?.largeFiles.removeWhere((e) => ids.contains(e.id));
    scanner?.whatsapp.removeWhere((e) => ids.contains(e.id));
    history.insert(0, HistoryEntry(
        DateTime.now().millisecondsSinceEpoch, 'cleanup', freed, items.length));
    if (history.length > 60) history = history.sublist(0, 60);
    await _saveHistory();
    notifyListeners();
    return freed;
  }
}
