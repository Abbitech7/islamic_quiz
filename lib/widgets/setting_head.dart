
import 'package:flutter/material.dart';

class SettingHead extends StatelessWidget {
  const SettingHead({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 20),
      padding: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(width: 1.5, color: Colors.grey),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: const Color.fromARGB(206, 255, 255, 255),
          decoration: TextDecoration.none,
          fontSize: 16,
        ),
      ),
    );
  }
}
