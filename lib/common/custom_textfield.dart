import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final Widget? prefix;
  final bool obscure;

  const CustomTextField({
    super.key,
    this.controller,
    this.hint = '',
    this.prefix,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          // outer very subtle shadow
          BoxShadow(color: AppColors.shadowDark.withOpacity(0.06), offset: const Offset(0, 6), blurRadius: 18),
          // top-left highlight for soft raised look
          BoxShadow(color: Colors.white.withOpacity(0.8), offset: const Offset(-6, -6), blurRadius: 12),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: AppColors.card,
          prefixIcon: prefix == null ? null : Padding(padding: const EdgeInsets.only(left: 12, right: 6), child: IconTheme(data: const IconThemeData(size: 20), child: prefix!)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary.withOpacity(0.9), width: 1.5),
          ),
          hintStyle: TextStyle(color: Colors.grey.shade500),
        ),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}
