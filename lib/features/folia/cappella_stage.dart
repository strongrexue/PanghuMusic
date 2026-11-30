/// Folia「群唱 cappella」歌词样式（从零移植，蓝本只读核对）。
///
/// 蓝本（D:\projects\folia-sonnet-research，只读）：
///   src/components/visualizer/cappella/cappellaMessages.ts:12-21,36-228
///     FNV-1a hash + seededUnit → 确定性消息编排（左右侧 / forceRight / carry / flip / 随机表情配额）
///   src/components/visualizer/cappella/cappellaReveal.ts:33-87,91-105,115-150,152-168,178-197
///     逐字 reveal（二分定位 count）+ 淡入 max(Δt,40ms)；AI 语义词着色刻意禁用
///   src/components/visualizer/cappella/cappellaConstants.ts:7-24
///     SHORT_LINE_CHAR_LIMIT=12 / MAX_VISIBLE=20 / AVATAR_GRID=3 / RIGHT_INDEX=8
///     WIDTH_LOOKAHEAD=0.2s / DEFAULT_FADE=220ms / MIN_FADE=40ms
///   src/components/visualizer/cappella/cappellaIntensity.ts:7-134
///     calm / normal / chaotic 三档硬编码参数
///   src/components/visualizer/cappella/entry.tsx:22-57
///     mode cappella / order 110 / labelKey ui.visualizerCappella
///   src/i18n/locales/zh-CN.ts:2440 visualizerCappella: "群唱"
///
/// 与蓝本的差异（受目标工程数据源限制，均为刻意降级）：
///   * 无 agentId / TTML → 走「无 agent」路径（sideSequence 左右分配），
///     cappellaMessageSenders.ts 的 agentId 分支不还原。
///   * 无真分轨 → 两条 motion 信号（voicePop / bubbleSway）用
///     stage.envelopeSource（FoliaApproxEnvelopeSource，基于 AudioBands）近似。
///   * 头像/表情无实体资源 → 头像用「seed 取色圆形 + 首字」，emoji 用 Unicode
///     字符占位。真实资源路径约定（主会话后续拷贝并替换降级实现）：
///       assets/folia/cappella/avatar/*.webp  （15 张：avatar2-6、8-17，无 avatar7）
///       assets/folia/cappella/emo/*.webp     （9 张：happy1/love1/normal1/sleepy1-3/vibe1-3）
///     此处不硬引用尚不存在的文件，避免 analyze 报错。
///   * IndexedDB 自定义图片持久化 → 禁用（无网络、无持久化）。
///   * AI 语义词着色 → 刻意不接 folia_word_colors（cappellaReveal.ts:178）。
///   * framer-motion 弹簧/pretext 逐前缀测量 → 用 CurvedAnimation + TextPainter 近似。
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../player/lyric_parser.dart';
import '../player/widgets/player_palette.dart';
import 'folia_stage_registry.dart';
import 'folia_syllable_timing.dart';
import 'folia_theme.dart';

// ---- 蓝本常量（cappellaConstants.ts:7-24）----------------------------------

const int kCappellaShortLineCharLimit = 12;
const int kCappellaMaxVisibleMessages = 20;
const int kCappellaAvatarGridSize = 3;
const List<int> kCappellaLeftAvatarIndices = <int>[0, 3, 6, 1, 4];
const int kCappellaRightAvatarIndex = 8;
const String kCappellaInterludeText = '......';
const int kCappellaWidthLookaheadMs = 200; // CAPPELLA_WIDTH_LOOKAHEAD_SECONDS = 0.2
const int kCappellaDefaultFadeMs = 220; // DEFAULT_CHAR_FADE_MS
const int kCappellaMinFadeMs = 40; // MIN_CHAR_FADE_MS

/// 无实体资源时的降级表情池（9 个，对应蓝本 emo/*.webp 9 张）。
/// 主会话拷贝真实资源后可把 [CappellaMessage.emoGlyph] 换成 Image.asset。
const List<String> kCappellaFallbackEmojiPool = <String>[
  '😊', '❤️', '😌', '😴', '😪', '😵', '🤩', '😎', '🥰',
];

/// 真实内置头像资源（15 张），顺序按蓝本 avatarImages.ts:30 的文件名
/// localeCompare 排序（avatar10..17 先于 avatar2..6/8/9）。
const List<String> kCappellaAvatarAssets = <String>[
  'assets/folia/cappella/avatar/avatar10.webp',
  'assets/folia/cappella/avatar/avatar11.webp',
  'assets/folia/cappella/avatar/avatar12.webp',
  'assets/folia/cappella/avatar/avatar13.webp',
  'assets/folia/cappella/avatar/avatar14.webp',
  'assets/folia/cappella/avatar/avatar15.webp',
  'assets/folia/cappella/avatar/avatar16.webp',
  'assets/folia/cappella/avatar/avatar17.webp',
  'assets/folia/cappella/avatar/avatar2.webp',
  'assets/folia/cappella/avatar/avatar3.webp',
  'assets/folia/cappella/avatar/avatar4.webp',
  'assets/folia/cappella/avatar/avatar5.webp',
  'assets/folia/cappella/avatar/avatar6.webp',
  'assets/folia/cappella/avatar/avatar8.webp',
  'assets/folia/cappella/avatar/avatar9.webp',
];

/// 真实内置表情资源（9 张），按文件名 localeCompare 排序（emoImages.ts:12）。
const List<String> kCappellaEmoAssets = <String>[
  'assets/folia/cappella/emo/happy1.webp',
  'assets/folia/cappella/emo/love1.webp',
  'assets/folia/cappella/emo/normal1.webp',
  'assets/folia/cappella/emo/sleepy1.webp',
  'assets/folia/cappella/emo/sleepy2.webp',
  'assets/folia/cappella/emo/sleepy3.webp',
  'assets/folia/cappella/emo/vibe1.webp',
  'assets/folia/cappella/emo/vibe2.webp',
  'assets/folia/cappella/emo/vibe3.webp',
];

/// 复刻 avatarImages.ts:52-78 的稳定头像选取：右侧由 seed 决定固定一张，
/// 左侧从排除右侧后的池中按 (avatarIndex + leftOffset) 取模选取。
String cappellaAvatarAssetFor(
  int avatarIndex, {
  String side = 'left',
  String seed = 'cappella',
}) {
  final list = kCappellaAvatarAssets;
  if (list.isEmpty) return '';
  int seededIndex(String s) => cappellaHashString('$seed|$s|${list.length}') % list.length;
  final rightIdx = seededIndex('right');
  if (side == 'right') return list[rightIdx];
  final leftPool = <String>[
    for (var i = 0; i < list.length; i++)
      if (i != rightIdx) list[i],
  ];
  if (leftPool.isEmpty) return list[rightIdx];
  final leftOffset = cappellaHashString('$seed|left|${leftPool.length}') % leftPool.length;
  final resolved = (avatarIndex + leftOffset).abs() % leftPool.length;
  return leftPool[resolved];
}

// ---- 调参 / 强度档 ----------------------------------------------------------

enum CappellaAvatarSource { cover, builtin, color, custom }

enum CappellaEmojiPackSource { builtin, custom }

/// 本样式内部调参类（const 默认；三档强度常量见 [CappellaIntensityConfig]）。
/// 抽屉接入由主会话后续处理，本文件不碰 sonnet_tuning.dart。
class CappellaTuning {
  const CappellaTuning({
    this.showEmoMessages = true,
    this.avatarSource = CappellaAvatarSource.cover,
    this.emojiPackSource = CappellaEmojiPackSource.builtin,
    this.animationIntensity = 'normal',
  });

  static const CappellaTuning defaults = CappellaTuning();

  final bool showEmoMessages;
  final CappellaAvatarSource avatarSource;
  final CappellaEmojiPackSource emojiPackSource;

  /// calm / normal / chaotic（蓝本 theme.animationIntensity）。
  final String animationIntensity;
}

@immutable
class CappellaSequencingConfig {
  const CappellaSequencingConfig({
    required this.forceRightEveryLines,
    required this.shortLineCarryChance,
    required this.sideSequence,
    required this.sideFlipChance,
    required this.randomEmoChance,
    required this.minLinesBetweenRandomEmos,
    required this.maxRandomEmoRatio,
  });

  final int forceRightEveryLines;
  final double shortLineCarryChance;
  final List<String> sideSequence;
  final double sideFlipChance;
  final double randomEmoChance;
  final int minLinesBetweenRandomEmos;
  final double maxRandomEmoRatio;
}

@immutable
class CappellaMotionConfig {
  const CappellaMotionConfig({
    required this.rowEnterY,
    required this.rowEnterScale,
    required this.rowEnterDuration,
    required this.rowExitY,
    required this.rowExitScale,
    required this.rowExitDuration,
    required this.avatarStiffness,
    required this.avatarDamping,
    required this.avatarMass,
    required this.activeScale,
    required this.passedScale,
    required this.passedOpacity,
    required this.activeFontMultiplier,
    required this.inactiveFontMultiplier,
    required this.activePaddingX,
    required this.activePaddingY,
    required this.inactivePaddingX,
    required this.inactivePaddingY,
    required this.activeMinHeight,
    required this.inactiveMinHeight,
    required this.glowOpacity,
    required this.glowDuration,
    required this.glowRightAlpha,
    required this.glowLeftAlpha,
    required this.activeShadowAlpha,
    required this.emoActiveSize,
    required this.emoInactiveSize,
    required this.emoEnterScale,
    required this.emoSizeTransitionDuration,
  });

  final double rowEnterY;
  final double rowEnterScale;
  final double rowEnterDuration;
  final double rowExitY;
  final double rowExitScale;
  final double rowExitDuration;
  final double avatarStiffness;
  final double avatarDamping;
  final double avatarMass;
  final double activeScale;
  final double passedScale;
  final double passedOpacity;
  final double activeFontMultiplier;
  final double inactiveFontMultiplier;
  final double activePaddingX;
  final double activePaddingY;
  final double inactivePaddingX;
  final double inactivePaddingY;
  final double activeMinHeight;
  final double inactiveMinHeight;
  final double glowOpacity;
  final double glowDuration;
  final double glowRightAlpha;
  final double glowLeftAlpha;
  final double activeShadowAlpha;
  final double emoActiveSize;
  final double emoInactiveSize;
  final double emoEnterScale;
  final double emoSizeTransitionDuration;
}

@immutable
class CappellaIntensityConfig {
  const CappellaIntensityConfig({
    required this.sequencing,
    required this.motion,
  });

  final CappellaSequencingConfig sequencing;
  final CappellaMotionConfig motion;
}

/// 三档硬编码参数，逐值对齐 cappellaIntensity.ts:7-134。
CappellaIntensityConfig getCappellaIntensityConfig(String animationIntensity) {
  if (animationIntensity == 'calm') {
    return const CappellaIntensityConfig(
      sequencing: CappellaSequencingConfig(
        forceRightEveryLines: 7,
        shortLineCarryChance: 0.92,
        sideSequence: <String>['left', 'left', 'right', 'left', 'right'],
        sideFlipChance: 0.08,
        randomEmoChance: 0,
        minLinesBetweenRandomEmos: 6,
        maxRandomEmoRatio: 0,
      ),
      motion: CappellaMotionConfig(
        rowEnterY: 14, rowEnterScale: 0.992, rowEnterDuration: 0.28,
        rowExitY: -10, rowExitScale: 0.985, rowExitDuration: 0.22,
        avatarStiffness: 280, avatarDamping: 30, avatarMass: 0.78,
        activeScale: 1.07, passedScale: 0.96, passedOpacity: 0.88,
        activeFontMultiplier: 1.22, inactiveFontMultiplier: 0.96,
        activePaddingX: 18, activePaddingY: 14,
        inactivePaddingX: 16, inactivePaddingY: 12,
        activeMinHeight: 58, inactiveMinHeight: 44,
        glowOpacity: 0.26, glowDuration: 2.2,
        glowRightAlpha: 0.26, glowLeftAlpha: 0.14, activeShadowAlpha: 0.24,
        emoActiveSize: 132, emoInactiveSize: 96,
        emoEnterScale: 0.74, emoSizeTransitionDuration: 0.22,
      ),
    );
  }
  if (animationIntensity == 'chaotic') {
    return const CappellaIntensityConfig(
      sequencing: CappellaSequencingConfig(
        forceRightEveryLines: 3,
        shortLineCarryChance: 0.36,
        sideSequence: <String>['left', 'right', 'right', 'left', 'right', 'left'],
        sideFlipChance: 0.42,
        randomEmoChance: 0.22,
        minLinesBetweenRandomEmos: 2,
        maxRandomEmoRatio: 1 / 6,
      ),
      motion: CappellaMotionConfig(
        rowEnterY: 30, rowEnterScale: 0.968, rowEnterDuration: 0.38,
        rowExitY: -26, rowExitScale: 0.94, rowExitDuration: 0.28,
        avatarStiffness: 360, avatarDamping: 24, avatarMass: 0.68,
        activeScale: 1.18, passedScale: 0.88, passedOpacity: 0.76,
        activeFontMultiplier: 1.4, inactiveFontMultiplier: 0.92,
        activePaddingX: 22, activePaddingY: 17,
        inactivePaddingX: 15, inactivePaddingY: 11,
        activeMinHeight: 68, inactiveMinHeight: 42,
        glowOpacity: 0.52, glowDuration: 1.35,
        glowRightAlpha: 0.42, glowLeftAlpha: 0.24, activeShadowAlpha: 0.42,
        emoActiveSize: 178, emoInactiveSize: 122,
        emoEnterScale: 0.54, emoSizeTransitionDuration: 0.28,
      ),
    );
  }
  // normal
  return const CappellaIntensityConfig(
    sequencing: CappellaSequencingConfig(
      forceRightEveryLines: 5,
      shortLineCarryChance: 0.68,
      sideSequence: <String>['left', 'right', 'left', 'right', 'right'],
      sideFlipChance: 0.18,
      randomEmoChance: 0.1,
      minLinesBetweenRandomEmos: 3,
      maxRandomEmoRatio: 1 / 8,
    ),
    motion: CappellaMotionConfig(
      rowEnterY: 22, rowEnterScale: 0.98, rowEnterDuration: 0.32,
      rowExitY: -18, rowExitScale: 0.965, rowExitDuration: 0.24,
      avatarStiffness: 340, avatarDamping: 28, avatarMass: 0.72,
      activeScale: 1.12, passedScale: 0.92, passedOpacity: 0.82,
      activeFontMultiplier: 1.34, inactiveFontMultiplier: 0.94,
      activePaddingX: 20, activePaddingY: 16,
      inactivePaddingX: 16, inactivePaddingY: 12,
      activeMinHeight: 64, inactiveMinHeight: 44,
      glowOpacity: 0.4, glowDuration: 1.8,
      glowRightAlpha: 0.34, glowLeftAlpha: 0.18, activeShadowAlpha: 0.34,
      emoActiveSize: 160, emoInactiveSize: 110,
      emoEnterScale: 0.6, emoSizeTransitionDuration: 0.25,
    ),
  );
}

// ---- 确定性 hash（cappellaMessages.ts:12-21）-------------------------------

/// FNV-1a 32-bit，逐值对齐 cappellaMessages.ts:12-19。
int cappellaHashString(String input) {
  var hash = 2166136261;
  for (var i = 0; i < input.length; i++) {
    hash ^= input.codeUnitAt(i);
    hash = _imul(hash, 16777619);
  }
  return hash & 0xFFFFFFFF;
}

/// JS Math.imul 等价：32 位有符号乘法取低 32 位。
int _imul(int a, int b) {
  final big = (a & 0xFFFFFFFF) * (b & 0xFFFFFFFF);
  return big & 0xFFFFFFFF;
}

/// seededUnit(...parts) = hash(parts.join('|')) / 0xffffffff（cappellaMessages.ts:21）。
double cappellaSeededUnit(List<Object> parts) =>
    cappellaHashString(parts.join('|')) / 0xFFFFFFFF;

// ---- 消息模型 --------------------------------------------------------------

enum CappellaMessageKind { title, lyric, emo }

@immutable
class CappellaMessage {
  const CappellaMessage({
    required this.id,
    required this.kind,
    required this.text,
    required this.side,
    required this.avatarIndex,
    required this.lineIndex,
    this.startMs = 0,
    this.endMs = 0,
    this.words = const <KaraokeWordTiming>[],
    this.emoGlyph,
    this.activationStartMs,
    this.activationEndMs,
  });

  final String id;
  final CappellaMessageKind kind;
  final String text;
  final String side; // 'left' / 'right'
  final int avatarIndex;
  final int lineIndex;
  final int startMs;
  final int endMs;
  final List<KaraokeWordTiming> words;
  final String? emoGlyph;
  final int? activationStartMs;
  final int? activationEndMs;

  bool get isTimed =>
      kind == CappellaMessageKind.lyric || kind == CappellaMessageKind.emo;
}

int _countCompactChars(String text) =>
    text.replaceAll(RegExp(r'\s'), '').runes.length;

String _pickStableEmo(List<String> pool, List<Object> seedParts) {
  if (pool.isEmpty) return '';
  final index =
      (cappellaSeededUnit(seedParts) * pool.length).floor() % pool.length;
  return pool[index];
}

/// 编排确定性聊天流，逐值对齐 cappellaMessages.ts:36-228（无 agent 路径）。
///
/// 蓝本 getEffectiveRenderEndTime (:32-33) 取 min(line.end, nextLine.start)。
List<CappellaMessage> buildCappellaMessages({
  required List<KaraokeLyricLine> lines,
  required String titleText,
  CappellaIntensityConfig? config,
  CappellaTuning tuning = CappellaTuning.defaults,
  List<String> emoPool = kCappellaFallbackEmojiPool,
  bool forcePreviewEmo = false,
}) {
  final cfg = config ?? getCappellaIntensityConfig(tuning.animationIntensity);
  final seq = cfg.sequencing;
  final messages = <CappellaMessage>[
    CappellaMessage(
      id: 'title',
      kind: CappellaMessageKind.title,
      text: titleText,
      side: 'right',
      avatarIndex: kCappellaAvatarGridSize * kCappellaAvatarGridSize - 1,
      lineIndex: -1,
    ),
  ];

  final showEmo = tuning.showEmoMessages && emoPool.isNotEmpty;

  if (lines.isEmpty) {
    if (showEmo) {
      final emo = _pickStableEmo(emoPool, <Object>[
        'no-lyrics', titleText, seq.forceRightEveryLines,
      ]);
      messages.add(CappellaMessage(
        id: 'emo-no-lyrics',
        kind: CappellaMessageKind.emo,
        text: kCappellaInterludeText,
        side: 'right',
        avatarIndex: kCappellaRightAvatarIndex,
        lineIndex: 0,
        emoGlyph: emo,
        activationStartMs: 0,
        activationEndMs: 999999,
      ));
    }
    return messages;
  }

  var sideCursor = 0;
  var nextLeftAvatarCursor = 0;
  CappellaMessage? lastLyricSender;
  var lyricMessagesSinceRandomEmo = 1 << 30;
  var randomEmoCount = 0;
  final randomEmoCap = (lines.length * seq.maxRandomEmoRatio).floor();

  for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
    final line = lines[lineIndex];
    final nextLine = lineIndex + 1 < lines.length ? lines[lineIndex + 1] : null;
    final isShort = _countCompactChars(line.text) <= kCappellaShortLineCharLimit;

    // 无 agent 路径：forceRight / carry / sideSequence / flip（cappellaMessages.ts:95-123）
    final shouldForceRight = (lineIndex + 1) % seq.forceRightEveryLines == 0;
    final shouldCarry = isShort &&
        lastLyricSender != null &&
        cappellaSeededUnit(<Object>['carry', line.startMs, lineIndex]) <=
            seq.shortLineCarryChance;
    final baseSide = seq.sideSequence[sideCursor % seq.sideSequence.length];
    final shouldFlip = !shouldForceRight &&
        cappellaSeededUnit(<Object>['flip', line.startMs, lineIndex]) <
            seq.sideFlipChance;
    final resolvedSide = shouldFlip
        ? (baseSide == 'left' ? 'right' : 'left')
        : baseSide;

    late final String side;
    late final int avatarIndex;
    if (shouldForceRight) {
      side = 'right';
      avatarIndex = kCappellaRightAvatarIndex;
    } else if (shouldCarry) {
      side = lastLyricSender.side;
      avatarIndex = lastLyricSender.avatarIndex;
    } else {
      side = resolvedSide;
      avatarIndex = side == 'left'
          ? kCappellaLeftAvatarIndices[
              nextLeftAvatarCursor % kCappellaLeftAvatarIndices.length]
          : kCappellaRightAvatarIndex;
    }

    final isInterlude = line.text == kCappellaInterludeText;
    final effectiveEnd = math.min(
      line.endMs,
      nextLine?.startMs ?? (1 << 30),
    );

    if (isInterlude && showEmo) {
      final emo = _pickStableEmo(emoPool, <Object>[
        'interlude', line.startMs, lineIndex,
      ]);
      messages.add(CappellaMessage(
        id: 'emo-${line.startMs}-$lineIndex',
        kind: CappellaMessageKind.emo,
        text: line.text,
        side: side,
        avatarIndex: avatarIndex,
        lineIndex: lineIndex,
        startMs: line.startMs,
        endMs: line.endMs,
        emoGlyph: emo,
        activationStartMs: line.startMs,
        activationEndMs: math.max(line.startMs + 120, effectiveEnd),
      ));
    } else {
      messages.add(CappellaMessage(
        id: 'line-${line.startMs}-$lineIndex',
        kind: CappellaMessageKind.lyric,
        text: line.text,
        side: side,
        avatarIndex: avatarIndex,
        lineIndex: lineIndex,
        startMs: line.startMs,
        endMs: line.endMs,
        words: line.words,
      ));
    }
    lyricMessagesSinceRandomEmo++;

    // 随机表情配额（cappellaMessages.ts:154-182）
    final canAppendRandomEmo = !isInterlude &&
        showEmo &&
        seq.randomEmoChance > 0 &&
        randomEmoCount < randomEmoCap &&
        lyricMessagesSinceRandomEmo >= seq.minLinesBetweenRandomEmos &&
        line.words.isNotEmpty;
    if (canAppendRandomEmo) {
      final score = cappellaSeededUnit(<Object>[
        'random-emo', line.startMs, line.endMs, lineIndex, seq.randomEmoChance,
      ]);
      if (score < seq.randomEmoChance) {
        final emo = _pickStableEmo(emoPool, <Object>[
          'reaction', line.startMs, line.endMs, lineIndex, side,
        ]);
        messages.add(CappellaMessage(
          id: 'emo-reaction-${line.startMs}-$lineIndex',
          kind: CappellaMessageKind.emo,
          text: line.text,
          side: side,
          avatarIndex: avatarIndex,
          lineIndex: lineIndex,
          startMs: line.startMs,
          endMs: line.endMs,
          emoGlyph: emo,
          activationStartMs: line.endMs,
          activationEndMs: math.max(line.endMs + 80, effectiveEnd),
        ));
        randomEmoCount++;
        lyricMessagesSinceRandomEmo = 0;
      }
    }

    // 游标推进（cappellaMessages.ts:184-197，无 agent 分支）
    if (shouldForceRight) {
      sideCursor = 0;
      lastLyricSender = null;
    } else if (!shouldCarry) {
      if (side == 'left') nextLeftAvatarCursor++;
      sideCursor++;
      lastLyricSender = messages.last;
    } else {
      lastLyricSender = messages.last;
    }
  }

  if (forcePreviewEmo &&
      showEmo &&
      !messages.any((m) => m.kind == CappellaMessageKind.emo)) {
    final emo = _pickStableEmo(emoPool, <Object>[
      'preview-emo', titleText, lines.length,
    ]);
    messages.insert(
      1,
      CappellaMessage(
        id: 'emo-preview',
        kind: CappellaMessageKind.emo,
        text: lines.first.text,
        side: 'right',
        avatarIndex: kCappellaRightAvatarIndex,
        lineIndex: -1,
        emoGlyph: emo,
        activationStartMs: 0,
        activationEndMs: 1 << 30,
      ),
    );
  }

  return messages;
}

// ---- 逐字 reveal（cappellaReveal.ts）---------------------------------------

/// 与 folia_syllable_timing.dart 的 grapheme 口径一致的切分（供 reveal 用）。
List<String> cappellaSplitGraphemes(String text) {
  if (text.isEmpty) return const <String>[];
  final runes = text.runes.toList();
  final clusters = <String>[];
  final buffer = StringBuffer();
  var i = 0;
  while (i < runes.length) {
    buffer.writeCharCode(runes[i]);
    i++;
    while (i < runes.length &&
        !foliaIsCjkRune(runes[i]) &&
        (_isCappellaCombining(runes[i]) ||
            _isCappellaVariation(runes[i]) ||
            runes[i] == 0x200D)) {
      final isJoiner = runes[i] == 0x200D;
      buffer.writeCharCode(runes[i]);
      i++;
      if (isJoiner && i < runes.length) {
        buffer.writeCharCode(runes[i]);
        i++;
      }
    }
    clusters.add(buffer.toString());
    buffer.clear();
  }
  return clusters;
}

bool _isCappellaCombining(int r) =>
    (r >= 0x0300 && r <= 0x036F) ||
    (r >= 0x1AB0 && r <= 0x1AFF) ||
    (r >= 0x1DC0 && r <= 0x1DFF) ||
    (r >= 0x20D0 && r <= 0x20FF) ||
    (r >= 0xFE20 && r <= 0xFE2F);

bool _isCappellaVariation(int r) =>
    (r >= 0xFE00 && r <= 0xFE0F) ||
    (r >= 0xE0100 && r <= 0xE01EF);

/// 逐字 reveal 时间（ms），对齐 cappellaReveal.ts:33-87。
/// 每个字的出现时刻取 word timing 拆出的音节 start；词间字符并入下一词，
/// 尾部字符并入最后定时字；结果保证单调不减。
List<int> buildCappellaRevealTimes(CappellaMessage message) {
  final chars = cappellaSplitGraphemes(message.text);
  if (chars.isEmpty) return const <int>[];
  final reveal = List<int>.filled(chars.length, message.endMs);

  var cursor = 0;
  var prevEndChar = 0;
  var lastResolved = message.startMs;
  var hasResolved = false;

  for (final word in message.words) {
    final idx = message.text.indexOf(word.text, cursor);
    if (idx < 0) continue;
    final end = idx + word.text.length;
    final startChar =
        cappellaSplitGraphemes(message.text.substring(0, idx)).length;
    final endChar =
        cappellaSplitGraphemes(message.text.substring(0, end)).length;
    final syllables = syllablesForWord(word.text, word.startMs, word.endMs);

    for (var ci = prevEndChar; ci < startChar && ci < reveal.length; ci++) {
      reveal[ci] = word.startMs; // 词间字符并入下一词
    }
    for (var k = 0; k < syllables.length; k++) {
      final target = startChar + k;
      if (target >= reveal.length) break;
      reveal[target] = syllables[k].startMs;
      if (syllables[k].startMs > lastResolved) {
        lastResolved = syllables[k].startMs;
      }
      hasResolved = true;
    }
    prevEndChar = endChar;
    cursor = end;
  }

  final trailing = hasResolved ? lastResolved : message.endMs;
  for (var ci = prevEndChar; ci < reveal.length; ci++) {
    reveal[ci] = trailing;
  }

  // 单调化（二分查找前提：revealTimes 单调，cappellaReveal.ts:89）。
  for (var i = 1; i < reveal.length; i++) {
    if (reveal[i] < reveal[i - 1]) reveal[i] = reveal[i - 1];
  }
  return reveal;
}

/// 二分定位当前可见字数，O(log n)，对齐 cappellaReveal.ts:91-105。
int cappellaCharacterCountAtTime(List<int> revealTimes, int currentTimeMs) {
  var low = 0;
  var high = revealTimes.length;
  while (low < high) {
    final mid = (low + high) ~/ 2;
    if (revealTimes[mid] <= currentTimeMs) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low;
}

/// 逐字淡入时长（ms），fade = max(Δt, 40ms)，默认 220ms，
/// 对齐 cappellaReveal.ts:115-150。
List<int> buildCappellaFadeDurationsMs(
  CappellaMessage message,
  List<String> chars,
) {
  final fade = List<int>.filled(chars.length, kCappellaDefaultFadeMs);
  var cursor = 0;
  for (final word in message.words) {
    final idx = message.text.indexOf(word.text, cursor);
    if (idx < 0) continue;
    final end = idx + word.text.length;
    final startChar =
        cappellaSplitGraphemes(message.text.substring(0, idx)).length;
    final syllables = syllablesForWord(word.text, word.startMs, word.endMs);
    for (var k = 0; k < syllables.length; k++) {
      final target = startChar + k;
      if (target >= fade.length) break;
      fade[target] = math.max(
        syllables[k].endMs - syllables[k].startMs,
        kCappellaMinFadeMs,
      );
    }
    cursor = end;
  }
  return fade;
}

/// 气泡宽度提前 0.2s 扩展（cappellaConstants.ts:17-19）：
/// bubbleTargetTimes = revealTimes - 200ms。
List<int> cappellaBubbleTargetTimes(List<int> revealTimes) =>
    revealTimes.map((t) => t - kCappellaWidthLookaheadMs).toList();

/// 时间戳就绪时刻 = max(reveal + fade)，对齐 cappellaReveal.ts:152-168。
int cappellaTimestampReadyMs(
  CappellaMessage message,
  List<int> revealTimes,
  List<int> fadeMs,
) {
  var latest = message.startMs;
  for (var i = 0; i < revealTimes.length; i++) {
    final t = revealTimes[i];
    if (t >= (1 << 30)) continue;
    final ready = t + (i < fadeMs.length ? fadeMs[i] : kCappellaDefaultFadeMs);
    if (ready > latest) latest = ready;
  }
  return latest;
}

// ---- 颜色 / 可视窗口 --------------------------------------------------------

Color _mix(Color a, Color b, double t) =>
    Color.lerp(a, b, t.clamp(0.0, 1.0)) ?? a;

/// 气泡颜色，对齐 cappellaMessageLayout.ts:152-168。
/// 右：mix(accent, primary, 0.18, 0.94) 底 + mix(...,0.34,0.3) 边；
/// 左：accentMix=0.18+tone*0.62，mix(secondary, accent, accentMix, 1) 底。
({Color fill, Color border, Color text}) cappellaBubbleColors({
  required FoliaTheme theme,
  required String side,
  required int avatarIndex,
}) {
  if (side == 'right') {
    final fill = _mix(
      _mix(theme.accent, theme.primary, 0.18),
      theme.primary,
      0.94,
    );
    final border = _mix(fill, theme.primary, 0.34);
    return (fill: fill, border: border, text: theme.background);
  }
  final tone = (avatarIndex % 5) / 4.0;
  final accentMix = 0.18 + tone * 0.62;
  final fill = _mix(theme.secondaryColor, theme.accent, accentMix);
  final border = _mix(fill, theme.accent, 0.34);
  return (fill: fill, border: border, text: theme.primary);
}

Color _avatarColor(int avatarIndex, FoliaTheme theme) {
  final hue = (avatarIndex * 47.0) % 360;
  final base = HSVColor.fromAHSV(1.0, hue, 0.62, 0.9).toColor();
  return Color.lerp(base, theme.accent, 0.15) ?? base;
}

/// 可见消息窗口（蓝本 cappellaMessageLayout.ts:70-127 的简化）：
/// 锚定当前行，向前保留上下文、向后含一条预告，上限 MAX_VISIBLE_MESSAGES。
List<CappellaMessage> cappellaVisibleMessages(
  List<CappellaMessage> messages,
  int activeLineIndex,
) {
  if (messages.isEmpty) return const <CappellaMessage>[];
  var anchor = 0;
  for (var i = 0; i < messages.length; i++) {
    final m = messages[i];
    if (m.isTimed && m.lineIndex <= activeLineIndex) {
      anchor = i;
    } else if (m.isTimed && m.lineIndex > activeLineIndex) {
      break;
    }
  }
  // 含一条预告（anchor+1）但不超过上限。
  final end = math.min(anchor + 2, messages.length);
  final start = math.max(0, end - kCappellaMaxVisibleMessages);
  return messages.sublist(start, end);
}

String _formatTimestamp(int ms) {
  final total = ms < 0 ? 0 : ms ~/ 1000;
  final m = total ~/ 60;
  final s = total % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

// ---- 字体注入（复刻 still_stage.dart:127-188）------------------------------

String _foliaFontFamilyForStyle(String style) {
  if (style == 'serif') return 'Noto Serif CJK SC';
  if (style == 'mono') return 'monospace';
  return kPlayerFontFallback.first;
}

List<String> _foliaFontFamilies(
  String style,
  String? customFamily,
  List<String> extraFallbacks,
) {
  final families = <String>[];
  void add(String? family) {
    if (family == null || family.isEmpty) return;
    if (!families.contains(family)) families.add(family);
  }

  add(customFamily);
  add(_foliaFontFamilyForStyle(style));
  for (final family in kPlayerFontFallback) {
    add(family);
  }
  for (final family in extraFallbacks) {
    add(family);
  }
  return families;
}

FontWeight? _foliaFontWeight(int? weight) =>
    weight == null ? null : FontWeight(weight);

Color _withAlpha(Color color, double opacity) =>
    opacity >= 1 ? color : color.withValues(alpha: color.a * opacity);

// ---- 样式入口 / Widget -----------------------------------------------------

/// 群唱样式入口（id cappella / label 群唱 / order 110 见 entry.tsx:22-57）。
FoliaStageStyle cappellaStageStyle() => FoliaStageStyle(
      id: 'cappella',
      label: '群唱',
      builder: (context, stage) => CappellaStageWidget(stage: stage),
    );

class CappellaStageWidget extends StatefulWidget {
  const CappellaStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<CappellaStageWidget> createState() => _CappellaStageWidgetState();
}

class _CappellaStageWidgetState extends State<CappellaStageWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      // pause 冻结：playingNow() 为 false 时不推进帧（时间仍取 positionNow()）。
      if (widget.stage.playingNow() && mounted) {
        setState(() {});
      }
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  TextStyle _applyLyricsFont(TextStyle base) {
    final font = widget.stage.lyricsFont;
    final families = _foliaFontFamilies(
      font.fontStyle,
      font.customFontFamily,
      font.fallbackFamilies,
    );
    return base.copyWith(
      fontSize: base.fontSize == null ? null : base.fontSize! * font.fontScale,
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontWeight: font.fontWeight == null
          ? base.fontWeight
          : _foliaFontWeight(font.fontWeight),
      color: base.color == null
          ? null
          : _withAlpha(base.color!, font.lyricsOpacity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.stage;
    final positionMs = stage.positionNow().inMilliseconds;
    final theme = stage.theme;
    final t = stage.bGroupTunings;
    final tuning = CappellaTuning(
      showEmoMessages: t.b('cappella', 'showEmoMessages', true),
      animationIntensity: t.s('cappella', 'animationIntensity', 'normal'),
    );
    final config = getCappellaIntensityConfig(tuning.animationIntensity);
    final motion = config.motion;

    final messages = buildCappellaMessages(
      lines: stage.lyrics.lines,
      titleText: stage.songId,
      config: config,
      tuning: tuning,
      emoPool: kCappellaEmoAssets, // 真实表情资源；缺资源时 _emoImage 回退到字符
    );

    // 两条 motion 信号用 AudioBands 近似包络（无真分轨）：
    // voicePop ← vocals / vocalBody；bubbleSway ← energy（entry.tsx:25-38 的近似）。
    double voicePop = 0;
    double bubbleSway = 0;
    final source = stage.envelopeSource;
    if (source != null) {
      final env = source.sampleAt(stage.positionNow());
      voicePop = env.vocals * 0.7 + env.vocalBody * 0.3;
      bubbleSway = env.energy;
    }
    final sway = (bubbleSway - 0.5) * 3.0; // 轻微左右摇摆（px）

    final activeIndex = stage.lyrics.activeIndex(stage.positionNow());
    final visible = cappellaVisibleMessages(messages, activeIndex);

    final rows = <Widget>[];
    for (final message in visible) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: _messageRow(
            message,
            positionMs,
            theme,
            motion,
            voicePop,
            sway,
          ),
        ),
      );
    }

    return SizedBox.expand(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
          reverse: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
  }

  Widget _messageRow(
    CappellaMessage message,
    int positionMs,
    FoliaTheme theme,
    CappellaMotionConfig motion,
    double voicePop,
    double sway,
  ) {
    final isRight = message.side == 'right';
    final active = message.kind == CappellaMessageKind.lyric &&
        positionMs >= message.startMs &&
        positionMs <= message.endMs;
    final passed = message.isTimed &&
        message.kind == CappellaMessageKind.lyric &&
        positionMs > message.endMs;

    // 逐字进度：文本用真实 reveal；气泡宽度用 lookahead（提前 0.2s 扩展）。
    final chars = cappellaSplitGraphemes(message.text);
    List<int> revealTimes = const <int>[];
    List<int> fadeMs = const <int>[];
    var visibleCount = chars.length;
    var bubbleCount = chars.length;
    var readyMs = message.endMs;
    if (message.kind == CappellaMessageKind.lyric && chars.isNotEmpty) {
      revealTimes = buildCappellaRevealTimes(message);
      fadeMs = buildCappellaFadeDurationsMs(message, chars);
      visibleCount = cappellaCharacterCountAtTime(revealTimes, positionMs);
      bubbleCount = cappellaCharacterCountAtTime(
        cappellaBubbleTargetTimes(revealTimes),
        positionMs,
      );
      readyMs = cappellaTimestampReadyMs(message, revealTimes, fadeMs);
    }

    final colors = cappellaBubbleColors(
      theme: theme,
      side: message.side,
      avatarIndex: message.avatarIndex,
    );

    final scale = active
        ? motion.activeScale * (1 + voicePop * 0.02)
        : passed
            ? motion.passedScale
            : 1.0;
    final opacity = passed ? motion.passedOpacity : 1.0;
    final padX = active ? motion.activePaddingX : motion.inactivePaddingX;
    final padY = active ? motion.activePaddingY : motion.inactivePaddingY;
    final minHeight = active ? motion.activeMinHeight : motion.inactiveMinHeight;
    final fontMul = active
        ? motion.activeFontMultiplier
        : motion.inactiveFontMultiplier;

    final bubble = Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(isRight ? sway : -sway, 0),
        child: Transform.scale(
          scale: scale,
          alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            key: ValueKey<String>('cappella-bubble-${message.id}'),
            constraints: BoxConstraints(minHeight: minHeight),
            padding: EdgeInsets.symmetric(horizontal: padX, vertical: padY),
            decoration: BoxDecoration(
              color: colors.fill.withValues(
                alpha: colors.fill.a * (isRight ? motion.glowRightAlpha + 0.6 : 1.0),
              ),
              border: Border.all(color: colors.border, width: 1),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isRight
                    ? const Radius.circular(16)
                    : const Radius.circular(4),
                bottomRight: isRight
                    ? const Radius.circular(4)
                    : const Radius.circular(16),
              ),
              boxShadow: active
                    ? <BoxShadow>[
                        BoxShadow(
                          color: theme.accent.withValues(
                            alpha: theme.accent.a * motion.activeShadowAlpha,
                          ),
                          blurRadius: 18,
                          spreadRadius: motion.glowOpacity * 4,
                        ),
                      ]
                    : const <BoxShadow>[],
            ),
            child: message.kind == CappellaMessageKind.emo
                ? _emoImage(message, motion, active)
                : _revealText(
                    message,
                    chars,
                    visibleCount,
                    bubbleCount,
                    revealTimes,
                    fadeMs,
                    positionMs,
                    readyMs,
                    fontMul,
                    colors.text,
                  ),
          ),
        ),
      ),
    );

    final avatar = _avatar(message, theme, motion, active);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment:
          isRight ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: isRight
          ? <Widget>[
              Flexible(child: bubble),
              const SizedBox(width: 8),
              avatar,
            ]
          : <Widget>[
              avatar,
              const SizedBox(width: 8),
              Flexible(child: bubble),
            ],
    );
  }

  /// 逐字淡入的富文本：已 reveal 的每个字独立 alpha = (now - reveal)/fade。
  Widget _revealText(
    CappellaMessage message,
    List<String> chars,
    int visibleCount,
    int bubbleCount,
    List<int> revealTimes,
    List<int> fadeMs,
    int positionMs,
    int readyMs,
    double fontMul,
    Color textColor,
  ) {
    final base = TextStyle(
      fontSize: 18 * fontMul,
      fontWeight: FontWeight.w500,
      color: textColor,
      height: 1.45, // lineHeight = fontSize * 1.45（cappellaMessageLayout.ts:24）
    );

    if (message.kind == CappellaMessageKind.title) {
      // 标题气泡整行显示，不参与逐字 reveal。
      final styled = _applyLyricsFont(base);
      return Text(
        message.text,
        key: const ValueKey<String>('cappella-title-text'),
        style: styled,
      );
    }

    final spans = <TextSpan>[];
    final count = math.min(visibleCount, chars.length);
    for (var i = 0; i < count; i++) {
      final reveal = i < revealTimes.length ? revealTimes[i] : message.startMs;
      final fade = i < fadeMs.length ? fadeMs[i] : kCappellaDefaultFadeMs;
      final progress = (positionMs - reveal) / math.max(1, fade);
      final alpha = progress.clamp(0.0, 1.0);
      spans.add(
        TextSpan(
          text: chars[i],
          style: _applyLyricsFont(
            base.copyWith(
              color: textColor.withValues(alpha: textColor.a * alpha),
            ),
          ),
        ),
      );
    }

    // 时间戳：最后字淡入完成后出现（cappellaReveal.ts:152-168）。
    final children = <InlineSpan>[...spans];
    if (positionMs >= readyMs && message.endMs > 0) {
      children.add(
        TextSpan(
          text: '  ${_formatTimestamp(message.endMs)}',
          style: _applyLyricsFont(
            base.copyWith(
              fontSize: 12,
              color: textColor.withValues(alpha: textColor.a * 0.6),
            ),
          ),
        ),
      );
    }

    // bubbleCount 驱动最小宽度：气泡宽度在字符出现前 0.2s 已扩展，避免
    // 临界换行时字符短暂掉到下一行（cappellaConstants.ts:17-19）。
    // 用 CJK 单字≈字号 的近似宽度预估；真实测量可由 TextPainter 替换。
    final minWidth =
        math.min(bubbleCount, chars.length) * (base.fontSize ?? 18) * 0.95;

    return Semantics(
      label: message.text,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: RichText(
          key: ValueKey<String>('cappella-text-${message.id}'),
          text: TextSpan(children: children),
          textAlign: isRightAligned(message) ? TextAlign.right : TextAlign.left,
        ),
      ),
    );
  }

  bool isRightAligned(CappellaMessage message) => message.side == 'right';

  Widget _avatar(
    CappellaMessage message,
    FoliaTheme theme,
    CappellaMotionConfig motion,
    bool active,
  ) {
    final color = _avatarColor(message.avatarIndex, theme);
    final label = message.kind == CappellaMessageKind.title
        ? '唱'
        : (message.avatarIndex % 2 == 0 ? '唱' : '和');
    final size = (active ? 42.0 : 36.0) *
        (1 + motion.avatarStiffness / 10000 * 0.5);
    // 真实头像：复刻蓝本 avatarImages.ts 的稳定选取；加载失败回退色圆+首字。
    final asset = message.kind == CappellaMessageKind.title
        ? cappellaAvatarAssetFor(message.avatarIndex, side: 'right')
        : cappellaAvatarAssetFor(
            message.avatarIndex,
            side: message.side == 'right' ? 'right' : 'left',
          );
    final key = ValueKey<String>('cappella-avatar-${message.id}');
    if (asset.isNotEmpty) {
      return Container(
        key: key,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: theme.background, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Center(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.42,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      key: key,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: theme.background, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// 真实表情资源：emoPool 现在传的是 assets 路径；非资源串（字符）走 Text。
  Widget _emoImage(
    CappellaMessage message,
    CappellaMotionConfig motion,
    bool active,
  ) {
    final glyph = message.emoGlyph ?? '🙂';
    final size = (active ? motion.emoActiveSize : motion.emoInactiveSize) *
        widget.stage.lyricsFont.fontScale;
    if (glyph.startsWith('assets/')) {
      return Image.asset(
        glyph,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Text('🙂', style: TextStyle(fontSize: size)),
      );
    }
    return Text(glyph, style: TextStyle(fontSize: size));
  }
}
