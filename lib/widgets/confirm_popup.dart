import 'package:flutter/material.dart';

class ConfirmPopup {
  static void show(BuildContext context, {
    String title = 'Confirmation',
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // Close dialog
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  onConfirm(); // Perform action
                  Navigator.of(context).pop(); // Close dialog
                },
                child: const Text('Yes'),
              ),
            ],
          ),
    );
  }
}