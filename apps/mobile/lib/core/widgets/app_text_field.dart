import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';

/// A labelled text input in the app's style (CLAUDE.md 8). Styling comes from
/// the theme's input decoration; the field grows with the text size.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.maxLength,
    this.inputFormatters,
    this.onSubmitted,
    this.obscureText = false,
    this.suffix,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
    this.hintMaxLines = 2,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final Widget? suffix;
  final bool enabled;

  /// For longer text (a memory, a note): the field grows between these.
  final int? minLines;
  final int? maxLines;
  final int hintMaxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      onSubmitted: onSubmitted,
      minLines: minLines,
      maxLines: obscureText ? 1 : maxLines,
      decoration: InputDecoration(
        // A long label wraps instead of being cut off at large text sizes.
        label: Text(label, maxLines: 2),
        hintText: hint,
        hintMaxLines: hintMaxLines,
        counterText: '',
        prefixIcon: icon == null ? null : Icon(icon, size: AppSizes.iconSm),
        suffixIcon: suffix,
      ),
    );
  }
}

/// A password input with a show / hide button.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.onSubmitted,
    this.obscured,
    this.onObscuredChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputAction textInputAction;
  final Iterable<String> autofillHints;
  final ValueChanged<String>? onSubmitted;

  /// Set together with [onObscuredChanged] when two fields share one toggle
  /// (a new password and its confirmation).
  final bool? obscured;
  final ValueChanged<bool>? onObscuredChanged;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;

  bool get _isObscured => widget.obscured ?? _obscured;

  void _toggle() {
    final next = !_isObscured;
    if (widget.onObscuredChanged != null) {
      widget.onObscuredChanged?.call(next);
    } else {
      setState(() => _obscured = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      hint: widget.hint,
      icon: widget.icon,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onSubmitted: widget.onSubmitted,
      obscureText: _isObscured,
      suffix: IconButton(
        tooltip: _isObscured ? l10n.authShowPassword : l10n.authHidePassword,
        icon: Icon(
          _isObscured
              ? Iconsax.eye_slash
              : Iconsax.eye,
          size: AppSizes.iconSm,
        ),
        onPressed: _toggle,
      ),
    );
  }
}
