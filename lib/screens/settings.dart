import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/timer_model.dart';
import 'package:islamic_quiz/provider/sound_provider.dart';
import 'package:islamic_quiz/screens/about.dart';
import 'package:islamic_quiz/utility/send_email.dart';
import 'package:islamic_quiz/widgets/setting_head.dart';
import 'package:islamic_quiz/widgets/setting_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings extends ConsumerStatefulWidget {
  const Settings({super.key});

  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  bool isNotificationOn = true;
  int timer = 15;
  String versionNo = '';

  @override
  void initState() {
    super.initState();
    _loadTimer();
    _loadVersion();
  }

  void _loadVersion() async {
    PackageInfo info = await PackageInfo.fromPlatform();
    setState(() {
      versionNo = info.version;
    });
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
    bool isSoundOn = ref.watch(soundProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('setting'.tr(), style: theme.textTheme.headlineSmall),
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          bottom: 100,
          top: 12,
          left: 12,
          right: 12,
        ),
        child: Column(
          children: [
            _buildHeader(theme),
            SettingHead(text: 'management'.tr()),

            SettingWidget(
              theme: theme,
              text: 'language'.tr(),
              icon: Icons.language,
              widget: _styledDropdown<Locale>(
                value: currentLocale,
                items: const [
                  DropdownMenuItem(value: Locale('en'), child: Text('English')),
                  DropdownMenuItem(value: Locale('ar'), child: Text('العربية')),
                  DropdownMenuItem(value: Locale('am'), child: Text('አማርኛ')),
                  DropdownMenuItem(
                    value: Locale('om'),
                    child: Text('Afan Oromo'),
                  ),
                ],
                onChanged: (newLocale) =>
                    newLocale != null ? context.setLocale(newLocale) : null,
              ),
            ),

            SettingWidget(
              theme: theme,
              text: 'notification'.tr(),
              icon: Icons.notification_important,
              widget: _styledSwitch(isNotificationOn, (value) async {
                setState(() => isNotificationOn = value);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isNotificationOn', isNotificationOn);
              }),
            ),
            SettingWidget(
              theme: theme,
              text: 'sound'.tr(),
              icon: Icons.volume_up,
              widget: _styledSwitch(isSoundOn, (value) async {
                ref.read(soundProvider.notifier).toggle(value);
              }),
            ),
            SettingWidget(
              theme: theme,
              text: 'set_timer'.tr(),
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

            SettingHead(text: 'application'.tr()),
            ListTile(
              leading: Icon(Icons.share, color: Colors.white),
              title: Text('share'.tr(), style: theme.textTheme.headlineSmall),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.star, color: Colors.white),
              title: Text('rate'.tr(), style: theme.textTheme.headlineSmall),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.more, color: Colors.white),
              title: Text('more'.tr(), style: theme.textTheme.headlineSmall),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.info, color: Colors.white),
              title: Text(
                'aboutapp'.tr(),
                style: theme.textTheme.headlineSmall,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (ctx) => About()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.feedback, color: Colors.white),
              title: Text(
                'feedback'.tr(),
                style: theme.textTheme.headlineSmall,
              ),
              onTap: () {
                askSendEmail(context);
              },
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
            'version: $versionNo'.tr(),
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
        color: containerBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          dropdownColor: containerBg,
          style: const TextStyle(color: Colors.black),
          icon: const Icon(
            Icons.arrow_drop_down,
            color: Colors.black,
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
