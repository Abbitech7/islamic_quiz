import 'package:flutter/material.dart';

class IconButtons extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  const IconButtons({super.key, required this.icon, required this.onPressed,required this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      color: color,
      iconSize: 32,
    );
  }
}
