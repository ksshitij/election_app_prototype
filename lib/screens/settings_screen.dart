// lib/screens/settings_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // This boolean will control the switch's on/off state
  bool _isDarkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6),
            title: Text("Dark Mode"),
            trailing: Switch(
              value: _isDarkModeEnabled,
              onChanged: (newValue) {
                // This makes the switch interactive, but doesn't change the theme yet
                setState(() {
                  _isDarkModeEnabled = newValue;
                });
              },
            ),
          ),
          // You can add more placeholder settings here if you like
        ],
      ),
    );
  }
}