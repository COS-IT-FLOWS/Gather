import 'package:flutter/material.dart';
import 'package:gather/theme/app_theme.dart';

Future<void> showConfirmationDialog({
  required BuildContext context,
  required String question,
  required String cancelButtonText,
  required String confirmButtonText,
  required VoidCallback onCancel,
  required VoidCallback onConfirm,
}) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: GatherTheme.textPrimary,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              onCancel();
              Navigator.of(context).pop();
            },
            child: Text(
              cancelButtonText,
              style: const TextStyle(color: GatherTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              onConfirm();
              Navigator.of(context).pop();
            },
            child: Text(confirmButtonText),
          ),
        ],
      );
    },
  );
}
