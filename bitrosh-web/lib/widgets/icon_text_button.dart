import 'package:flutter/material.dart';

class IconTextButton extends StatelessWidget {
  final Icon icon;
  final Text text;
  final Color backgroundColor;
  final VoidCallback? onPressed;

  const IconTextButton({
    required this.icon,
    required this.text,
    required this.onPressed,
    this.backgroundColor = const Color.fromRGBO(0, 0, 0, 0),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(5),
        color: backgroundColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 1),
            text,
          ],
        ),
      ),
    );
  }
}