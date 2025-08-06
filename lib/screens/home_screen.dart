// lib/screens/home_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/screens/survey_screen.dart';
import 'package:election_app/screens/voter_list_screen.dart';
import 'package:election_app/widgets/dashboard_list_tile.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // THIS IS THE FUNCTION THAT WAS MISSING ITS CODE
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (builder) {
        return AlertDialog(
          title: Text('select_language'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text("English"),
                onTap: () {
                  // This sets the language and closes the dialog
                  context.setLocale(const Locale('en'));
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: const Text("मराठी"),
                onTap: () {
                  context.setLocale(const Locale('mr'));
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                title: const Text("हिन्दी"),
                onTap: () {
                  context.setLocale(const Locale('hi'));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('user_greeting'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate),
            tooltip: 'select_language'.tr(),
            // This button correctly calls the function above
            onPressed: () => _showLanguageDialog(context),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          DashboardListTile(
            title: 'search'.tr(),
            subtitle: 'search_subtitle'.tr(),
            icon: Icons.search,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        const VoterListScreen(screenTitle: 'search')),
              );
            },
          ),
          DashboardListTile(
            title: 'lists'.tr(),
            subtitle: 'lists_subtitle'.tr(),
            icon: Icons.list_alt,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        const VoterListScreen(screenTitle: 'lists')),
              );
            },
          ),
          DashboardListTile(
            title: 'survey'.tr(),
            subtitle: 'survey_subtitle'.tr(),
            icon: Icons.poll,
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SurveyScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
