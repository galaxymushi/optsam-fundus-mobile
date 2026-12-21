import 'package:material_ui/material_ui.dart';

/// Page route where the new screen fades and scales in, while the screen
/// behind it scales down and fades — a soft backdrop effect.
class BackdropScaleRoute<T> extends PageRouteBuilder<T> {
  BackdropScaleRoute({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final inCurve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final outCurve = CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final slideIn = Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(inCurve);
          return AnimatedBuilder(
            animation: Listenable.merge([inCurve, outCurve]),
            child: child,
            builder: (context, child) {
              final back = outCurve.value;
              return Opacity(
                opacity: (inCurve.value * (1 - 0.5 * back)).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 22 * (1 - inCurve.value)),
                  child: Transform.scale(
                    scale: (0.95 + 0.05 * inCurve.value) * (1 - 0.07 * back),
                    child: FractionalTranslation(
                      translation: slideIn.value,
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
}

/// Fades, lifts and slightly scales its child in once, with an optional delay
/// so siblings can enter one after another.
class Entrance extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final double offsetY;
  final bool scale;

  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 18,
    this.scale = true,
  });

  @override
  Widget build(BuildContext context) {
    const total = 620;
    final d = delay.inMilliseconds.clamp(0, 500);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total + d),
      curve: Interval(d / (total + d), 1, curve: Curves.easeOutCubic),
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, offsetY * (1 - v)),
          child: Transform.scale(
            scale: scale ? 0.975 + 0.025 * v : 1,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Smooth scale + fade dialog used for clinic profile and privacy.
Future<T?> showScaleFadeDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0x8C0B1229),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, _) => Builder(builder: builder),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}
