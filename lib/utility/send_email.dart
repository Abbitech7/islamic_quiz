import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> sendFeedback() async {
  String email = "tajua2982@gmail.com";
  String subject = Uri.encodeComponent("feedbackto".tr());
  String body = Uri.encodeComponent("subject".tr());

  Uri emailUri = Uri.parse("mailto:$email?subject=$subject&body=$body");

  if (!await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
    throw Exception("Could not open email app.");
  }
}

void askSendEmail(BuildContext context) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: containerBg,
      title: Text('send_feedback'.tr(), style: theme.textTheme.headlineMedium),
      content: Text('gratitude'.tr(), style: theme.textTheme.bodyLarge),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('cancel'.tr(), style: TextStyle(color: Colors.black)),
        ),
        ElevatedButton(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(secondaryColor),
          ),
          onPressed: () {
            sendFeedback();
            Navigator.pop(ctx);
          },
          child: Text('open_email'.tr(), style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
