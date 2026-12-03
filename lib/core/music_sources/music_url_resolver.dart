import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/music_api.dart';
import '../models/apple_music_service.dart';
import '../models/enums.dart';
import '../models/music_info.dart';
import '../models/music_url.dart';
import '../services/app_logger.dart';
import '../storage/apple_music_card_store.dart';
import 'apple_music_resolver.dart';
import 'cross_platform_matcher.dart';
import 'music_source_controller.dart';
import 'music_source_models.dart';
import 'music_source_runtime.dart';
import 'music_source_store.dart';

typedef MusicSourceUrlConsumer<T> =
    Future<T> Function(MusicSourceRecord source, MusicUrl url, MusicInfo music);

abstract interface class MusicUrlResolver {
  Future<MusicUrl> resolve({
    required MusicInfo music,
    required Quality quality,
  });

  Future<Quality> highestQualityFor(MusicInfo music);

  Future<MusicSourceFallbackResult<T>> useFirstAvailable<T>({
    required MusicInfo music,
    required Quality quality,
    required MusicSourceUrlConsumer<T> use,
    Set<String> excludedSourceIds = const <String>{},
    bool Function()? isCancelled,
    bool Function(Object error)? shouldFallbackOnConsumerError,
    bool allowCrossPlatform = false,
  });
}

class LocalMusicUrlResolver implements MusicUrlResolver {
  const LocalMusicUrlResolver(
    this._ref, [
    this._appleMusicSelection,
    this._crossPlatformSearch,
  ]);

  final Ref _ref;
  final Future<AppleMusicService>? _appleMusicSelection;
  final CrossPlatformSearch? _crossPlatformSearch;

  @override
  Future<MusicUrl> resolve({
    required MusicInfo music,
    required Quality quality,
  }) async {
    final result = await useFirstAvailable<MusicUrl>(
      music: music,
      quality: quality,
      use: (_, url, _) async => url,
    );
    return result.value;
  }

  @override
  Future<Quality> highestQualityFor(MusicInfo music) async {
    if (music.source == MusicSource.am) {
      return highestAppleMusicQuality(
        _ref,
        music,
        selection: _appleMusicSelection,
      );
    }
    final sourceState = await _ref.read(musicSourceControllerProvider.future);
    final enabled = sourceState.enabledRecords;
    if (enabled.isEmpty) {
      throw const MusicSourceRuntimeException('请先在设置中导入并启用音源');
    }
    final candidates = sourceState.enabledFor(music.source);
    if (candidates.isEmpty) {
      throw MusicSourceRuntimeException('已启用的音源均不支持${music.source.label}');
    }
    return highestMusicSourceQuality(
      sourceQualities: candidates.expand(
        (source) => source.qualitiesFor(music.source),
      ),
      trackQualities: music.sortedQualities.map((item) => item.type),
    );
  }

  @override
  Future<MusicSourceFallbackResult<T>> useFirstAvailable<T>({
    required MusicInfo music,
    required Quality quality,
    required MusicSourceUrlConsumer<T> use,
    Set<String> excludedSourceIds = const <String>{},
    bool Function()? isCancelled,
    bool Function(Object error)? shouldFallbackOnConsumerError,
    bool allowCrossPlatform = false,
  }) async {
    if (music.source == MusicSource.am) {
      return useAppleMusic(
        _ref,
        music: music,
        quality: quality,
        use: use,
        excludedSourceIds: excludedSourceIds,
        isCancelled: isCancelled,
        shouldFallbackOnConsumerError: shouldFallbackOnConsumerError,
        selection: _appleMusicSelection,
        allowCrossPlatform: allowCrossPlatform,
        crossPlatformSearch: _crossPlatformSearch,
        crossPlatformResolver: this,
      );
    }
    final sourceState = await _ref.read(musicSourceControllerProvider.future);
    if (sourceState.enabledRecords.isEmpty) {
      throw const MusicSourceRuntimeException('请先在设置中导入并启用音源');
    }
    final supported = sourceState.enabledFor(music.source);
    if (supported.isEmpty) {
      throw MusicSourceRuntimeException('已启用的音源均不支持${music.source.label}');
    }
    final sources = supported;

    final failures = <MusicSourceAttemptFailure>[];
    final qualityCandidates = musicSourceQualityFallbacks(
      requested: quality,
      sourceQualities: sources.expand(
        (source) => source.qualitiesFor(music.source),
      ),
    );
    final scripts = <String, String>{};
    // Every plugin record tried at any quality, so a later cross-platform
    // attempt (and a later late-playback retry) never re-tries one of them.
    final attemptedSourceIdsAcrossQualities = <String>{};
    var crossPlatformAttempted = false;
    // The cross-platform search, started once and shared: the
    // requested-quality attempt races it in parallel below, and the
    // sequential fallback after the loop reuses the same search instead
    // of running it twice.
    Future<MusicInfo?>? pendingCrossPlatformMatch;
    Future<MusicInfo?> crossPlatformMatch() {
      return pendingCrossPlatformMatch ??= _searchCrossPlatformMatch(
        music: music,
        sourceState: sourceState,
      );
    }
    for (var qualityIndex = 0;
        qualityIndex < qualityCandidates.length;
        qualityIndex++) {
      final resolvedQuality = qualityCandidates[qualityIndex];
      // Parallel head start: at the requested quality, the original
      // platform's resolve and the cross-platform search run at the same
      // time. The cutoff future fires 1s after this quality starts; a
      // resolve still pending then yields to the search instead of
      // waiting out the original platform's timeouts.
      final parallel =
          qualityIndex == 0 &&
          allowCrossPlatform &&
          _crossPlatformCandidates(music, sourceState).isNotEmpty;
      final Future<MusicUrl?>? parallelCutoff = parallel
          ? Future<MusicUrl?>.delayed(
              kParallelCrossPlatformCutoff,
              () => null,
            )
          : null;
      if (parallel) unawaited(crossPlatformMatch());
      final attemptedSourceIds = <String>[];
      for (final source in sources) {
        // A late playback failure excludes this source only at the quality
        // that just failed. The same source must remain eligible after the
        // resolver downgrades to the next quality.
        if (resolvedQuality == quality &&
            excludedSourceIds.contains(source.id)) {
          continue;
        }
        final sourceQualities = source.qualitiesFor(music.source);
        final supportsQuality = sourceQualities.isEmpty
            ? resolvedQuality == quality
            : sourceQualities.contains(resolvedQuality);
        if (!supportsQuality) continue;
        if (isCancelled?.call() ?? false) {
          throw const MusicSourceFallbackCancelledException();
        }
        attemptedSourceIds.add(source.id);
        attemptedSourceIdsAcrossQualities.add(source.id);
        var consumerStarted = false;
        try {
          var script = scripts[source.id];
          if (script == null) {
            script = await _ref
                .read(musicSourceStoreProvider)
                .readScript(source.id);
            scripts[source.id] = script;
          }
          // At the requested quality the resolve races the 1s cutoff:
          // a URL within 1s wins and the search result is discarded;
          // otherwise the already-running cross-platform search is tried
          // first, and only if it has no match (or the match cannot be
          // resolved) does the original resolve get awaited to the end.
          // The cutoff only applies while no switch has been attempted
          // yet; after that the remaining sources just await normally.
          final MusicUrl url;
          if (parallelCutoff != null && !crossPlatformAttempted) {
            final resolveFuture = _ref
                .read(musicSourceRuntimeProvider)
                .resolveWithSource(
                  record: source,
                  script: script,
                  music: music,
                  quality: resolvedQuality,
                );
            final raced = await Future.any<MusicUrl?>([
              resolveFuture,
              parallelCutoff,
            ]);
            if (raced == null) {
              crossPlatformAttempted = true;
              final switched = await _tryCrossPlatform<T>(
                music: music,
                quality: quality,
                use: use,
                sourceState: sourceState,
                failures: failures,
                attemptedSourceIds: attemptedSourceIdsAcrossQualities,
                matchFuture: crossPlatformMatch(),
                isCancelled: isCancelled,
                shouldFallbackOnConsumerError: shouldFallbackOnConsumerError,
              );
              if (switched != null) return switched;
              url = await resolveFuture;
            } else {
              url = raced;
            }
          } else {
            url = await _ref
                .read(musicSourceRuntimeProvider)
                .resolveWithSource(
                  record: source,
                  script: script,
                  music: music,
                  quality: resolvedQuality,
                );
          }
          if (isCancelled?.call() ?? false) {
            throw const MusicSourceFallbackCancelledException();
          }
          consumerStarted = true;
          final value = await use(source, url, music);
          if (isCancelled?.call() ?? false) {
            throw const MusicSourceFallbackCancelledException();
          }
          return MusicSourceFallbackResult(
            source: source,
            value: value,
            attemptedSourceIds: List.unmodifiable(attemptedSourceIds),
            music: music,
          );
        } on MusicSourceFallbackCancelledException {
          rethrow;
        } catch (error, stackTrace) {
          if (consumerStarted &&
              shouldFallbackOnConsumerError != null &&
              !shouldFallbackOnConsumerError(error)) {
            rethrow;
          }
          failures.add(
            MusicSourceAttemptFailure(
              source: source,
              quality: resolvedQuality,
              error: error,
            ),
          );
          await AppLogger.write(
            'music-source',
            'fallback failed source=${source.name} '
                'quality=${resolvedQuality.code} song=${music.name}: $error\n'
                '$stackTrace',
          );
          if (isCancelled?.call() ?? false) {
            throw const MusicSourceFallbackCancelledException();
          }
        }
      }
      // Platform-first (lx default): the requested quality just failed on
      // this platform, so try the same song on another enabled platform
      // before degrading the quality here. Only once.
      if (!crossPlatformAttempted &&
          qualityIndex == 0 &&
          allowCrossPlatform) {
        crossPlatformAttempted = true;
        final switched = await _tryCrossPlatform<T>(
          music: music,
          quality: quality,
          use: use,
          sourceState: sourceState,
          failures: failures,
          attemptedSourceIds: attemptedSourceIdsAcrossQualities,
          matchFuture: crossPlatformMatch(),
          isCancelled: isCancelled,
          shouldFallbackOnConsumerError: shouldFallbackOnConsumerError,
        );
        if (switched != null) return switched;
      }
    }
    throw MusicSourceFallbackException(failures);
  }

  /// The other enabled platforms that could carry the same song. Empty
  /// when there is nothing to switch to.
  List<MusicSource> _crossPlatformCandidates(
    MusicInfo music,
    MusicSourceState sourceState,
  ) {
    return [
      for (final source in kCrossPlatformSourceOrder)
        if (source != music.source &&
            sourceState.enabledFor(source).isNotEmpty)
          source,
    ];
  }

  /// Starts the cross-platform search (same song on the other enabled
  /// platforms). The returned future is shared: starting it once here
  /// lets the requested-quality attempt and the sequential fallback
  /// below use the same search instead of running it twice. Never
  /// throws; returns null when there is no match or the search fails.
  Future<MusicInfo?> _searchCrossPlatformMatch({
    required MusicInfo music,
    required MusicSourceState sourceState,
  }) async {
    final candidates = _crossPlatformCandidates(music, sourceState);
    if (candidates.isEmpty) return null;
    final search =
        _crossPlatformSearch ??
        (String keyword) async {
          final response = await _ref.read(musicApiProvider).searchMusic(
                keyword: keyword,
                source: MusicSource.all,
                page: 1,
                limit: 8,
              );
          return response.list;
        };
    return findCrossPlatformMatch(
      search: search,
      music: music,
      candidateSources: candidates,
    );
  }

  /// Resolves the best cross-platform match (from an already-running
  /// [matchFuture]), starting at the matched track's highest
  /// reported quality so the switch plays the best copy available (not
  /// merely the originally requested one), then degrading on the new
  /// platform's own ladder from there. Returns null when there is no
  /// match or the match cannot be resolved; the caller's failures then
  /// include both platforms' attempts.
  Future<MusicSourceFallbackResult<T>?> _tryCrossPlatform<T>({
    required MusicInfo music,
    required Quality quality,
    required MusicSourceUrlConsumer<T> use,
    required MusicSourceState sourceState,
    required List<MusicSourceAttemptFailure> failures,
    required Set<String> attemptedSourceIds,
    required Future<MusicInfo?> matchFuture,
    bool Function()? isCancelled,
    bool Function(Object error)? shouldFallbackOnConsumerError,
  }) async {
    final matched = await matchFuture;
    if (matched == null) return null;
    if (isCancelled?.call() ?? false) {
      throw const MusicSourceFallbackCancelledException();
    }
    await AppLogger.write(
      'music-source',
      'cross-platform match ${music.source.code}:${music.id} '
      '-> ${matched.source.code}:${matched.id} ${matched.name}',
    );
    try {
      final inner = await useFirstAvailable<T>(
        music: matched,
        quality: crossPlatformStartQuality(matched, quality),
        use: use,
        excludedSourceIds: const <String>{},
        isCancelled: isCancelled,
        shouldFallbackOnConsumerError: shouldFallbackOnConsumerError,
      );
      return MusicSourceFallbackResult<T>(
        source: inner.source,
        value: inner.value,
        attemptedSourceIds: [
          ...attemptedSourceIds,
          ...inner.attemptedSourceIds,
        ],
        music: matched,
      );
    } on MusicSourceFallbackCancelledException {
      rethrow;
    } on MusicSourceFallbackException catch (error) {
      failures.addAll(error.failures);
      return null;
    }
  }
}

class MusicSourceFallbackResult<T> {
  const MusicSourceFallbackResult({
    required this.source,
    required this.value,
    this.attemptedSourceIds = const [],
    this.music,
  });

  final MusicSourceRecord source;
  final T value;
  final List<String> attemptedSourceIds;

  /// The track that was actually resolved. Null when it is the requested
  /// track; set when a cross-platform switch played another platform's
  /// copy of the same song.
  final MusicInfo? music;
}

class MusicSourceAttemptFailure {
  const MusicSourceAttemptFailure({
    required this.source,
    required this.error,
    this.quality,
  });

  final MusicSourceRecord source;
  final Object error;
  final Quality? quality;
}

class MusicSourceFallbackException implements Exception {
  const MusicSourceFallbackException(this.failures);

  final List<MusicSourceAttemptFailure> failures;

  @override
  String toString() {
    if (failures.isEmpty) return '所有已启用音源均无法播放这首歌';
    final last = failures.last;
    final quality = last.quality;
    final suffix = quality == null ? '' : ' ${quality.code}';
    return '所有已启用音源均无法播放这首歌（已尝试 ${failures.length} 次）：'
        '${last.source.name}$suffix：${last.error}';
  }
}

class MusicSourceFallbackCancelledException implements Exception {
  const MusicSourceFallbackCancelledException();
}

Quality chooseMusicSourceQuality({
  required Quality requested,
  required Iterable<Quality> sourceQualities,
  required Iterable<Quality> trackQualities,
}) {
  final rankedSupported = rankMusicSourceQualities(sourceQualities);
  if (rankedSupported.isEmpty) return requested;
  final supported = rankedSupported.toSet();

  // The active source is the authority for requests it explicitly supports.
  // Search metadata is often incomplete and must not silently downgrade one.
  if (supported.contains(requested)) return requested;

  final available = trackQualities.toSet();
  final candidates = [
    for (final quality in rankedSupported)
      if (available.isEmpty || available.contains(quality)) quality,
  ];
  if (candidates.isEmpty) {
    throw const MusicSourceRuntimeException('歌曲与音源没有可用的共同音质');
  }
  final requestedRank = kQualityRank.indexOf(requested);
  for (final quality in candidates) {
    if (kQualityRank.indexOf(quality) >= requestedRank) return quality;
  }
  return candidates.first;
}

List<Quality> musicSourceQualityFallbacks({
  required Quality requested,
  required Iterable<Quality> sourceQualities,
}) {
  final supported = sourceQualities.toSet();
  final requestedRank = kQualityRank.indexOf(requested);
  return List<Quality>.unmodifiable([
    requested,
    for (var index = requestedRank + 1; index < kQualityRank.length; index++)
      if (supported.contains(kQualityRank[index])) kQualityRank[index],
  ]);
}

Quality highestMusicSourceQuality({
  required Iterable<Quality> sourceQualities,
  required Iterable<Quality> trackQualities,
}) {
  final rankedSource = rankMusicSourceQualities(sourceQualities);
  if (rankedSource.isNotEmpty) return rankedSource.first;

  final rankedTrack = rankMusicSourceQualities(trackQualities);
  return rankedTrack.isEmpty ? Quality.k128 : rankedTrack.first;
}

List<Quality> rankMusicSourceQualities(Iterable<Quality> qualities) {
  final values = qualities.toSet();
  return [
    for (final quality in kQualityRank)
      if (values.contains(quality)) quality,
  ];
}

final musicUrlResolverProvider = Provider<MusicUrlResolver>(
  LocalMusicUrlResolver.new,
);

MusicUrlResolver readMusicUrlResolverForTrack(Ref ref, MusicSource source) {
  final resolver = ref.read(musicUrlResolverProvider);
  if (source != MusicSource.am || resolver is! LocalMusicUrlResolver) {
    return resolver;
  }
  // Read together with MusicApi so audio and metadata share the service even
  // if the user changes it during HLS preparation or metadata embedding.
  return LocalMusicUrlResolver(ref, ref.read(appleMusicServiceProvider.future));
}
