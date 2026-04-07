// flutter_ui_taksi-ден алынды
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../config/palette.dart';

class AppButtonIcon extends StatelessWidget {
  final String icon;
  final VoidCallback? onTap;
  final bool hasNotification;
  final Color? bgColor;

  const AppButtonIcon({
    super.key,
    required this.icon,
    this.onTap,
    this.hasNotification = false,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor ?? Palette.darkCard,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(
              'assets/icons/$icon.svg',
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
          if (hasNotification)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Palette.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
