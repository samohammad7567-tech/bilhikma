import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../themes/app_theme.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    required this.controller,
    this.filled = false,
    this.obscureText = false,
    this.readOnly = false,
    super.key,
    this.validator,
    this.fillColour,
    this.suffixIcon,
    this.hintText,
    this.keyboardType,
    this.hintStyle,
    this.overrideValidator = false,
    this.prefixIcon,
    this.onChanged,
    this.maxLength,
    this.maxLines = 1,
    this.contentPadding,
    this.borderColor,
    this.borderRadius,
    this.inputFormatters,
    this.onFieldSubmitted,
    this.textInputAction,
    this.textDirection,
    this.focusNode,
    this.autofocus = false,
  });

  final String? Function(String?)? validator;
  final String? Function(String?)? onChanged;
  final TextEditingController controller;
  final bool filled;
  final Color? fillColour;
  final bool obscureText;
  final bool readOnly;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool overrideValidator;
  final TextStyle? hintStyle;
  final int? maxLength;
  final int? maxLines;
  final EdgeInsetsGeometry? contentPadding;
  final Color? borderColor;
  final double? borderRadius;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Forces the typed value to read left-to-right while the app stays RTL.
  /// Used for Latin-only data (email, phone, password), where the bidi
  /// algorithm otherwise reorders `@`, `.`, `+` and digits unpredictably.
  /// Hint, error and icon placement keep following the app direction.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final Color outline = borderColor ?? Theme.of(context).colorScheme.outline;
    final BorderRadius radius = BorderRadius.circular(borderRadius ?? 15);

    final bool isLtr = textDirection == TextDirection.ltr;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      style: AppTheme.styles(context).fieldInput,
      textDirection: textDirection,
      textAlign: isLtr ? TextAlign.left : TextAlign.start,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      obscureText: obscureText,
      maxLines: maxLines,
      readOnly: readOnly,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: outline),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(
              horizontal: (20).w(context),
              vertical: (16).h(context),
            ),
        counterText: '',
        filled: filled,
        fillColor: fillColour ?? Theme.of(context).colorScheme.tertiary,
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        hintText: hintText,
        hintTextDirection: isLtr ? Directionality.of(context) : null,
        hintStyle: hintStyle ?? AppTheme.styles(context).fieldHint,
        errorStyle: AppTheme.styles(context).fieldError,
      ),
    );
  }
}
