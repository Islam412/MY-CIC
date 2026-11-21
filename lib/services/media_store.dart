import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'local_store.dart';

class MediaStore {
  static Directory? _directory;
  static final RegExp _base64Pattern = RegExp(r'^[A-Za-z0-9+/=\s]+$');

  static Future<void> init() async {
    final documents = await getApplicationDocumentsDirectory();
    _directory = Directory('${documents.path}${Platform.pathSeparator}ci_v1_media');
    if (!_directory!.existsSync()) {
      await _directory!.create(recursive: true);
    }
  }

  static Future<Directory> _ensureDirectory() async {
    if (_directory != null) return _directory!;
    await init();
    return _directory!;
  }

  static Future<String> save(String key, Uint8List bytes) async {
    final directory = await _ensureDirectory();
    final safeKey = key.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    final fileName = safeKey.length > 120 ? safeKey.substring(safeKey.length - 120) : safeKey;
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return 'file:$fileName';
  }

  static Future<Uint8List?> bytes(String? value) async {
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('file:')) {
      final directory = await _ensureDirectory();
      try {
        return await File('${directory.path}${Platform.pathSeparator}${value.substring(5)}').readAsBytes();
      } catch (_) {
        return null;
      }
    }
    if (_looksLikeBase64(value)) {
      try {
        return base64Decode(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static Future<void> delete(String? value) async {
    if (value == null || !value.startsWith('file:')) return;
    final directory = await _ensureDirectory();
    try {
      final file = File('${directory.path}${Platform.pathSeparator}${value.substring(5)}');
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  static Future<void> migrateLegacy(String key) async {
    final raw = LocalStore.read(key);
    if (raw == null || raw.isEmpty || raw.startsWith('file:')) return;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return;
    }
    if (decoded is! List) return;
    var changed = false;
    for (var index = 0; index < decoded.length; index++) {
      final item = decoded[index];
      if (item is! Map) continue;
      for (final entry in item.entries.toList()) {
        final field = entry.key.toString();
        final value = entry.value;
        if (!field.toLowerCase().contains('base64') || value is! String || !_looksLikeBase64(value)) continue;
        try {
          final bytes = base64Decode(value);
          final reference = await save('${key}_${field}_${item['id'] ?? index}', bytes);
          item[entry.key] = reference;
          changed = true;
        } catch (_) {}
      }
    }
    if (changed) await LocalStore.write(key, jsonEncode(decoded));
  }

  static bool _looksLikeBase64(String value) =>
      value.length > 1024 && _base64Pattern.hasMatch(value);
}
