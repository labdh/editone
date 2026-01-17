import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DashTextField extends StatelessWidget {
  final Function(String) onChanged;
  final bool isError;
  final double? height;
  final int minLines;
  final int maxLines;
  final bool autofocus;
  final String hint;
  final bool enableSuggestions;
  final bool autocorrect;
  final int? maxLength;
  final FocusNode? focusNode;
  final Color fillColor;
  final Color focusColor;
  final Color enableColor;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final String? initialValue;
  final Widget? suffixIcon;
  final double borderRadius;
  final double borderWidth;
  final TextStyle? hintStyle;
  final TextEditingController? controller;
  final Function(String)? onFieldSubmitted;
  final Function(PointerDownEvent)? onTapOutside;
  final List<TextInputFormatter>? inputFormatters;
  final bool? enabled;

  const DashTextField({
    super.key,
    required this.onChanged,
    this.isError = false,
    this.maxLength,
    this.textStyle,
    this.height = 52,
    this.keyboardType,
    this.focusNode,
    this.minLines = 1,
    this.textAlign = TextAlign.start,
    this.maxLines = 1,
    this.autofocus = false,
    this.hint = '',
    this.enableSuggestions = true,
    this.autocorrect = false,
    this.initialValue,
    this.suffixIcon,
    this.enableColor = AppColor.baseGray,
    this.focusColor = AppColor.baseWhite,
    this.fillColor = AppColor.gray1,
    this.borderRadius = AppBorder.m,
    this.borderWidth = 1,
    this.hintStyle,
    this.controller,
    this.onFieldSubmitted,
    this.onTapOutside,
    this.inputFormatters,
    this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextFormField(
        enabled: enabled,
        inputFormatters: inputFormatters,
        onTapOutside: onTapOutside,
        onFieldSubmitted: onFieldSubmitted,
        focusNode: focusNode,
        controller: controller,
        maxLengthEnforcement: maxLength != null ? MaxLengthEnforcement.enforced : MaxLengthEnforcement.none,
        maxLength: maxLength,
        textAlign: textAlign,
        style: textStyle,
        keyboardType: keyboardType,
        onChanged: onChanged,
        autofocus: autofocus,
        minLines: minLines,
        maxLines: maxLines,
        initialValue: initialValue,
        enableSuggestions: enableSuggestions,
        autocorrect: autocorrect,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: hintStyle,
          suffixIcon: suffixIcon,
          filled: fillColor != null,
          fillColor: isError ? Colors.red.withOpacity(0.05) : fillColor,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: isError ? Colors.red : enableColor, width: borderWidth),
            borderRadius: BorderRadius.all(
              Radius.circular(borderRadius),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: isError ? Colors.red : focusColor, width: borderWidth),
            borderRadius: BorderRadius.all(
              Radius.circular(borderRadius),
            ),
          ),
        ),
      ),
    );
  }
}
