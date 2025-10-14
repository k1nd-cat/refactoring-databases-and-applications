import 'package:flutter/material.dart';

class ErrorDialog extends StatelessWidget {
  final String message;

  const ErrorDialog({
    required this.message,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50, // Отступ сверху
      right: 16, // Отступ справа
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            message,
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

void showError(
  BuildContext context, {
  required String message,
  required VoidCallback onClosed,
}) {
  OverlayState? overlayState = Overlay.of(context);
  if (overlayState == null) return;

  OverlayEntry overlayEntry = OverlayEntry(
    builder: (context) => ErrorDialog(
      message: message,
    ),
  );

  overlayState.insert(overlayEntry);

  Future.delayed(const Duration(seconds: 4), () {
    overlayEntry.remove();
  });
  onClosed();
}
