import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

enum RxButtonVariant { primary, outline, ghost, destructive, secondary }

enum RxButtonSize { sm, md, lg, icon }

class RxButton extends StatelessWidget {
  const RxButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.variant = RxButtonVariant.primary,
    this.size = RxButtonSize.md,
    this.disabled = false,
    this.gradient,
    this.child,
    this.bgColor,
    this.fgColor,
  });

  final VoidCallback? onPressed;
  final String? label;
  final Widget? icon;
  final RxButtonVariant variant;
  final RxButtonSize size;
  final bool disabled;
  final Gradient? gradient;
  final Widget? child;
  final Color? bgColor;
  final Color? fgColor;

  @override
  Widget build(BuildContext context) {
    final h = switch (size) {
      RxButtonSize.sm => 32.0,
      RxButtonSize.md => 36.0,
      RxButtonSize.lg => 40.0,
      RxButtonSize.icon => 36.0,
    };
    final padH = size == RxButtonSize.icon
        ? 0.0
        : (size == RxButtonSize.sm ? 12.0 : 16.0);

    Color? bg;
    Color fg = Colors.white;
    BorderSide? border;

    switch (variant) {
      case RxButtonVariant.primary:
        bg = gradient == null ? AppColors.blue600 : null;
        fg = Colors.white;
      case RxButtonVariant.outline:
        bg = Colors.transparent;
        fg = AppColors.foreground;
        border = const BorderSide(color: AppColors.border);
      case RxButtonVariant.ghost:
        bg = Colors.transparent;
        fg = AppColors.slate600;
      case RxButtonVariant.destructive:
        bg = AppColors.destructive;
        fg = Colors.white;
      case RxButtonVariant.secondary:
        bg = AppColors.muted;
        fg = AppColors.foreground;
    }

    if (bgColor != null) bg = bgColor;
    if (fgColor != null) fg = fgColor!;

    final content =
        child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              icon!,
              if (label != null) const SizedBox(width: 6),
            ],
            if (label != null)
              Text(
                label!,
                style: TextStyle(
                  fontSize: size == RxButtonSize.sm ? 12 : 14,
                  fontWeight: FontWeight.w500,
                  color: fg,
                ),
              ),
          ],
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        borderRadius: BorderRadius.circular(AppColors.radius),
        child: Ink(
          height: h,
          width: size == RxButtonSize.icon ? h : null,
          padding: EdgeInsets.symmetric(horizontal: padH),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient != null
                ? null
                : (disabled ? bg?.withValues(alpha: 0.5) : bg),
            borderRadius: BorderRadius.circular(AppColors.radius),
            border: border != null ? Border.fromBorderSide(border) : null,
          ),
          child: Center(child: content),
        ),
      ),
    );
  }
}

class RxCard extends StatelessWidget {
  const RxCard({
    super.key,
    required this.child,
    this.padding,
    this.gradient,
    this.borderColor,
    this.shadow = true,
    this.borderRadius = 12,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final Color? borderColor;
  final bool shadow;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? AppColors.card : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

class RxBadge extends StatelessWidget {
  const RxBadge({
    super.key,
    required this.label,
    this.bgColor,
    this.fgColor,
    this.outline = false,
  });

  final String label;
  final Color? bgColor;
  final Color? fgColor;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : (bgColor ?? AppColors.muted),
        borderRadius: BorderRadius.circular(999),
        border: outline ? Border.all(color: AppColors.border) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fgColor ?? AppColors.foreground,
        ),
      ),
    );
  }
}

class RxSkeleton extends StatefulWidget {
  const RxSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });
  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<RxSkeleton> createState() => _RxSkeletonState();
}

class _RxSkeletonState extends State<RxSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: Color.lerp(
            AppColors.slate100,
            AppColors.slate200,
            _ctrl.value,
          ),
        ),
      ),
    );
  }
}

class RxInput extends StatelessWidget {
  const RxInput({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
    this.prefix,
    this.suffix,
    this.contentPadding,
    this.style,
    this.fillColor,
    this.borderColor,
    this.textAlign,
    this.maxLength,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final bool enabled;
  final Widget? prefix;
  final Widget? suffix;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? style;
  final Color? fillColor;
  final Color? borderColor;
  final TextAlign? textAlign;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      enabled: enabled,
      textAlign: textAlign ?? TextAlign.start,
      maxLength: maxLength,
      onSubmitted: onSubmitted,
      style:
          style ?? const TextStyle(fontSize: 14, color: AppColors.foreground),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefix,
        suffixIcon: suffix,
        filled: true,
        fillColor: fillColor ?? AppColors.background,
        contentPadding:
            contentPadding ??
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: BorderSide(color: borderColor ?? AppColors.input),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: BorderSide(color: borderColor ?? AppColors.blue400),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppColors.radius),
          borderSide: BorderSide(color: borderColor ?? AppColors.input),
        ),
      ),
    );
  }
}

class RxSwitch extends StatelessWidget {
  const RxSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.blue600,
    );
  }
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.child,
    this.maxWidth = 1280,
    this.padding = const EdgeInsets.all(24),
  });
  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: SingleChildScrollView(
        padding: padding,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
