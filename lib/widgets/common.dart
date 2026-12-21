import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../models.dart';
import '../theme.dart';

/// White rounded container used across all screens.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final bool shadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
    this.radius = 20,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: Color(0x170B1229),
                  blurRadius: 26,
                  offset: Offset(0, 12),
                  spreadRadius: -18,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class Eyebrow extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;

  const Eyebrow(
    this.text, {
    super.key,
    this.icon,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: AppText.eyebrow.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class GradeChip extends StatelessWidget {
  final DrGrade grade;
  final String? label;

  const GradeChip(this.grade, {super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: grade.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: grade.fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label ?? grade.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: grade.fg,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  final String label;

  const InfoPill(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.page,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  final String initials;
  final int style;
  final double size;

  const PersonAvatar({
    super.key,
    required this.initials,
    required this.style,
    this.size = 40,
  });

  static const _palette = <int, List<Color>>{
    1: [Color(0xFFE6F0FF), Color(0xFF0A5FF2)],
    2: [Color(0xFFE6F6EE), Color(0xFF1F9D61)],
    3: [Color(0xFFFFF4E0), Color(0xFFB76A00)],
    4: [Color(0xFFFDECEC), Color(0xFFD93636)],
    5: [Color(0xFFF1E9FF), Color(0xFF7A4DD1)],
  };

  @override
  Widget build(BuildContext context) {
    final pair = _palette[style] ?? _palette[1]!;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: pair[0], shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          fontFamily: AppTheme.display,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.31,
          color: pair[1],
        ),
      ),
    );
  }
}

/// Gives any button a small press-down scale for tap feedback.
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;

  const PressScale({super.key, required this.child, this.scale = 0.96});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.deferToChild,
      onPointerDown: (_) => _setDown(true),
      onPointerUp: (_) => _setDown(false),
      onPointerCancel: (_) => _setDown(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

enum AppButtonKind { primary, ghost, soft }

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final bool expand;
  final bool loading;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.kind = AppButtonKind.primary,
    this.expand = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    Color? border;
    switch (kind) {
      case AppButtonKind.primary:
        bg = AppColors.primary;
        fg = Colors.white;
        break;
      case AppButtonKind.ghost:
        bg = AppColors.surface;
        fg = AppColors.ink;
        border = AppColors.borderStrong;
        break;
      case AppButtonKind.soft:
        bg = AppColors.primarySoft;
        fg = AppColors.primaryDeep;
        break;
    }

    final disabled = onPressed == null || loading;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18, color: fg),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ],
    );

    return PressScale(
      child: Opacity(
        opacity: loading ? 0.85 : 1,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: disabled ? null : onPressed,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: border == null
                    ? null
                    : Border.all(color: border, width: 1.5),
                boxShadow: kind == AppButtonKind.primary && !disabled
                    ? const [
                        BoxShadow(
                          color: Color(0x500A5FF2),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                          spreadRadius: -12,
                        ),
                      ]
                    : null,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.sectionTitle)),
          ?trailing,
        ],
      ),
    );
  }
}

class LinkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final Color? color;

  const LinkButton(
    this.label, {
    super.key,
    this.onPressed,
    this.trailingIcon = AppIcons.caretRight,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return PressScale(
      scale: 0.94,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: c,
                ),
              ),
              if (trailingIcon != null) Icon(trailingIcon, size: 17, color: c),
            ],
          ),
        ),
      ),
    );
  }
}

class CardHead extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const CardHead({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

void showAppToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: AppColors.navy,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      duration: const Duration(milliseconds: 2400),
    ),
  );
}
