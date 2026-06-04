import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class HoverButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  const HoverButton({
    super.key,
    this.label="",
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });
  @override
  State<HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<HoverButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: _isHovered
                  ? AppColors.burgundyLight
                  : (widget.backgroundColor ?? AppColors.burgundyMid),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.goldAccent, width: 1.5),
              boxShadow: _isHovered ? [
                BoxShadow(
                  color: AppColors.goldAccent.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ] : [],

            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: AppColors.goldAccent, size: 20),
                if(widget.label!="")...[
                  const SizedBox(width: 10),
                  Text(
                    widget.label,
                    style: GoogleFonts.almarai(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldAccent,
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}