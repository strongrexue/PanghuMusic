import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../../../core/storage/settings_store.dart';
import '../../audio_effects/widgets/effects_panel.dart';
import '../../cast/cast_session.dart';
import '../../cast/widgets/cast_device_sheet.dart';
import '../../cast/widgets/cast_status_strip.dart';
import '../../equalizer/widgets/equalizer_popup.dart';
import '../../folia/sonnet_params_drawer.dart';
import '../../shell/player_pull_scope.dart';
import '../player_controller.dart';
import '../sleep_timer_controller.dart';
import 'player_control_color.dart';
import 'player_palette.dart';
import 'player_quality_sheet.dart';
import 'player_sleep_timer_sheet.dart';
import 'track_change_switcher.dart';

/// Session-only "force landscape" switch for the player page. The top-bar
/// button flips this; the player page is what calls
/// `SystemChrome.setPreferredOrientations`, and it clears the switch when
/// the page stops being the active route, so the lock never outlives the
/// player.
class LandscapeLockController extends StateNotifier<bool> {
  LandscapeLockController() : super(false);

  void toggle() => state = !state;

  void clear() {
    if (state) state = false;
  }
}

final landscapeLockProvider =
    StateNotifierProvider<LandscapeLockController, bool>(
      (ref) => LandscapeLockController(),
    );

/// Top bar: track title/artist on the left, then the source · quality entry
/// (opens the quality sheet), the force-landscape lock, and a "more" menu
/// holding the Folia mode switch, the sleep timer, and the equalizer entry.
class TopChromeRow extends ConsumerWidget {
  const TopChromeRow({
    super.key,
    required this.onOpenEqualizer,
    this.compactPageProgress,
  });

  final VoidCallback onOpenEqualizer;

  /// Continuous compact-pager position (0 = cover page, 1 = lyrics page).
  /// While the integrated background's artwork component sits behind this
  /// row (portrait square mode, cover page), the foreground adapts to the
  /// artwork's top-strip brightness.
  final ValueListenable<double>? compactPageProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = compactPageProgress;
    if (progress == null) {
      return _buildRow(context, ref, lightForeground: false);
    }
    final squareCoverEnabled = ref.watch(
      settingsProvider.select((s) => s.squareAlbumCoverEnabled),
    );
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final topLuminance = ref
        .watch(playerArtworkTopLuminanceProvider)
        .valueOrNull;
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, page, _) => _buildRow(
        context,
        ref,
        lightForeground: artworkChromeLightForeground(
          squareCoverEnabled: squareCoverEnabled,
          portrait: isPortrait,
          topLuminance: topLuminance,
          pagerPage: page,
        ),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    WidgetRef ref, {
    required bool lightForeground,
  }) {
    final trackMetadata = ref.watch(
      playerControllerProvider.select(
        (s) =>
            (id: s.track?.id, title: s.track?.title, artist: s.track?.artist),
      ),
    );
    final landscapeLocked = ref.watch(landscapeLockProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlayerPullHandle(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 12, 4),
            child: Row(
          children: [
            Expanded(
              child: ClipRect(
                child: TrackChangeSwitcher(
                  transitionKey:
                      'top-title:${trackMetadata.id ?? 'loading'}:'
                      '${trackMetadata.title ?? ''}:'
                      '${trackMetadata.artist ?? ''}',
                  alignment: Alignment.centerLeft,
                  incomingOffset: const Offset(1, 0),
                  fade: false,
                  child:
                      trackMetadata.title != null &&
                          trackMetadata.title!.trim().isNotEmpty
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              key: const ValueKey('player-header-title'),
                              trackMetadata.title!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: lightForeground
                                    ? Colors.white
                                    : playerInk(context),
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              key: const ValueKey('player-header-artist'),
                              trackMetadata.artist?.trim().isNotEmpty == true
                                  ? trackMetadata.artist!.trim()
                                  : '未知歌手',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: lightForeground
                                    ? Colors.white70
                                    : playerMuted(
                                        context,
                                      ).withValues(alpha: 0.78),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 1.05,
                              ),
                            ),
                          ],
                        )
                      : const SizedBox(height: 36),
                ),
              ),
            ),
            const SizedBox(width: 4),
            // Capped so a long source/quality label ellipsizes instead of
            // squeezing the title on narrow phones.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 84),
              child: _QualityEntry(
                lightForeground: lightForeground,
              ),
            ),
            const SizedBox(width: 4),
            _LandscapeLockButton(
              locked: landscapeLocked,
              lightForeground: lightForeground,
              onPressed: () =>
                  ref.read(landscapeLockProvider.notifier).toggle(),
            ),
            const SizedBox(width: 4),
            _ChromeIconButton(
              icon: Icons.tune_rounded,
              tooltip: '音效',
              lightForeground: lightForeground,
              onPressed: () => EffectsPanel.show<void>(
                context,
                onOpenEqualizer: onOpenEqualizer,
              ),
            ),
            const SizedBox(width: 4),
            _MoreMenuButton(
              lightForeground: lightForeground,
              onOpenEqualizer: onOpenEqualizer,
            ),
            ],
          ),
        ),
        ),
        const CastStatusStrip(),
      ],
    );
  }
}

/// Shows the source · quality label (e.g. `QQ 320K`) next to the title as one
/// tappable entry that opens the playback quality popup anchored to it. Local
/// tracks and tracks with a single quality have nothing to switch to, so the
/// label is shown dimmed and inert.
class _QualityEntry extends ConsumerWidget {
  const _QualityEntry({
    this.lightForeground = false,
  });

  final bool lightForeground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      playerControllerProvider.select(
        (s) => (track: s.track, loading: s.loading),
      ),
    );
    final track = state.track;
    final enabled =
        track != null &&
        !track.isLocal &&
        !state.loading &&
        availablePlaybackQualityOptions(track).length > 1;
    final label = track == null
        ? ''
        : '${track.sourceLabel} ${playerQualityShortLabel(track)}';
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Text(
        key: const ValueKey('player-quality-entry-label'),
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: lightForeground
              ? (enabled ? Colors.white : Colors.white.withValues(alpha: 0.45))
              : (enabled
                    ? playerAccent(context)
                    : playerMuted(context).withValues(alpha: 0.45)),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
    );
    Widget target(VoidCallback? onTap) => Semantics(
      key: const ValueKey('player-quality-entry'),
      button: true,
      enabled: enabled,
      label: label.isEmpty ? null : '音源与音质 $label',
      child: prism.PressRegion(
        onTap: onTap,
        shape: prism.AppShape.all(prism.AppCorner.sm),
        child: content,
      ),
    );
    if (track == null) return target(null);
    return prism.PopupAnchor(
      targetBuilder: (open) => target(enabled ? open : null),
      popupBuilder: (_) => PlaybackQualityPopup(track: track),
    );
  }
}

/// Toggles the force-landscape lock. The glyph shows the current state:
/// an open padlock with a circular arrow while unlocked, a closed padlock
/// with a circular arrow while locked. While locked the glyph takes the
/// theme accent color; the round background stays the plain button color.
class _LandscapeLockButton extends StatelessWidget {
  const _LandscapeLockButton({
    required this.locked,
    required this.onPressed,
    this.lightForeground = false,
  });

  final bool locked;
  final VoidCallback onPressed;
  final bool lightForeground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: locked ? '返回竖屏' : '强制横屏',
      button: true,
      child: _ChromeIconButton(
        key: const ValueKey('player-landscape-lock-button'),
        onPressed: onPressed,
        lightForeground: lightForeground,
        accentIcon: locked,
        iconBuilder: (color) => CustomPaint(
          size: const Size.square(20),
          painter: _OrientationLockGlyphPainter(color, landscape: locked),
        ),
      ),
    );
  }
}

/// Orientation-lock glyphs, converted verbatim from the two SVGs the user
/// picked: `lock-rotation-20.svg` (open lock, unlocked) and
/// `portrait-orientation-lock-20.svg` (closed lock, locked). The two states
/// keep their own arrowheads by design — the open lock's arrow sits at the
/// right pointing down, the closed lock's at the top-right pointing
/// up-right. Drawn in the SVG viewBox (0 0 20 20) with even-odd fill.
class _OrientationLockGlyphPainter extends CustomPainter {
  const _OrientationLockGlyphPainter(this.color, {required this.landscape});

  final Color color;
  final bool landscape;

  static final Path _openPath = _buildGlyphPath(_orientationLockOpenPoints);
  static final Path _closedPath = _buildGlyphPath(
    _orientationLockClosedPoints,
  );

  static Path _buildGlyphPath(List<List<double>> subpaths) {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final points in subpaths) {
      path.moveTo(points[0], points[1]);
      for (var i = 2; i < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
      path.close();
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 20);
    canvas.drawPath(
      landscape ? _closedPath : _openPath,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _OrientationLockGlyphPainter oldDelegate) =>
      color != oldDelegate.color || landscape != oldDelegate.landscape;
}

// dart format off
// Point tables for the glyphs above, generated from the two SVGs. Each
// inner list is one subpath, flattened as x0, y0, x1, y1, ... Do not edit
// by hand.
const _orientationLockOpenPoints = <List<double>>[
  <double>[8.8, 2.0, 11.2, 2.0, 11.2, 2.2, 12.2, 2.2, 12.2, 2.4, 12.8, 2.4, 12.8, 2.6, 13.2, 2.6, 13.2, 2.8, 13.6, 2.8, 13.6, 3.0, 14.0, 3.0, 14.0, 3.2, 14.4, 3.2, 14.4, 3.4, 14.6, 3.4, 14.6, 3.6, 15.0, 3.6, 15.0, 3.8, 15.2, 3.8, 15.2, 4.0, 15.4, 4.0, 15.4, 4.2, 15.6, 4.2, 15.6, 4.4, 15.8, 4.4, 15.8, 4.6, 16.0, 4.6, 16.0, 4.8, 16.2, 4.8, 16.2, 5.0, 16.4, 5.0, 16.4, 5.4, 16.6, 5.4, 16.6, 5.6, 16.8, 5.6, 16.8, 6.0, 17.0, 6.0, 17.0, 6.4, 17.2, 6.4, 17.2, 6.8, 17.4, 6.8, 17.4, 7.2, 17.6, 7.2, 17.6, 7.8, 17.8, 7.8, 17.8, 8.8, 18.0, 8.8, 18.0, 9.4, 19.8, 9.4, 19.8, 9.8, 19.6, 9.8, 19.6, 10.0, 19.4, 10.0, 19.4, 10.4, 19.2, 10.4, 19.2, 10.6, 19.0, 10.6, 19.0, 11.0, 18.8, 11.0, 18.8, 11.2, 18.6, 11.2, 18.6, 11.6, 18.4, 11.6, 18.4, 11.8, 18.2, 11.8, 18.2, 12.2, 18.0, 12.2, 18.0, 12.4, 17.8, 12.4, 17.8, 12.8, 17.6, 12.8, 17.6, 13.0, 17.4, 13.0, 17.4, 13.2, 17.2, 13.2, 17.2, 13.0, 17.0, 13.0, 17.0, 12.6, 16.8, 12.6, 16.8, 12.4, 16.6, 12.4, 16.6, 12.0, 16.4, 12.0, 16.4, 11.8, 16.2, 11.8, 16.2, 11.4, 16.0, 11.4, 16.0, 11.2, 15.8, 11.2, 15.8, 10.8, 15.6, 10.8, 15.6, 10.6, 15.4, 10.6, 15.4, 10.2, 15.2, 10.2, 15.2, 10.0, 15.0, 10.0, 15.0, 9.6, 14.8, 9.6, 14.8, 9.4, 16.6, 9.4, 16.6, 8.6, 16.4, 8.6, 16.4, 7.8, 16.2, 7.8, 16.2, 7.4, 16.0, 7.4, 16.0, 6.8, 15.8, 6.8, 15.8, 6.6, 15.6, 6.6, 15.6, 6.2, 15.4, 6.2, 15.4, 6.0, 15.2, 6.0, 15.2, 5.8, 15.0, 5.8, 15.0, 5.4, 14.8, 5.4, 14.8, 5.2, 14.6, 5.2, 14.6, 5.0, 14.2, 5.0, 14.2, 4.8, 14.0, 4.8, 14.0, 4.6, 13.8, 4.6, 13.8, 4.4, 13.4, 4.4, 13.4, 4.2, 13.2, 4.2, 13.2, 4.0, 12.6, 4.0, 12.6, 3.8, 12.2, 3.8, 12.2, 3.6, 11.4, 3.6, 11.4, 3.4, 8.6, 3.4, 8.6, 3.6, 7.8, 3.6, 7.8, 3.8, 7.4, 3.8, 7.4, 4.0, 6.8, 4.0, 6.8, 4.2, 6.6, 4.2, 6.6, 4.4, 6.2, 4.4, 6.2, 4.6, 6.0, 4.6, 6.0, 4.8, 5.8, 4.8, 5.8, 5.0, 5.4, 5.0, 5.4, 5.2, 5.2, 5.2, 5.2, 5.4, 5.0, 5.4, 5.0, 5.8, 4.8, 5.8, 4.8, 6.0, 4.6, 6.0, 4.6, 6.2, 4.4, 6.2, 4.4, 6.6, 4.2, 6.6, 4.2, 6.8, 4.0, 6.8, 4.0, 7.4, 3.8, 7.4, 3.8, 7.8, 3.6, 7.8, 3.6, 8.6, 3.4, 8.6, 3.4, 11.4, 3.6, 11.4, 3.6, 12.2, 3.8, 12.2, 3.8, 12.6, 4.0, 12.6, 4.0, 13.2, 4.2, 13.2, 4.2, 13.4, 4.4, 13.4, 4.4, 13.8, 4.6, 13.8, 4.6, 14.0, 4.8, 14.0, 4.8, 14.2, 5.0, 14.2, 5.0, 14.6, 5.2, 14.6, 5.2, 14.8, 5.4, 14.8, 5.4, 15.0, 5.8, 15.0, 5.8, 15.2, 6.0, 15.2, 6.0, 15.4, 6.2, 15.4, 6.2, 15.6, 6.6, 15.6, 6.6, 15.8, 6.8, 15.8, 6.8, 16.0, 7.4, 16.0, 7.4, 16.2, 7.8, 16.2, 7.8, 16.4, 8.6, 16.4, 8.6, 16.6, 11.4, 16.6, 11.4, 16.4, 12.2, 16.4, 12.2, 16.2, 12.6, 16.2, 12.6, 16.0, 13.0, 16.0, 13.0, 15.8, 13.4, 15.8, 13.4, 15.6, 13.8, 15.6, 13.8, 15.4, 14.0, 15.4, 14.0, 15.2, 14.2, 15.2, 14.2, 15.0, 15.2, 15.0, 15.2, 15.2, 15.4, 15.2, 15.4, 16.0, 15.2, 16.0, 15.2, 16.2, 15.0, 16.2, 15.0, 16.4, 14.6, 16.4, 14.6, 16.6, 14.4, 16.6, 14.4, 16.8, 14.0, 16.8, 14.0, 17.0, 13.6, 17.0, 13.6, 17.2, 13.2, 17.2, 13.2, 17.4, 12.8, 17.4, 12.8, 17.6, 12.2, 17.6, 12.2, 17.8, 11.2, 17.8, 11.2, 18.0, 8.8, 18.0, 8.8, 17.8, 7.8, 17.8, 7.8, 17.6, 7.2, 17.6, 7.2, 17.4, 6.8, 17.4, 6.8, 17.2, 6.4, 17.2, 6.4, 17.0, 6.0, 17.0, 6.0, 16.8, 5.6, 16.8, 5.6, 16.6, 5.4, 16.6, 5.4, 16.4, 5.0, 16.4, 5.0, 16.2, 4.8, 16.2, 4.8, 16.0, 4.6, 16.0, 4.6, 15.8, 4.4, 15.8, 4.4, 15.6, 4.2, 15.6, 4.2, 15.4, 4.0, 15.4, 4.0, 15.2, 3.8, 15.2, 3.8, 15.0, 3.6, 15.0, 3.6, 14.6, 3.4, 14.6, 3.4, 14.4, 3.2, 14.4, 3.2, 14.0, 3.0, 14.0, 3.0, 13.6, 2.8, 13.6, 2.8, 13.2, 2.6, 13.2, 2.6, 12.8, 2.4, 12.8, 2.4, 12.2, 2.2, 12.2, 2.2, 11.2, 2.0, 11.2, 2.0, 8.8, 2.2, 8.8, 2.2, 7.8, 2.4, 7.8, 2.4, 7.2, 2.6, 7.2, 2.6, 6.8, 2.8, 6.8, 2.8, 6.4, 3.0, 6.4, 3.0, 6.0, 3.2, 6.0, 3.2, 5.6, 3.4, 5.6, 3.4, 5.4, 3.6, 5.4, 3.6, 5.0, 3.8, 5.0, 3.8, 4.8, 4.0, 4.8, 4.0, 4.6, 4.2, 4.6, 4.2, 4.4, 4.4, 4.4, 4.4, 4.2, 4.6, 4.2, 4.6, 4.0, 4.8, 4.0, 4.8, 3.8, 5.0, 3.8, 5.0, 3.6, 5.4, 3.6, 5.4, 3.4, 5.6, 3.4, 5.6, 3.2, 6.0, 3.2, 6.0, 3.0, 6.4, 3.0, 6.4, 2.8, 6.8, 2.8, 6.8, 2.6, 7.2, 2.6, 7.2, 2.4, 7.8, 2.4, 7.8, 2.2, 8.8, 2.2],
  <double>[9.2, 5.4, 11.0, 5.4, 11.0, 5.6, 11.4, 5.6, 11.4, 5.8, 11.6, 5.8, 11.6, 6.0, 11.8, 6.0, 11.8, 6.2, 12.0, 6.2, 12.0, 6.4, 12.2, 6.4, 12.2, 6.6, 12.4, 6.6, 12.4, 7.2, 12.6, 7.2, 12.6, 7.6, 12.4, 7.6, 12.4, 7.8, 12.2, 7.8, 12.2, 8.0, 11.6, 8.0, 11.6, 7.8, 11.4, 7.8, 11.4, 7.6, 11.2, 7.6, 11.2, 7.2, 11.0, 7.2, 11.0, 7.0, 10.8, 7.0, 10.8, 6.8, 10.2, 6.8, 10.2, 6.6, 9.8, 6.6, 9.8, 6.8, 9.2, 6.8, 9.2, 7.0, 9.0, 7.0, 9.0, 7.2, 8.8, 7.2, 8.8, 7.8, 8.6, 7.8, 8.6, 9.2, 8.8, 9.2, 8.8, 9.4, 13.0, 9.4, 13.0, 9.6, 13.2, 9.6, 13.2, 9.8, 13.4, 9.8, 13.4, 13.4, 13.2, 13.4, 13.2, 13.8, 13.0, 13.8, 13.0, 14.0, 7.0, 14.0, 7.0, 13.8, 6.8, 13.8, 6.8, 13.6, 6.6, 13.6, 6.6, 9.8, 6.8, 9.8, 6.8, 9.6, 7.0, 9.6, 7.0, 9.4, 7.2, 9.4, 7.2, 9.2, 7.4, 9.2, 7.4, 7.2, 7.6, 7.2, 7.6, 6.6, 7.8, 6.6, 7.8, 6.4, 8.0, 6.4, 8.0, 6.2, 8.2, 6.2, 8.2, 6.0, 8.4, 6.0, 8.4, 5.8, 8.6, 5.8, 8.6, 5.6, 9.2, 5.6],
];

const _orientationLockClosedPoints = <List<double>>[
  <double>[8.8, 2.0, 11.2, 2.0, 11.2, 2.2, 12.2, 2.2, 12.2, 2.4, 12.8, 2.4, 12.8, 2.6, 13.2, 2.6, 13.2, 2.8, 13.6, 2.8, 13.6, 3.0, 14.0, 3.0, 14.0, 3.2, 14.4, 3.2, 14.4, 3.4, 14.6, 3.4, 14.6, 3.6, 15.0, 3.6, 15.0, 3.8, 15.2, 3.8, 15.2, 4.0, 15.4, 4.0, 15.4, 4.2, 15.8, 4.2, 15.8, 4.0, 16.0, 4.0, 16.0, 3.8, 16.2, 3.8, 16.2, 3.6, 16.4, 3.6, 16.4, 3.4, 16.6, 3.4, 16.6, 6.2, 13.8, 6.2, 13.8, 6.0, 14.0, 6.0, 14.0, 5.8, 14.2, 5.8, 14.2, 5.6, 14.4, 5.6, 14.4, 5.4, 14.6, 5.4, 14.6, 5.0, 14.2, 5.0, 14.2, 4.8, 14.0, 4.8, 14.0, 4.6, 13.8, 4.6, 13.8, 4.4, 13.4, 4.4, 13.4, 4.2, 13.0, 4.2, 13.0, 4.0, 12.6, 4.0, 12.6, 3.8, 12.2, 3.8, 12.2, 3.6, 11.4, 3.6, 11.4, 3.4, 8.6, 3.4, 8.6, 3.6, 7.8, 3.6, 7.8, 3.8, 7.4, 3.8, 7.4, 4.0, 7.0, 4.0, 7.0, 4.2, 6.6, 4.2, 6.6, 4.4, 6.2, 4.4, 6.2, 4.6, 6.0, 4.6, 6.0, 4.8, 5.8, 4.8, 5.8, 5.0, 5.4, 5.0, 5.4, 5.2, 5.2, 5.2, 5.2, 5.6, 5.0, 5.6, 5.0, 5.8, 4.8, 5.8, 4.8, 6.0, 4.6, 6.0, 4.6, 6.2, 4.4, 6.2, 4.4, 6.6, 4.2, 6.6, 4.2, 7.0, 4.0, 7.0, 4.0, 7.4, 3.8, 7.4, 3.8, 7.8, 3.6, 7.8, 3.6, 8.6, 3.4, 8.6, 3.4, 11.4, 3.6, 11.4, 3.6, 12.2, 3.8, 12.2, 3.8, 12.6, 4.0, 12.6, 4.0, 13.0, 4.2, 13.0, 4.2, 13.4, 4.4, 13.4, 4.4, 13.8, 4.6, 13.8, 4.6, 14.0, 4.8, 14.0, 4.8, 14.2, 5.0, 14.2, 5.0, 14.6, 5.2, 14.6, 5.2, 14.8, 5.4, 14.8, 5.4, 15.0, 5.8, 15.0, 5.8, 15.2, 6.0, 15.2, 6.0, 15.4, 6.2, 15.4, 6.2, 15.6, 6.6, 15.6, 6.6, 15.8, 7.0, 15.8, 7.0, 16.0, 7.4, 16.0, 7.4, 16.2, 7.8, 16.2, 7.8, 16.4, 8.6, 16.4, 8.6, 16.6, 11.4, 16.6, 11.4, 16.4, 12.2, 16.4, 12.2, 16.2, 12.6, 16.2, 12.6, 16.0, 13.0, 16.0, 13.0, 15.8, 13.4, 15.8, 13.4, 15.6, 13.8, 15.6, 13.8, 15.4, 14.0, 15.4, 14.0, 15.2, 14.2, 15.2, 14.2, 15.0, 14.4, 15.0, 14.4, 14.8, 14.8, 14.8, 14.8, 14.4, 15.0, 14.4, 15.0, 14.2, 15.2, 14.2, 15.2, 14.0, 15.4, 14.0, 15.4, 13.8, 15.6, 13.8, 15.6, 13.4, 15.8, 13.4, 15.8, 13.0, 16.0, 13.0, 16.0, 12.6, 16.2, 12.6, 16.2, 12.2, 16.4, 12.2, 16.4, 11.4, 16.6, 11.4, 16.6, 8.6, 16.4, 8.6, 16.4, 7.8, 16.2, 7.8, 16.2, 7.6, 17.6, 7.6, 17.6, 7.8, 17.8, 7.8, 17.8, 8.8, 18.0, 8.8, 18.0, 11.2, 17.8, 11.2, 17.8, 12.2, 17.6, 12.2, 17.6, 12.8, 17.4, 12.8, 17.4, 13.2, 17.2, 13.2, 17.2, 13.6, 17.0, 13.6, 17.0, 14.0, 16.8, 14.0, 16.8, 14.4, 16.6, 14.4, 16.6, 14.6, 16.4, 14.6, 16.4, 15.0, 16.2, 15.0, 16.2, 15.2, 16.0, 15.2, 16.0, 15.4, 15.8, 15.4, 15.8, 15.6, 15.6, 15.6, 15.6, 15.8, 15.4, 15.8, 15.4, 16.0, 15.2, 16.0, 15.2, 16.2, 15.0, 16.2, 15.0, 16.4, 14.6, 16.4, 14.6, 16.6, 14.4, 16.6, 14.4, 16.8, 14.0, 16.8, 14.0, 17.0, 13.6, 17.0, 13.6, 17.2, 13.2, 17.2, 13.2, 17.4, 12.8, 17.4, 12.8, 17.6, 12.2, 17.6, 12.2, 17.8, 11.2, 17.8, 11.2, 18.0, 8.8, 18.0, 8.8, 17.8, 7.8, 17.8, 7.8, 17.6, 7.2, 17.6, 7.2, 17.4, 6.8, 17.4, 6.8, 17.2, 6.4, 17.2, 6.4, 17.0, 6.0, 17.0, 6.0, 16.8, 5.6, 16.8, 5.6, 16.6, 5.4, 16.6, 5.4, 16.4, 5.0, 16.4, 5.0, 16.2, 4.8, 16.2, 4.8, 16.0, 4.6, 16.0, 4.6, 15.8, 4.4, 15.8, 4.4, 15.6, 4.2, 15.6, 4.2, 15.4, 4.0, 15.4, 4.0, 15.2, 3.8, 15.2, 3.8, 15.0, 3.6, 15.0, 3.6, 14.6, 3.4, 14.6, 3.4, 14.4, 3.2, 14.4, 3.2, 14.0, 3.0, 14.0, 3.0, 13.6, 2.8, 13.6, 2.8, 13.2, 2.6, 13.2, 2.6, 12.8, 2.4, 12.8, 2.4, 12.2, 2.2, 12.2, 2.2, 11.2, 2.0, 11.2, 2.0, 8.8, 2.2, 8.8, 2.2, 7.8, 2.4, 7.8, 2.4, 7.2, 2.6, 7.2, 2.6, 6.8, 2.8, 6.8, 2.8, 6.4, 3.0, 6.4, 3.0, 6.0, 3.2, 6.0, 3.2, 5.6, 3.4, 5.6, 3.4, 5.4, 3.6, 5.4, 3.6, 5.0, 3.8, 5.0, 3.8, 4.8, 4.0, 4.8, 4.0, 4.6, 4.2, 4.6, 4.2, 4.4, 4.4, 4.4, 4.4, 4.2, 4.6, 4.2, 4.6, 4.0, 4.8, 4.0, 4.8, 3.8, 5.0, 3.8, 5.0, 3.6, 5.4, 3.6, 5.4, 3.4, 5.6, 3.4, 5.6, 3.2, 6.0, 3.2, 6.0, 3.0, 6.4, 3.0, 6.4, 2.8, 6.8, 2.8, 6.8, 2.6, 7.2, 2.6, 7.2, 2.4, 7.8, 2.4, 7.8, 2.2, 8.8, 2.2],
  <double>[9.0, 6.2, 11.0, 6.2, 11.0, 6.4, 11.4, 6.4, 11.4, 6.6, 11.6, 6.6, 11.6, 6.8, 11.8, 6.8, 11.8, 7.0, 12.0, 7.0, 12.0, 7.2, 12.2, 7.2, 12.2, 7.4, 12.4, 7.4, 12.4, 7.8, 12.6, 7.8, 12.6, 9.4, 13.0, 9.4, 13.0, 9.6, 13.2, 9.6, 13.2, 9.8, 13.4, 9.8, 13.4, 12.8, 13.2, 12.8, 13.2, 13.2, 6.8, 13.2, 6.8, 12.8, 6.6, 12.8, 6.6, 9.8, 6.8, 9.8, 6.8, 9.6, 7.0, 9.6, 7.0, 9.4, 7.4, 9.4, 7.4, 7.8, 7.6, 7.8, 7.6, 7.4, 7.8, 7.4, 7.8, 7.2, 8.0, 7.2, 8.0, 7.0, 8.2, 7.0, 8.2, 6.8, 8.4, 6.8, 8.4, 6.6, 8.6, 6.6, 8.6, 6.4, 9.0, 6.4],
  <double>[9.8, 7.4, 9.6, 7.4, 9.6, 7.6, 9.2, 7.6, 9.2, 7.8, 9.0, 7.8, 9.0, 8.0, 8.8, 8.0, 8.8, 8.4, 8.6, 8.4, 8.6, 9.4, 11.4, 9.4, 11.4, 8.4, 11.2, 8.4, 11.2, 8.0, 11.0, 8.0, 11.0, 7.8, 10.8, 7.8, 10.8, 7.6, 10.4, 7.6, 10.4, 7.4],
];
// dart format on

/// The overflow menu at the end of the top bar: the Folia mode switch, the
/// sleep timer, and the equalizer, moved out of the row so the track title
/// keeps its width. Picking an entry closes the menu and opens that entry's
/// usual panel as a popup anchored to this same button; the Folia row is a
/// switch and keeps the menu open.
class _MoreMenuButton extends StatefulWidget {
  const _MoreMenuButton({
    required this.onOpenEqualizer,
    this.lightForeground = false,
  });

  final bool lightForeground;
  final VoidCallback onOpenEqualizer;

  @override
  State<_MoreMenuButton> createState() => _MoreMenuButtonState();
}

class _MoreMenuButtonState extends State<_MoreMenuButton> {
  final _anchorKey = GlobalKey();

  /// The button's rect in navigator coordinates, resolved the same way
  /// [prism.PopupAnchor] resolves its own source rect.
  Rect? _anchorRect() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    final navigatorBox =
        Navigator.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    final origin = box.localToGlobal(Offset.zero, ancestor: navigatorBox);
    return origin & box.size;
  }

  /// Opens the DLNA device picker as a modal bottom sheet on the root
  /// navigator (the player subtree is not itself a route).
  void _openCastSheet() {
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const CastDeviceSheet(),
    );
  }

  /// Opens [builder]'s panel as an anchored popup out of this button, the
  /// same route and placement the panel's own top-bar button used before.
  void _openPanel(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.of(context).push(
      prism.AnchoredPopupRoute<void>(
        barrierLabel: prism.UiLocalizations.of(context).close,
        builder: builder,
        anchorOf: _anchorRect,
        elevated: prism.ElevatedSurfaceTheme.isIn(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return prism.PopupAnchor(
      key: _anchorKey,
      targetBuilder: (open) => _ChromeIconButton(
        key: const ValueKey('player-more-button'),
        icon: Icons.more_horiz_rounded,
        tooltip: '更多',
        onPressed: open,
        lightForeground: widget.lightForeground,
      ),
      popupBuilder: (_) => _MoreMenuItems(
        onOpenFoliaParams: () => _openPanel((_) => const SonnetParamsSheet()),
        onOpenSleepTimer: () =>
            _openPanel((_) => const PlayerSleepTimerPopup()),
        onOpenEqualizer: () => _openPanel(
          (_) => PlayerEqualizerPopup(onOpenPage: widget.onOpenEqualizer),
        ),
        onOpenCast: _openCastSheet,
      ),
    );
  }
}

/// The "more" menu's entries. Watches the sleep timer itself so a running
/// timer's remaining time stays current while the menu is open.
class _MoreMenuItems extends ConsumerWidget {
  const _MoreMenuItems({
    required this.onOpenFoliaParams,
    required this.onOpenSleepTimer,
    required this.onOpenEqualizer,
    required this.onOpenCast,
  });

  final VoidCallback onOpenFoliaParams;
  final VoidCallback onOpenSleepTimer;
  final VoidCallback onOpenEqualizer;
  final VoidCallback onOpenCast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = ref.watch(sleepTimerProvider);
    final foliaModeEnabled = ref.watch(
      settingsProvider.select((s) => s.foliaModeEnabled),
    );
    final cast = ref.watch(castControllerProvider);
    // prism's menu rows have no trailing-text slot; the connection state
    // rides in the subtitle under the label instead.
    final castStateText = switch (cast.phase) {
      CastPhase.connecting => '正在连接 ${cast.device?.friendlyName ?? ''}',
      CastPhase.casting => cast.device?.friendlyName ?? '已连接',
      CastPhase.failed => '连接失败',
      CastPhase.idle => '未连接',
    };
    final scheme = Theme.of(context).colorScheme;
    Widget leading(IconData icon) =>
        Icon(icon, size: 20, color: scheme.onSurface);
    return prism.PopupMenu(
      items: [
        prism.PopupMenuItem(
          label: 'Folia 模式',
          leading: leading(Icons.auto_awesome_rounded),
          checked: foliaModeEnabled,
          keepsOpen: true,
          onPressed: () => ref
              .read(settingsProvider.notifier)
              .setFoliaModeEnabled(!foliaModeEnabled),
        ),
        // Folia 模式下才有：和定时弹窗一样以 ⋯ 按钮为锚点弹出参数卡片。
        if (foliaModeEnabled)
          prism.PopupMenuItem(
            label: '舞台参数',
            leading: leading(Icons.tune_rounded),
            executeImmediately: true,
            onPressed: onOpenFoliaParams,
          ),
        prism.PopupMenuItem(
          label: '定时关闭',
          subtitle: remaining == null
              ? null
              : '剩余 ${formatSleepTimerRemaining(remaining)}',
          leading: leading(
            remaining == null ? Icons.timer_outlined : Icons.timer_rounded,
          ),
          executeImmediately: true,
          onPressed: onOpenSleepTimer,
        ),
        prism.PopupMenuItem(
          label: '均衡器',
          leading: leading(Icons.graphic_eq_rounded),
          executeImmediately: true,
          onPressed: onOpenEqualizer,
        ),
        prism.PopupMenuItem(
          label: '投播到设备',
          subtitle: castStateText,
          leading: leading(Icons.cast_rounded),
          executeImmediately: true,
          onPressed: onOpenCast,
        ),
      ],
    );
  }
}

class _ChromeIconButton extends StatelessWidget {
  const _ChromeIconButton({
    super.key,
    this.icon,
    this.iconBuilder,
    this.tooltip,
    required this.onPressed,
    this.lightForeground = false,
    this.accentIcon = false,
  }) : assert(icon != null || iconBuilder != null);

  final IconData? icon;

  /// Builds the glyph for buttons whose icon is not a Material glyph;
  /// receives the same foreground color [icon] would have been tinted with.
  final Widget Function(Color color)? iconBuilder;

  /// Long-press hint. Null means no tooltip is shown.
  final String? tooltip;
  final VoidCallback onPressed;
  final bool lightForeground;

  /// Tints only the glyph with the theme accent color, leaving the round
  /// background the plain button color.
  final bool accentIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = accentIcon
        ? scheme.primary
        : lightForeground
        ? Colors.white
        : playerInk(context);
    // Prism's button, not Material's: a popup can only anchor to a
    // PressSurface or PressRegion, and only the prism button is one.
    final button = prism.IconButton(
      onPressed: onPressed,
      style: prism.ButtonStyle.from(
        fixedSize: const Size.square(36),
        shape: const CircleBorder(),
        backgroundColor: Colors.white.withValues(alpha: 0.28),
      ),
      icon: iconBuilder != null
          ? iconBuilder!(iconColor)
          : Icon(icon, color: iconColor, size: 20),
    );
    final tooltip = this.tooltip;
    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}
