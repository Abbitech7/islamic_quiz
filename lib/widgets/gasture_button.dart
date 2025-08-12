import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';

class GastureButton extends StatelessWidget {
  const GastureButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onTab,
  });
  final IconData icon;
  final String text;
  final VoidCallback? onTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: secondaryColor,
        borderRadius: BorderRadius.all(Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            spreadRadius: 3,
            blurRadius: 8,
            offset: Offset(4, 0),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTab,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 27, color: Colors.white),
            SizedBox(width: 10),
            Text(
              text.toUpperCase(),
              style: btnTextStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
