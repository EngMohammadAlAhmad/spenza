import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spenza/core/themes/app_colors.dart';
import 'package:spenza/core/themes/app_radius.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final TextStyle? labelStyle;
  final String? hintText;
  final TextStyle? hintStyle;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Widget? suffixIcon;
  final int? maxLines;
  final TextDirection? textDirection;
  final bool enabled;
  final bool? forPrice;
  final bool? forPhone;
  final Color? fillColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final bool? allowTwoDecimalPlaces;
  final double? horizontalContentPadding;
  final double? verticalContentPadding;
  final double? height;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputAction? textInputAction;
  final TextStyle? style;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    required this.controller,
    this.label,
    this.labelStyle,
    this.hintText,
    this.hintStyle,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.maxLines = 1,
    this.textDirection,
    this.enabled = true,
    this.forPrice = false,
    this.forPhone = false,
    this.fillColor,
    this.borderColor,
    this.borderRadius,
    this.allowTwoDecimalPlaces,
    this.horizontalContentPadding = 16.0,
    this.verticalContentPadding = 16.0,
    this.height,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.textInputAction,
    this.style,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final bool shouldRestrictDecimals = forPrice == true || allowTwoDecimalPlaces == true;
    final bool shouldRestrictPhone = forPhone == true;

    // Determine the correct input formatters dynamically
    List<TextInputFormatter> formatters = inputFormatters ?? [];
    if (formatters.isEmpty) {
      if (shouldRestrictDecimals) {
        formatters.add(FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')));
      } else if (shouldRestrictPhone) {
        formatters.add(FilteringTextInputFormatter.allow(RegExp(r'^[0-9+\-\s()]*$')));
      }
    }

    final double effectiveVerticalPadding = (height != null && verticalContentPadding == 16.0)
        ? ((height! - 22.0) / 2).clamp(0.0, 20.0)
        : verticalContentPadding!;

    final bool isTransparentBorder = borderColor == Colors.transparent;

    // Special handling for LTR phone/number input fields
    // Keeps the input box (and prefix +963 flag) LTR, while keeping validation error text aligned to the right (RTL context).
    if (shouldRestrictPhone || textDirection == TextDirection.ltr) {
      return FormField<String>(
        initialValue: controller.text,
        validator: validator,
        builder: (state) {
          final bool hasError = state.hasError;
          final String? errorText = state.errorText;

          final BorderSide currentBorderSide = isTransparentBorder
              ? BorderSide.none
              : BorderSide(
                  color: hasError ? Colors.red : (borderColor ?? AppColors.neutral200),
                  width: 1.0,
                );

          final InputDecoration inputDecoration = InputDecoration(
            isDense: height != null ? true : null,
            constraints: height != null
                ? BoxConstraints(
                    minHeight: height!,
                    maxHeight: height!,
                  )
                : null,
            hintText: hintText,
            hintStyle: hintStyle ??
                Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: AppColors.tertiaryColor(context),
                      letterSpacing: shouldRestrictPhone ? 0.5 : null,
                    ),
            prefixIcon: prefixIcon,
            prefixIconConstraints: prefixIconConstraints ?? const BoxConstraints(minWidth: 25.0, minHeight: 25.0),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: fillColor ?? AppColors.neutral200,
            border: OutlineInputBorder(
              borderRadius: borderRadius ?? AppRadius.brandRadius,
              borderSide: currentBorderSide,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius ?? AppRadius.brandRadius,
              borderSide: currentBorderSide,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius ?? AppRadius.brandRadius,
              borderSide: isTransparentBorder
                  ? BorderSide.none
                  : BorderSide(
                      color: hasError ? Colors.red : Theme.of(context).primaryColor,
                      width: 1.0,
                    ),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: horizontalContentPadding!,
              vertical: effectiveVerticalPadding,
            ),
          );

          Widget inputField = Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              style: style,
              focusNode: focusNode,
              readOnly: readOnly,
              onTap: onTap,
              onSubmitted: onSubmitted,
              textInputAction: textInputAction ?? (onSubmitted != null ? TextInputAction.search : TextInputAction.next),
              keyboardType: shouldRestrictPhone ? (keyboardType ?? TextInputType.phone) : keyboardType,
              obscureText: obscureText,
              maxLines: maxLines,
              textDirection: TextDirection.ltr,
              enabled: enabled,
              onChanged: (val) {
                state.didChange(val);
                if (onChanged != null) onChanged!(val);
              },
              inputFormatters: formatters,
              decoration: inputDecoration,
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null) ...[
                Text(
                  label!,
                  style: labelStyle ?? Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 8.0),
              ],
              inputField,
              if (hasError && errorText != null) ...[
                const SizedBox(height: 6.0),
                Text(
                  errorText,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12.0,
                  ),
                ),
              ],
            ],
          );
        },
      );
    }

    Widget textField = TextFormField(
      controller: controller,
      style: style,
      validator: validator,
      focusNode: focusNode,
      readOnly: readOnly,
      onTap: onTap,
      onFieldSubmitted: onSubmitted,
      textInputAction: textInputAction ?? (onSubmitted != null ? TextInputAction.search : TextInputAction.next),
      keyboardType: shouldRestrictPhone ? (keyboardType ?? TextInputType.phone) : keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      textDirection: textDirection,
      enabled: enabled,
      onChanged: onChanged,
      inputFormatters: formatters,
      decoration: InputDecoration(
        isDense: height != null ? true : null,
        constraints: height != null
            ? BoxConstraints(
                minHeight: height!,
                maxHeight: height!,
              )
            : null,
        hintText: hintText,
        hintStyle: hintStyle ??
            (shouldRestrictPhone
                ? Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: AppColors.tertiaryColor(context),
                      letterSpacing: 0.5,
                    )
                : Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: AppColors.tertiaryColor(context),
                    )),
        prefixIcon: prefixIcon,
        prefixIconConstraints: prefixIconConstraints ?? const BoxConstraints(minWidth: 25.0, minHeight: 25.0),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fillColor ?? AppColors.neutral200,
        border: isTransparentBorder
            ? OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide(
                  color: borderColor ?? AppColors.neutral200,
                ),
              ),
        enabledBorder: isTransparentBorder
            ? OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide(
                  color: borderColor ?? AppColors.neutral200,
                ),
              ),
        focusedBorder: isTransparentBorder
            ? OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                  width: 1.0,
                ),
              ),
        disabledBorder: isTransparentBorder
            ? OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide.none,
              )
            : OutlineInputBorder(
                borderRadius: borderRadius ?? AppRadius.brandRadius,
                borderSide: BorderSide(
                  color: (borderColor ?? AppColors.neutral200).withValues(alpha: 0.5),
                ),
              ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brandRadius,
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.0,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.brandRadius,
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.0,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: horizontalContentPadding!,
          vertical: effectiveVerticalPadding,
        ),
      ),
    );

    if (label != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label!,
            style: labelStyle ?? Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 8.0),
          textField,
        ],
      );
    }

    return textField;
  }
}
