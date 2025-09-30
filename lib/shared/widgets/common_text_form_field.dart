import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CommonTextFormField extends StatelessWidget {
  final String? hintText;
  final String? labelText;
  final AutovalidateMode autoValidateMode;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool isOptional;

  const CommonTextFormField({
    super.key,
    this.hintText,
    this.labelText,
    this.autoValidateMode = AutovalidateMode.onUnfocus,
    this.validator,
    this.controller,
    this.inputFormatters,
    this.initialValue,
    this.focusNode,
    this.isOptional = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      focusNode: focusNode,
      controller: controller,
      autovalidateMode: autoValidateMode,
      inputFormatters: inputFormatters,
      initialValue: initialValue,
      onTapOutside: (event) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(hintText: hintText, labelText: labelText),
      validator: (value) {
        if (!isOptional && (value == null || value.isEmpty)) {
          return "This field cannot be empty";
        }
        if (validator != null) {
          return validator!(value);
        }
        return null;
      },
      cursorOpacityAnimates: true,
    );
  }
}
