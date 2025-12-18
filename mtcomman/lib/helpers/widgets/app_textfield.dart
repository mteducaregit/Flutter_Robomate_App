import 'package:flutter/material.dart';

import '../../theme/themes.dart';

class SignInTextField extends StatelessWidget {
  final String labelText;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? prefixIcon;

  const SignInTextField({
    super.key,
    required this.labelText,
    required this.controller,
    required this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 30.0, right: 30.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          fillColor: Colors.white,
          filled: true,
          hintText: labelText,
          hintStyle: const PoppinsTextStyle.semiBold().size14(),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(29),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(29),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(29),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          prefixIcon: Container(
            padding: const EdgeInsets.all(12.0),
            child: prefixIcon,
          ),
        ),
        style: const PoppinsTextStyle.semiBold().size14(),
      ),
    );
  }
}

class RegisterTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final String? hintText;
  final TextInputType keyboardType;
  final bool? isPrefix;
  final TextAlign? textAlign;
  const RegisterTextField({
    super.key,
    required this.controller,
    required this.keyboardType,
    required this.hintText,
    this.obscureText = false,
    this.isPrefix = false,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const PoppinsTextStyle.medium().size14(),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.yellow.shade700),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.yellow.shade900),
        ),
        prefixIcon: isPrefix! ? const Text('+91  ') : null,
        prefixIconConstraints: isPrefix! ? const BoxConstraints() : null,
      ),
      textAlign: textAlign!,
      style: const PoppinsTextStyle.medium().size14(),
    );
  }
}

class ReadOnlyTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final String? hintText;
  final TextInputType keyboardType;
  final TextAlign? textAlign;
  bool isReadOnly = false;
  ReadOnlyTextField({
    super.key,
    required this.controller,
    required this.keyboardType,
    required this.hintText,
    this.obscureText = false,
    this.isReadOnly = false,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.blueAccent, width: 2.0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          controller.text.isNotEmpty ? controller.text : (hintText ?? ""),
          style: const TextStyle(
            fontSize: 16.0, // Adjust size to match the design
            color: Colors.black, // Text color
          ),
        ),
      ),
    );

/*    TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: isReadOnly,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const PoppinsTextStyle.medium().size14(),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blueAccent.shade700),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blueAccent.shade700),
        ),
      ),
      textAlign: textAlign!,
      style: const PoppinsTextStyle.medium().size16(),
    );*/
  }
}
