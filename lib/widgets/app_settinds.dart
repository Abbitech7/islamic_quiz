import 'package:flutter/material.dart';

class AppSettings extends StatelessWidget {
  const AppSettings({
    super.key,
    required this.theme,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final ThemeData theme;
  final String text;
  final void Function() onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            SizedBox(width: 20),
            Text(text, style: theme.textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
