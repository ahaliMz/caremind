import 'package:flutter/material.dart';
import '../theme.dart';

enum AppButtonType {
  primary,
  danger,
  warning,
  secondary,
  outline,
  success,
}

/// AppButton is a responsive, auto-sizing button widget.
/// It eliminates fixed-height clipping and handles narrow screens gracefully
/// with built-in ellipsis and flexible width.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Widget? trailingIcon;
  final AppButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final double minHeight;
  final double borderRadius;
  final double? fontSize;
  final int maxLines;
  final TextOverflow overflow;
  final double elevation;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.minHeight = 48.0,
    this.borderRadius = 14.0,
    this.fontSize,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.elevation = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide borderSide = BorderSide.none;

    switch (type) {
      case AppButtonType.primary:
        bg = backgroundColor ?? AppTheme.primary;
        fg = foregroundColor ?? Colors.white;
        break;
      case AppButtonType.danger:
        bg = backgroundColor ?? AppTheme.dangerSOS;
        fg = foregroundColor ?? Colors.white;
        break;
      case AppButtonType.warning:
        bg = backgroundColor ?? const Color(0xFFD97706);
        fg = foregroundColor ?? Colors.white;
        break;
      case AppButtonType.success:
        bg = backgroundColor ?? const Color(0xFF059669);
        fg = foregroundColor ?? Colors.white;
        break;
      case AppButtonType.secondary:
        bg = backgroundColor ?? const Color(0xFFF1F5F9);
        fg = foregroundColor ?? const Color(0xFF334155);
        break;
      case AppButtonType.outline:
        bg = backgroundColor ?? Colors.transparent;
        fg = foregroundColor ?? AppTheme.primary;
        borderSide = BorderSide(color: borderColor ?? AppTheme.primary, width: 1.5);
        break;
    }

    final effectivePadding = padding ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12);

    final buttonContent = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        else ...[
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: maxLines,
              overflow: overflow,
              softWrap: true,
              style: TextStyle(
                fontSize: fontSize ?? 15.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            trailingIcon!,
          ],
        ],
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight,
        minWidth: isFullWidth ? double.infinity : 0.0,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.6),
          disabledForegroundColor: fg.withValues(alpha: 0.8),
          elevation: elevation,
          shadowColor: bg.withValues(alpha: 0.3),
          padding: effectivePadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: borderSide,
          ),
        ),
        child: buttonContent,
      ),
    );
  }
}
