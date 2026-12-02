import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:panghu_music/features/stats/data/stats_db_helper.dart';
import 'package:panghu_music/features/stats/models/stats_models.dart';
import 'package:panghu_music/features/stats/services/stats_service.dart';

/// 回归测试：听歌统计数据库在桌面端（Windows/Linux）必须经
/// sqflite_common_ffi 打开。
///
/// 背景：sqflite 只自带 Android / iOS / macOS 实现，Windows 上不初始化
/// FFI 时 getDatabasesPath/openDatabase 抛 MissingPluginException，写入被
/// 静默吞掉，读取也抛错，表现为 Windows 听歌统计一直没有数据。
/// main.dart 已在 Windows/Linux 启动时做 sqfliteFfiInit + databaseFactory
/// 切换；本测试验证 FFI 路径下统计确实能写入并读回。
void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await StatsDbHelper.instance.close();
    tempDir = await Directory.systemTemp.createTemp('panghu_stats_ffi_');
    await databaseFactory.setDatabasesPath(tempDir.path);
  });

  tearDown(() async {
    await StatsDbHelper.instance.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('FFI 数据库：播放快照累计后 flush 落库，Top/元数据/总计可读回', () async {
    const song = StatsSong(
      id: 'test:stats-ffi-1',
      title: '测试歌',
      artist: '测试歌手',
      album: '测试专辑',
    );
    final service = StatsService.instance;

    // 喂几帧播放快照（250ms 定时器在真机上的行为），累计少量播放时长。
    service.onSnapshot(
      const PlaybackSnapshot(isPlaying: true, song: song, durationMs: 200000),
    );
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 12));
      service.onSnapshot(
        const PlaybackSnapshot(
          isPlaying: true,
          song: song,
          durationMs: 200000,
        ),
      );
    }
    // 切歌/暂停会触发 flush；这里直接调 flush 落库。
    service.onSnapshot(
      const PlaybackSnapshot(isPlaying: false, song: song),
    );
    await service.flush();

    final top = await service.fetchTopSongs(limit: 5);
    expect(top.length, 1);
    expect(top.first.songId, song.id);
    expect(top.first.listenMs, greaterThan(0));

    final metadata = await service.fetchSongMetadata();
    expect(metadata[song.id]?.title, '测试歌');

    final totals = await service.fetchTotalStats();
    expect(totals.listenMs, greaterThan(0));

    final month = await service.fetchMonthStats(
      year: DateTime.now().year,
      month: DateTime.now().month,
    );
    expect(month.length, 1);
    expect(month.first.listenMs, greaterThan(0));
  });
}
