import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// The measured source tile retained by Prism UI's OpenContainer zoom route.
class SettingsContainerOrigin {
  const SettingsContainerOrigin(this.createRoute);

  final prism.OpenContainerRouteFactory<void> createRoute;
}

/// GoRouter keeps page identity; Prism UI owns the tile-to-page zoom motion.
class SettingsRoutePage extends Page<void> {
  const SettingsRoutePage({
    super.key,
    required this.child,
    this.isRoot = false,
    this.origin,
  });
  final Widget child;
  final bool isRoot;
  final SettingsContainerOrigin? origin;

  @override
  Route<void> createRoute(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return _NoAnimationRoute(settings: this, child: child);
    }
    return isRoot
        ? prism.HomeRoute<void>(settings: this, builder: (_) => child)
        : origin != null
        ? origin!.createRoute(this, (_) => child)
        : prism.CardPageRoute<void>(settings: this, builder: (_) => child);
  }
}

/// Instant route for devices where Prism's snapshot/shader transitions are unsafe.
class _NoAnimationRoute extends PageRoute<void> {
  _NoAnimationRoute({
    required super.settings,
    required Widget child,
  }) : _child = child;

  final Widget _child;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: _child,
    );
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return child;
  }
}
