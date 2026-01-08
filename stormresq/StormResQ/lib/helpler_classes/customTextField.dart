import 'package:flutter/material.dart';
import 'package:stormresq/helpler_classes/app_Colors.dart';
import 'package:flutter/services.dart';
class CustomTextField extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  bool obscureText;
  final bool isReadOnly;
  final int? maxLine;
  final int? maxLength;
  final TextInputType keyboardType;
  final Widget? prefix;
  final Color? backgroundColor;
  final bool isFromPassword; // <- new key
  final Widget? suffix;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters; // ✅ Add this line

  CustomTextField({
    super.key,
    required this.hintText,
    this.maxLength,
    this.controller,
    this.maxLine,
    this.obscureText = false,
    this.isReadOnly = false,
    this.keyboardType = TextInputType.text,
    this.prefix,
    this.backgroundColor = AppColors.background,
    this.isFromPassword = false, // <- default value
    this.suffix,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.sentences,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      maxLength: widget.maxLength,
      readOnly: widget.isReadOnly,
      inputFormatters: widget.inputFormatters,
      textCapitalization: widget.textCapitalization,
      enableInteractiveSelection: !widget.isReadOnly,
      controller: widget.controller,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLine ?? 1,

      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hintText,
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 15),
        filled: true,
        fillColor: widget.backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.borderColor,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.borderColor,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: widget.isReadOnly
                ? AppColors.borderColor // 👈 prevent color change
                : AppColors.buttonColor,
            width: 1,
          ),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        prefixIcon: widget.prefix,
        suffixIcon: widget.isFromPassword
            ? IconButton(
          icon: Icon(
            widget.obscureText ? Icons.visibility_off : Icons.visibility,
            color: AppColors.buttonColor,
          ),
          onPressed: () {
            setState(() {
              widget.obscureText = !widget.obscureText;
            });
          },
        )
            : widget.suffix,
      ),
    );
  }
}