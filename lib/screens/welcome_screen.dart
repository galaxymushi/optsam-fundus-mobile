import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';
import '../main.dart';

/// First screen the user sees. On launch the welcome screen is revealed
/// by a circle that grows out of the official logo.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    _reveal.forward();
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  void _enterApp(BuildContext context) {
    Navigator.of(context).pushReplacement(
      BackdropScaleRoute<void>(builder: (_) => const AuthGate()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) =>
          _WelcomeContent(onGetStarted: () => _enterApp(context)),
    );

    return Scaffold(
      backgroundColor: AppColors.page,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          // The circle starts at the logo in the middle of the launch veil.
          final center = Offset(size.width / 2, size.height / 2);
          final maxRadius = [
            Offset.zero,
            Offset(size.width, 0),
            Offset(0, size.height),
            Offset(size.width, size.height),
          ].map((corner) => (corner - center).distance).reduce(math.max);

          return AnimatedBuilder(
            animation: _reveal,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_reveal.value);
              if (_reveal.isCompleted) return content;
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Launch veil with the official logo, sits under the reveal.
                  _LaunchVeil(opacity: 1 - t),
                  ClipPath(
                    clipper: _CircleRevealClipper(
                      center: center,
                      radius: maxRadius * t,
                    ),
                    child: Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.96 + 0.04 * t,
                        child: content,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Branded backdrop shown for the first frame: gradient and centred logo.
class _LaunchVeil extends StatelessWidget {
  final double opacity;

  const _LaunchVeil({required this.opacity});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE9F1FF), AppColors.page, Color(0xFFFFFFFF)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Center(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: 0.92 + 0.08 * opacity.clamp(0.0, 1.0),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x240A5FF2),
                    blurRadius: 40,
                    offset: Offset(0, 18),
                    spreadRadius: -18,
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/optsam_logo.png',
                height: 84,
                fit: BoxFit.contain,
                semanticLabel: 'Optsam Fundus',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleRevealClipper extends CustomClipper<Path> {
  final Offset center;
  final double radius;

  const _CircleRevealClipper({required this.center, required this.radius});

  @override
  Path getClip(Size size) {
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _CircleRevealClipper oldClipper) {
    return oldClipper.radius != radius || oldClipper.center != center;
  }
}

class _WelcomeContent extends StatelessWidget {
  final VoidCallback onGetStarted;

  const _WelcomeContent({required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE9F1FF), AppColors.page, Color(0xFFFFFFFF)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 150,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Spacer(flex: 2),
                            // Official logo in a clean white tile.
                            Entrance(
                              scale: false,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 26,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x240A5FF2),
                                      blurRadius: 40,
                                      offset: Offset(0, 18),
                                      spreadRadius: -18,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/optsam_logo.png',
                                  height: 84,
                                  fit: BoxFit.contain,
                                  semanticLabel: 'Optsam Fundus',
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            Entrance(
                              delay: const Duration(milliseconds: 90),
                              child: Eyebrow(
                                t('Eye screening companion'),
                                icon: AppIcons.eye,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Entrance(
                              delay: const Duration(milliseconds: 150),
                              child: Text(
                                t('Welcome to\nOptsam Fundus'),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(fontSize: 31, height: 1.12),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Entrance(
                              delay: const Duration(milliseconds: 210),
                              child: Text(
                                t(
                                  'Screen, grade and refer retinal images with confidence. Built for clinics in the field.',
                                ),
                                textAlign: TextAlign.center,
                                style: AppText.screenSub,
                              ),
                            ),
                            const SizedBox(height: 28),
                            Entrance(
                              delay: const Duration(milliseconds: 260),
                              child: _Feature(
                                icon: AppIcons.crosshair,
                                title: t('Guided screening'),
                                text: t(
                                  'Capture or load a fundus image with a clear quality check.',
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Entrance(
                              delay: const Duration(milliseconds: 320),
                              child: _Feature(
                                icon: AppIcons.sparkle,
                                title: t('Instant grading'),
                                text: t(
                                  'See the DR grade, confidence and findings in seconds.',
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Entrance(
                              delay: const Duration(milliseconds: 380),
                              child: _Feature(
                                icon: AppIcons.users,
                                title: t('Patient records'),
                                text: t(
                                  'Keep every screening with the person it belongs to.',
                                ),
                              ),
                            ),
                            const Spacer(flex: 2),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Action stays pinned at the bottom on every screen size.
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t('Language'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  t('Choose English or Kiswahili'),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const LanguageToggle(showToast: false),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: t('Get started'),
                        icon: AppIcons.arrowRight,
                        expand: true,
                        onPressed: onGetStarted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        t('Sign in to sync your clinic records'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _Feature({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      radius: 16,
      shadow: false,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTheme.display,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
