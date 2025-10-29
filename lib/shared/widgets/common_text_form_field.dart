import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CommonTextFormField extends StatefulWidget {
  final String? hintText;
  final String? labelText;
  final AutovalidateMode autoValidateMode;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool isOptional;
  final bool isPassword;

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
    this.isPassword = false,
  });

  @override
  State<CommonTextFormField> createState() => _CommonTextFormFieldState();
}

class _CommonTextFormFieldState extends State<CommonTextFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      focusNode: widget.focusNode,
      controller: widget.controller,
      autovalidateMode: widget.autoValidateMode,
      inputFormatters: widget.inputFormatters,
      initialValue: widget.initialValue,
      obscureText: widget.isPassword ? _obscureText : false,
      onTapOutside: (event) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: widget.hintText,
        labelText: widget.labelText,
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,
      ),
      validator: (value) {
        if (!widget.isOptional && (value == null || value.isEmpty)) {
          return "This field cannot be empty";
        }
        if (widget.validator != null) {
          return widget.validator!(value);
        }
        return null;
      },
      cursorOpacityAnimates: true,
    );
  }
}
