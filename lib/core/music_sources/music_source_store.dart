import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/settings_store.dart';
import 'music_source_models.dart';

const String _recordsKey = 'music_source_records_v1';
const String _activeIdKey = 'active_music_source_id_v1';
const String _enabledIdsKey = 'enabled_music_source_ids_v2';
// Set while a startup update sweep is running; cleared when it finishes.
// A leftover flag means the previous sweep died mid-flight (e.g. the
// process crashed while a script was executing).
const String _updateCheckInProgressKey =
    'music_source_update_check_in_progress_v1';

class MusicSourceStore {
  MusicSourceStore(this._preferences);

  final SharedPreferences _preferences;

  Future<MusicSourceState> load() async {
    final records = <MusicSourceRecord>[];
    final raw = _preferences.getString(_recordsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final record = MusicSourceRecord.fromJson(
                Map<String, dynamic>.from(item),
              );
              final file = await scriptFile(record.id);
              if (record.id.isNotEmpty && await file.exists()) {
                records.add(record);
              }
            }
          }
        }
      } catch (_) {
        // A corrupt index must not prevent the app from starting.
      }
    }
    final availableIds = records.map((record) => record.id).toSet();
    final storedEnabledIds = _preferences.getStringList(_enabledIdsKey);
    final enabledIds = <String>[];
    if (storedEnabledIds == null) {
      final storedActiveId = _preferences.getString(_activeIdKey);
      if (storedActiveId != null && availableIds.contains(storedActiveId)) {
        enabledIds.add(storedActiveId);
      }
    } else {
      for (final id in storedEnabledIds) {
        if (availableIds.contains(id) &&
            !enabledIds.contains(id) &&
            enabledIds.length < kMaxEnabledMusicSourceCount) {
          enabledIds.add(id);
        }
      }
    }
    final state = MusicSourceState(
      records: List.unmodifiable(records),
      enabledIds: List.unmodifiable(enabledIds),
    );
    await save(state);
    return state;
  }

  Future<void> save(MusicSourceState state) async {
    await _preferences.setString(
      _recordsKey,
      jsonEncode(state.records.map((record) => record.toJson()).toList()),
    );
    await _preferences.setStringList(_enabledIdsKey, state.enabledIds);
    final primaryId = state.enabledIds.isEmpty ? null : state.enabledIds.first;
    if (primaryId == null) {
      await _preferences.remove(_activeIdKey);
    } else {
      await _preferences.setString(_activeIdKey, primaryId);
    }
  }

  Future<void> writeScript(String id, String script) async {
    final target = await scriptFile(id);
    await target.parent.create(recursive: true);
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsString(script, flush: true);
    if (await target.exists()) await target.delete();
    await temporary.rename(target.path);
  }

  Future<String> readScript(String id) async {
    final file = await scriptFile(id);
    if (!await file.exists()) throw const FileSystemException('音源脚本文件不存在');
    return file.readAsString();
  }

  Future<void> deleteScript(String id) async {
    final file = await scriptFile(id);
    if (await file.exists()) await file.delete();
  }

  /// Whether the previous startup update sweep was interrupted before it
  /// finished (e.g. the process died while a script was executing).
  Future<bool> wasUpdateCheckInterrupted() async =>
      _preferences.getBool(_updateCheckInProgressKey) ?? false;

  /// Mark a startup update sweep as running. Must be called before the
  /// sweep executes any script.
  Future<void> markUpdateCheckStarted() async =>
      _preferences.setBool(_updateCheckInProgressKey, true);

  /// Clear the interrupted-sweep flag after a sweep finishes (or is
  /// skipped because of a leftover flag).
  Future<void> clearUpdateCheckFlag() async =>
      _preferences.remove(_updateCheckInProgressKey);

  Future<void> replaceAll(
    MusicSourceState state,
    Map<String, String> scripts,
  ) async {
    final support = await getApplicationSupportDirectory();
    final root = Directory(p.join(support.path, 'music_sources'));
    final suffix = DateTime.now().microsecondsSinceEpoch;
    final staging = Directory('${root.path}.sync-stage-$suffix');
    final backup = Directory('${root.path}.sync-backup-$suffix');
    await staging.create(recursive: true);
    var hadRoot = false;
    try {
      for (final entry in scripts.entries) {
        await File(
          p.join(staging.path, '${entry.key}.js'),
        ).writeAsString(entry.value, flush: true);
      }
      hadRoot = await root.exists();
      if (hadRoot) await root.rename(backup.path);
      try {
        await staging.rename(root.path);
      } catch (_) {
        if (hadRoot && await backup.exists()) await backup.rename(root.path);
        rethrow;
      }
      try {
        await save(state);
      } catch (_) {
        if (await root.exists()) await root.delete(recursive: true);
        if (hadRoot && await backup.exists()) await backup.rename(root.path);
        rethrow;
      }
      try {
        if (await backup.exists()) await backup.delete(recursive: true);
      } catch (_) {
        // A stale backup is harmless; the active directory is already valid.
      }
    } finally {
      try {
        if (await staging.exists()) await staging.delete(recursive: true);
      } catch (_) {
        // Best-effort cleanup must not turn a committed replacement into an error.
      }
    }
  }

  Future<File> scriptFile(String id) async {
    final support = await getApplicationSupportDirectory();
    return File(p.join(support.path, 'music_sources', '$id.js'));
  }
}

final musicSourceStoreProvider = Provider<MusicSourceStore>((ref) {
  return MusicSourceStore(ref.watch(sharedPreferencesProvider));
});
