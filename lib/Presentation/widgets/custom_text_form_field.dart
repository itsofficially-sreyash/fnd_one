import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:FoundOne/utils/constants.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final Widget? prefixIcon;
  final String? hintText;
  final TextStyle? hintStyle;
  final String? helperText;
  final String? labelText;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final int? textLength;
  final TextInputType? keyboardType;
  final BorderSide borderSide;
  final BorderSide focusedBorder;
  final Widget? icon;
  final int? maxLines;
  final int? minLines;
  bool obscureText;
  bool readOnly;

  CustomTextFormField({
    super.key,
    required this.controller,
    this.prefixIcon,
    this.hintText,
    this.suffixIcon,
    this.focusNode,
    this.validator,
    this.textLength,
    this.keyboardType,
    this.obscureText = false,
    this.helperText,
    this.labelText,
    this.floatingLabelBehavior,
    this.borderSide = const BorderSide(color: Colors.grey),
    this.focusedBorder = const BorderSide(color: primaryColor),
    this.icon,
    this.readOnly = false,
    this.maxLines,
    this.hintStyle,
    this.minLines,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      inputFormatters: [LengthLimitingTextInputFormatter(textLength)],
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines ?? 1,
      maxLines: obscureText ? 1 : (maxLines ?? 1),
      validator: validator,
      focusNode: focusNode,
      obscureText: obscureText,
      readOnly: readOnly,
      // expands: true,
      decoration: InputDecoration(
        prefixIcon: prefixIcon,
        hintText: hintText,
        hintStyle: hintStyle,
        helperText: helperText,
        suffixIcon: suffixIcon,
        labelText: labelText,
        icon: icon,
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 7),
        floatingLabelBehavior: floatingLabelBehavior,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: borderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: focusedBorder,
        ),
      ),
    );
  }
}
