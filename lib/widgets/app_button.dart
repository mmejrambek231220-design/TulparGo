// flutter_ui_taksi-ден алынды, жетілдірілді
import 'package:flutter/material.dart';
import '../config/palette.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final bool isLoading;
  final bool isOutlined;
  final double? width;

  const AppButton({
    super.key,
    required this.text,
    this.onTap,
    this.color,
    this.textColor,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? Palette.primary;
    return SizedBox(
      width: width ?? double.infinity,
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isOutlined ? Colors.transparent : (onTap == null ? Palette.grey2 : bgColor),
            borderRadius: BorderRadius.circular(12),
            border: isOutlined ? Border.all(color: bgColor, width: 2) : null,
          ),
          alignment: Alignment.center,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(
                  text,
                  style: TextStyle(
                    color: isOutlined ? bgColor : (textColor ?? Colors.white),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
        ),
      ),
    );
  }
}
