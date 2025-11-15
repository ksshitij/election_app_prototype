// lib/screens/home_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/screens/settings_screen.dart';
import 'package:election_app/screens/survey_screen.dart';
import 'package:election_app/screens/voter_list_screen.dart';
import 'package:flutter/material.dart';

// A simple data class for our dashboard items
class DashboardItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  DashboardItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
    // List of dashboard items without subtitles
    final List<DashboardItem> dashboardItems = [
      DashboardItem(
        title: 'search'.tr(),
        icon: Icons.search,
        color: Colors.blue,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const VoterListScreen(screenTitle: 'search'))),
      ),
      DashboardItem(
        title: 'lists'.tr(),
        icon: Icons.list_alt,
        color: Colors.orange,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const VoterListScreen(screenTitle: 'lists'))),
      ),
      DashboardItem(
        title: 'survey'.tr(),
        icon: Icons.poll,
        color: Colors.green,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SurveyScreen())),
      ),
      DashboardItem(
        title: 'settings'.tr(),
        icon: Icons.settings,
        color: Colors.grey,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('user_greeting'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.translate),
            tooltip: 'select_language'.tr(),
            onPressed: () => _showLanguageDialog(context),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 250,
          // --- THIS IS THE KEY CHANGE ---
          // Making the cards taller to guarantee space for wrapped text
          childAspectRatio: 1 / 1.3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: dashboardItems.length,
        itemBuilder: (context, index) {
          final item = dashboardItems[index];
          return _DashboardCard(
            title: item.title,
            icon: item.icon,
            color: item.color,
            onTap: item.onTap,
          );
        },
      ),
    );
  }
}

// --- UPDATED _DashboardCard with NO FittedBox to ensure consistent font size ---
class _DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 60, color: color),
              const SizedBox(height: 16),
              // Expanded allows the Text to take all remaining space and wrap
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
