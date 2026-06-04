import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppConfirmDialog {
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = "تأكيد",
    String cancelLabel = "تراجع",
    IconData icon = Icons.help_outline,
    Color? iconColor,
    Color? confirmBtnColor,
    Color? confirmTextColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.burgundyMid,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: confirmBtnColor ?? AppColors.goldAccent,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        title: Row(
          children: [
            Icon(
              icon,
              color: iconColor ?? AppColors.goldAccent,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Ruqaa',
                fontSize: 22,
                color: AppColors.goldAccent,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              cancelLabel,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmBtnColor ?? AppColors.goldAccent,
              foregroundColor: confirmTextColor ?? AppColors.burgundyMid,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirmLabel,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}