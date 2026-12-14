import 'package:flutter/material.dart';
import 'package:home/business/navigator_key.dart';
import 'package:home/features/settings/settings_page.dart';

class LauncherSettingsButton extends StatelessWidget {
  const LauncherSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Settings',
      onPressed: () => push(const SettingsPage()),
      icon: const Icon(Icons.settings_outlined, color: Colors.white),
    );
  }
}