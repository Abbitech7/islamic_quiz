import 'package:flutter/material.dart';

class SettingWidget extends StatelessWidget {
  const SettingWidget({
    super.key,
    required this.theme,
    required this.icon,
    required this.text,
    required this.widget,
  });

  final ThemeData theme;
  final Widget widget;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 24),
                SizedBox(width: 10),
                Text(text, style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
          widget,
        ],
      ),
    );
  }
}
