import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/timer_model.dart';
import 'package:islamic_quiz/widgets/app_settinds.dart';
import 'package:islamic_quiz/widgets/setting_head.dart';
import 'package:islamic_quiz/widgets/setting_widget.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool isNotificationOn = true;
  bool isSoundOn = true;
  int timer = 15;

  @override
  void initState() {
    super.initState();
    _loadTimer();
  }

  Future<void> _loadTimer() async {
    timer = await TimerModel.getTimer();
    setState(() {});
  }

  Future<void> _updateTimer(int newTimer) async {
    setState(() => timer = newTimer);
    await TimerModel.saveTimer(newTimer);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentLocale = context.locale;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('setting'.tr(), style: theme.textTheme.headlineLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildHeader(theme),
            SettingHead(text: 'Management'),

            // Language
            SettingWidget(
              theme: theme,
              text: 'Language',
              icon: Icons.language,
              widget: _styledDropdown<Locale>(
                value: currentLocale,
                items: const [
                  DropdownMenuItem(value: Locale('en'), child: Text('English')),
                  DropdownMenuItem(value: Locale('am'), child: Text('Amharic')),
                  DropdownMenuItem(
                    value: Locale('om'),
                    child: Text('Afan Oromo'),
                  ),
                ],
                onChanged: (newLocale) =>
                    newLocale != null ? context.setLocale(newLocale) : null,
              ),
            ),

            // Notification
            SettingWidget(
              theme: theme,
              text: 'Notification',
              icon: Icons.notification_important,
              widget: _styledSwitch(isNotificationOn, (value) {
                setState(() => isNotificationOn = value);
              }),
            ),

            // Sound
            SettingWidget(
              theme: theme,
              text: 'Sound',
              icon: Icons.volume_up,
              widget: _styledSwitch(isSoundOn, (value) {
                setState(() => isSoundOn = value);
              }),
            ),

            // Timer
            SettingWidget(
              theme: theme,
              text: 'Set Timer',
              icon: Icons.timer,
              widget: _styledDropdown<int>(
                value: timer,
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Off')),
                  DropdownMenuItem(value: 15, child: Text('15 seconds')),
                  DropdownMenuItem(value: 30, child: Text('30 seconds')),
                  DropdownMenuItem(value: 60, child: Text('60 seconds')),
                ],
                onChanged: (newTimer) =>
                    newTimer != null ? _updateTimer(newTimer) : null,
              ),
            ),

            SettingHead(text: 'Application'),
            AppSettings(
              theme: theme,
              icon: Icons.share,
              text: 'Share App',
              onTap: () {},
            ),
            AppSettings(
              theme: theme,
              icon: Icons.star,
              text: 'Rate App',
              onTap: () {},
            ),
            AppSettings(
              theme: theme,
              icon: Icons.more,
              text: 'More App',
              onTap: () {},
            ),
            AppSettings(
              theme: theme,
              icon: Icons.info,
              text: 'About App',
              onTap: () {},
            ),
            AppSettings(
              theme: theme,
              icon: Icons.feedback,
              text: 'Feedback',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
      width: double.infinity,
      color: secondaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Islamic Quiz', style: theme.textTheme.headlineLarge),
          Text(
            'Version: 1.0.0',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _styledDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: secondaryColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          dropdownColor: secondaryColor,
          style: const TextStyle(color: Colors.white),
          icon: const Icon(
            Icons.arrow_drop_down,
            color: Colors.white,
            size: 25,
          ),
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _styledSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      activeColor: Colors.white,
      activeTrackColor: secondaryColor,
      inactiveThumbColor: secondaryColor,
      inactiveTrackColor: Colors.white,
      value: value,
      onChanged: onChanged,
    );
  }
}
