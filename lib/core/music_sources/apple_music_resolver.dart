import 'dart:async';
import 'dart:math';

import 'package:apple_music_stream/apple_music_stream.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bass_player/bass_player.dart' show BassPlayerException;

import '../models/apple_music_service.dart';
import '../models/enums.dart';
import '../models/music_info.dart';
import '../models/music_url.dart';
import '../sdk/catalog/ceru_apple_music_client.dart';
import '../sdk/catalog/ikun_apple_music_client.dart';
import '../services/app_logger.dart';
import '../storage/apple_music_card_store.dart';
import 'music_source_models.dart';
import 'music_url_resolver.dart';

final _ikunSource = _sourceRecord(AppleMusicService.ikun);
final _ceruSource = _sourceRecord(AppleMusicService.ceru);
const _logScope = 'music-source-apple';
const _ceruRetryTimeout = Duration(seconds: 10);
const _mediaCacheTtl = Duration(minutes: 5);
const _failedQualityCacheTtl = Duration(hours: 12);
const _consumerFailureCacheTtl = Duration(minutes: 10);

final _mediaCache = <String, _CachedAppleMedia>{};
final _failedQualities = <String, _QualityFailure>{};
final _cachedPreparations = <String, _CachedPreparation>{};

final appleMusicQualityCache = AppleMusicQualityCacheProbe._();

class AppleMusicQualityCacheProbe {
  const AppleMusicQualityCacheProbe._();

  bool allowsProbe(
    AppleMusicService service,
    String card,
    MusicInfo music,
    Quality quality,
  ) {
    final failure = _failedQualities['${service.name}/$card/${music.meta.songId}'];
    if (failure == null || !failure.expiresAt.isAfter(DateTime.now())) {
      return true;
    }
    return kAppleMusicQualities.indexOf(quality) >= failure.successorIndex;
  }
}

@visibleForTesting
void clearAppleMusicResolverCaches() {
  _mediaCache.clear();
  _failedQualities.clear();
  for (final entry in _cachedPreparations.values) {
    unawaited(entry.release());
  }
  _cachedPreparations.clear();
}

String appleMusicQualityKey(
  AppleMusicService service,
  String card,
  MusicInfo music,
  Quality quality,
) => '${service.name}/$card/${music.meta.songId}/${quality.code}';

String appleMusicPreparationKey(
  AppleMusicService service,
  String card,
  MusicInfo music,
  Quality quality,
) => '${appleMusicQualityKey(service, card, music, quality)}/prepared';

Future<AppleMusicMedia?> prefetchAppleMusicMedia({
  required AppleMusicService service,
  required String card,
  required MusicInfo music,
  required Quality quality,
  IkunAppleMusicClient? ikun,
  CeruAppleMusicClient? ceru,
  Duration? timeout,
  bool Function()? isCancelled,
}) async {
  final key = appleMusicQualityKey(service, card, music, quality);
  final cached = _mediaCache[key];
  if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
    return cached.media;
  }
  final media = ikun != null
      ? await ikun.getMedia(card, music, quality)
      : await ceru!.getMedia(card, music, quality, timeout: timeout);
  if (isCancelled?.call() ?? false) return null;
  _mediaCache[key] = _CachedAppleMedia(
    media: media,
    expiresAt: DateTime.now().add(_mediaCacheTtl),
  );
  return media;
}

MusicSourceRecord _sourceRecord(AppleMusicService service) => MusicSourceRecord(
  id: 'builtin-${service.name}-apple-music',
  name: '${service.label} · Apple Music',
  description: 'Apple Music',
  author: service == AppleMusicService.ikun ? 'ikunshare' : service.label,
  homepage: '',
  version: '1',
  origin: 'builtin',
  importedAt: DateTime.fromMillisecondsSinceEpoch(0),
  updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
  capabilities: const {MusicSource.am: kAppleMusicQualities},
);

Future<({AppleMusicService service, String card})> _playbackAccess(
  Ref ref,
  Future<AppleMusicService>? selection,
) async {
  final service =
      await (selection ?? ref.read(appleMusicServiceProvider.future));
  if (service == AppleMusicService.directory) {
    throw AppleMusicException(appleMusicCardRequiredMessage(service));
  }
  final card = await ref.read(appleMusicCardFor(service).future);
  if (card == null || card.isEmpty) {
    throw AppleMusicException(appleMusicCardRequiredMessage(service));
  }
  return (service: service, card: card);
}

/// Only a definite decoder/load failure proves an Apple quality is unplayable.
/// Network trouble is shared by every quality, so caching it would pin the
/// resolver to a broken connection instead of downgrading.
bool _isAppleQualityIncompatible(Object error) {
  if (error is BassPlayerException) {
    // Device/output errors affect every quality; only a stream/decode error
    // proves this particular Apple quality is unplayable.
    return error.code != 3 &&
        error.code != 9 &&
        error.code != 11 &&
        error.code != 23 &&
        error.code != 32 &&
        error.code != 40;
  }
  if (error is PlatformException) {
    return error.code == 'APPLE_STREAM' ||
        error.code == 'BASS_ERROR_FILEFORM' ||
        error.code == 'BASS_ERROR_UNKSTREAM';
  }
  final message = error.toString().toLowerCase();
  return (message.contains('bass') &&
          (message.contains('load') || message.contains('stream'))) ||
      message.contains('unsupported file') ||
      message.contains('format is not supported');
}

void _cacheConsumerFailure(
  Object error,
  Quality candidate,
  int candidateIndex,
  String songKey,
) {
  if (!_isAppleQualityIncompatible(error) ||
      candidateIndex < 0 ||
      candidateIndex + 1 >= kAppleMusicQualities.length) {
    return;
  }
  _failedQualities[songKey] = _QualityFailure(
    successorIndex: candidateIndex + 1,
    expiresAt: DateTime.now().add(_consumerFailureCacheTtl),
  );
}

Future<Quality> highestAppleMusicQuality(
  Ref ref,
  MusicInfo music, {
  Future<AppleMusicService>? selection,
}) async {
  await _playbackAccess(ref, selection);
  return music.sortedQualities
          .map((q) => q.type)
          .where(kAppleMusicQualities.contains)
          .firstOrNull ??
      Quality.flac;
}

Future<MusicSourceFallbackResult<T>> useAppleMusic<T>(
  Ref ref, {
  required MusicInfo music,
  required Quality quality,
  required MusicSourceUrlConsumer<T> use,
  Set<String> excludedSourceIds = const {},
  bool Function()? isCancelled,
  bool Function(Object)? shouldFallbackOnConsumerError,
  Future<AppleMusicService>? selection,
}) async {
  final (:service, :card) = await _playbackAccess(ref, selection);
  final source = service == AppleMusicService.ikun ? _ikunSource : _ceruSource;
  final ikun = service == AppleMusicService.ikun
      ? ref.read(ikunAppleMusicClientProvider)
      : null;
  final ceru = service == AppleMusicService.ceru
      ? ref.read(ceruAppleMusicClientProvider)
      : null;
  final normalized = switch (quality) {
    Quality.master || Quality.hires || Quality.flac24bit => Quality.hires,
    Quality.flac || Quality.ape || Quality.wav => Quality.flac,
    _ => Quality.k320,
  };
  final failures = <MusicSourceAttemptFailure>[];
  final songId = int.tryParse(music.meta.songId.toString()) ?? 'invalid';
  var retryingAfterTimeout = false;
  final songKey = '${service.name}/$card/${music.meta.songId}';
  final failed = _failedQualities[songKey];
  final startIndex = failed != null &&
          failed.expiresAt.isAfter(DateTime.now())
      ? failed.successorIndex
      : kAppleMusicQualities.indexOf(normalized);
  for (final candidate in kAppleMusicQualities.skip(startIndex)) {
    if (isCancelled?.call() ?? false) {
      throw const MusicSourceFallbackCancelledException();
    }
    if (candidate == normalized && excludedSourceIds.contains(source.id)) {
      continue;
    }
    Future<void> Function()? release;
    Timer? cancellation;
    final attempt =
        'service=${service.name} songId=$songId quality=${candidate.code}';
    final candidateIndex = kAppleMusicQualities.indexOf(candidate);
    // A downgrade from an earlier quality stays in force even when this
    // candidate succeeds; the consumer-failure cache expires on its own.
    final downgraded = failed != null && failed.expiresAt.isAfter(DateTime.now());
    final timeout = retryingAfterTimeout ? _ceruRetryTimeout : null;
    final elapsed = Stopwatch()..start();
    var stage = 'resolve_url';
    Map<Object?, Object?>? preparationTimings;
    unawaited(
      AppLogger.write(
        _logScope,
        '${stage}_start $attempt'
        '${timeout == null ? '' : ' timeoutMs=${timeout.inMilliseconds}'}',
      ),
    );
    final mediaKey = appleMusicQualityKey(service, card, music, candidate);
    final preparationKey = appleMusicPreparationKey(
      service,
      card,
      music,
      candidate,
    );
    final cachedPreparation = _cachedPreparations[preparationKey];
    if (cachedPreparation != null &&
        cachedPreparation.expiresAt.isAfter(DateTime.now()) &&
        cachedPreparation.service == service) {
      release = cachedPreparation.release;
      final resolved = MusicUrl(
        url: cachedPreparation.url,
        type: cachedPreparation.quality,
        release: release,
      );
      _cachedPreparations.remove(preparationKey);
      final cachedDowngraded = downgraded && candidate != kAppleMusicQualities.first;
      try {
        final value = await use(source, resolved, music);
        if (!cachedDowngraded) _failedQualities.remove(songKey);
        return MusicSourceFallbackResult(
          source: source,
          value: value,
          attemptedSourceIds: [source.id],
        );
      } catch (error) {
        if (shouldFallbackOnConsumerError != null &&
            !shouldFallbackOnConsumerError(error)) {
          rethrow;
        }
        _cacheConsumerFailure(error, candidate, candidateIndex, songKey);
      }
    }
    _cachedPreparations.remove(preparationKey)?.release();
    try {
      final cached = _mediaCache[mediaKey];
      final media = cached != null && cached.expiresAt.isAfter(DateTime.now())
          ? cached.media
          : await _fetchAndCacheMedia(
              mediaKey,
              card: card,
              music: music,
              quality: candidate,
              ikun: ikun,
              ceru: ceru,
              timeout: timeout,
            );
      if (isCancelled?.call() ?? false) {
        throw const MusicSourceFallbackCancelledException();
      }
      unawaited(
        AppLogger.write(
          _logScope,
          '${stage}_ok $attempt elapsedMs=${elapsed.elapsedMilliseconds}',
        ),
      );
      stage = 'prepare';
      elapsed.reset();
      unawaited(AppLogger.write(_logScope, '${stage}_start $attempt'));
      final random = Random.secure();
      final id = List.generate(
        24,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      var closed = false;
      release = () async {
        if (closed) return;
        closed = true;
        try {
          await AppleMusicStream.release(id);
        } catch (_) {
          // Best effort when the native engine is already shutting down.
        }
      };
      final cancelled = Completer<String>();
      cancellation = Timer.periodic(const Duration(milliseconds: 150), (_) {
        if ((isCancelled?.call() ?? false) && !cancelled.isCompleted) {
          cancelled.completeError(
            const MusicSourceFallbackCancelledException(),
          );
          unawaited(release!());
        }
      });
      final url = await Future.any([
        AppleMusicStream.prepare(
          id: id,
          url: media.url,
          adamId: media.adamId,
          keyEndpoint: media.keyEndpoint,
          card: card,
          service: service.name,
          codec: media.codec,
          onTimings: (timings) => preparationTimings = timings,
        ),
        cancelled.future,
      ]).timeout(const Duration(seconds: 95));
      cancellation.cancel();
      if (isCancelled?.call() ?? false) {
        throw const MusicSourceFallbackCancelledException();
      }
      unawaited(
        AppLogger.write(
          _logScope,
          '${stage}_ok $attempt elapsedMs=${elapsed.elapsedMilliseconds}'
          '${_timingFields(preparationTimings)}',
        ),
      );
      final resolved = MusicUrl(url: url, type: candidate, release: release);
      _cachedPreparations[preparationKey] = _CachedPreparation(
        url: url,
        quality: candidate,
        release: release,
        service: service,
        expiresAt: DateTime.now().add(_mediaCacheTtl),
      );
      stage = 'consumer';
      elapsed.reset();
      final value = await use(source, resolved, music);
      if (isCancelled?.call() ?? false) {
        throw const MusicSourceFallbackCancelledException();
      }
      if (!downgraded) _failedQualities.remove(songKey);
      _cachedPreparations.remove(preparationKey);
      return MusicSourceFallbackResult(
        source: source,
        value: value,
        attemptedSourceIds: [source.id],
      );
    } catch (error) {
      final elapsedMs = elapsed.elapsedMilliseconds;
      await release?.call();
      if (error is MusicSourceFallbackCancelledException ||
          (isCancelled?.call() ?? false)) {
        throw const MusicSourceFallbackCancelledException();
      }
      final reason = switch (error) {
        CeruRequestException(:final type, :final status) =>
          'type=${type?.name ?? 'response'}'
              '${status == null ? '' : ' status=$status'}',
        PlatformException(:final code) => 'code=$code',
        _ => 'type=${error.runtimeType}',
      };
      unawaited(
        AppLogger.write(
          _logScope,
          '${stage}_failed $attempt elapsedMs=$elapsedMs $reason'
          '${stage == 'prepare' ? _timingFields(preparationTimings) : ''}',
        ),
      );
      if (stage == 'consumer' &&
          shouldFallbackOnConsumerError != null &&
          !shouldFallbackOnConsumerError(error)) {
        rethrow;
      }
      final cached = _cachedPreparations.remove(preparationKey);
      if (cached != null && !identical(cached.release, release)) {
        await cached.release();
      }
      if (stage == 'resolve_url') {
        _mediaCache.remove(mediaKey);
      }
      final safeError = error is PlatformException
          ? AppleMusicException(error.message ?? 'Apple Music 音频准备失败')
          : error;
      failures.add(
        MusicSourceAttemptFailure(
          source: source,
          quality: candidate,
          error: safeError,
        ),
      );
      final transient = error is CeruRequestException &&
          (error.isReceiveTimeout || error.stopsQualityFallback);
      if (stage == 'consumer') {
        _cacheConsumerFailure(error, candidate, candidateIndex, songKey);
      } else if (!transient &&
          candidateIndex >= 0 &&
          candidateIndex + 1 < kAppleMusicQualities.length) {
        _failedQualities[songKey] = _QualityFailure(
          successorIndex: candidateIndex + 1,
          expiresAt: DateTime.now().add(_failedQualityCacheTtl),
        );
      }
      if (stage == 'resolve_url' && error is CeruRequestException) {
        if (error.stopsQualityFallback ||
            (retryingAfterTimeout && error.isReceiveTimeout)) {
          break;
        }
        if (error.isReceiveTimeout) retryingAfterTimeout = true;
      }
    } finally {
      cancellation?.cancel();
    }
  }
  throw MusicSourceFallbackException(failures);
}

Future<AppleMusicMedia> _fetchAndCacheMedia(
  String key, {
  required String card,
  required MusicInfo music,
  required Quality quality,
  required IkunAppleMusicClient? ikun,
  required CeruAppleMusicClient? ceru,
  Duration? timeout,
}) async {
  final media = ikun != null
      ? await ikun.getMedia(card, music, quality)
      : await ceru!.getMedia(card, music, quality, timeout: timeout);
  _mediaCache[key] = _CachedAppleMedia(
    media: media,
    expiresAt: DateTime.now().add(_mediaCacheTtl),
  );
  return media;
}

String _timingFields(Map<Object?, Object?>? timings) => [
  for (final stage in ['playlist', 'init', 'template', 'index'])
    for (final suffix in ['Ms', 'Error', 'Status'])
      if (timings?['$stage$suffix'] case final Object value)
        ' $stage$suffix=$value',
].join();

class _CachedAppleMedia {
  const _CachedAppleMedia({required this.media, required this.expiresAt});

  final AppleMusicMedia media;
  final DateTime expiresAt;
}

class _QualityFailure {
  const _QualityFailure({required this.successorIndex, required this.expiresAt});

  final int successorIndex;
  final DateTime expiresAt;
}

class _CachedPreparation {
  const _CachedPreparation({
    required this.url,
    required this.quality,
    required this.release,
    required this.service,
    required this.expiresAt,
  });

  final String url;
  final Quality quality;
  final Future<void> Function() release;
  final AppleMusicService service;
  final DateTime expiresAt;
}