// lib/screens/voter_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/models/voter_model.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:url_launcher/url_launcher.dart';

class VoterDetailScreen extends StatelessWidget {
  final Voter voter;
  const VoterDetailScreen({super.key, required this.voter});

  // Helper function for the Call and WhatsApp buttons
  void _launchURL(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      // You can show a snackbar here if launching fails
      print('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<VoterProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: Text('details'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Main Info Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Profile picture placeholder
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(voter.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    Text('${'voter_id'.tr()}: ${voter.voterId}', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _actionButton(
                          icon: Icons.call,
                          label: 'call'.tr(),
                          color: Colors.blue,
                          onTap: () => _launchURL('tel:1234567890'), // Replace with actual number
                        ),
                        _actionButton(
                          icon: FontAwesomeIcons.whatsapp,
                          label: 'whatsapp'.tr(),
                          color: Colors.green,
                          onTap: () => _launchURL('https://wa.me/911234567890?text=Hello'), // Replace with actual number
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Voted Status Animated Toggle
            Consumer<VoterProvider>(
              builder: (context, value, child) {
                // We need to get the latest state of the voter from the provider
                final latestVoterState = value.voters.firstWhere((v) => v.id == voter.id, orElse: () => voter);
                return AnimatedToggleSwitch<bool>.dual(
                  current: latestVoterState.hasVoted,
                  first: false,
                  second: true,
                  spacing: 50.0,
                  style: const ToggleStyle(
                    borderColor: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: Offset(0, 1.5),
                      ),
                    ],
                  ),
                  borderWidth: 5.0,
                  height: 55,
                  onChanged: (b) => provider.toggleVotedStatus(voter.id),
                  styleBuilder: (b) => ToggleStyle(indicatorColor: b ? Colors.red : Colors.green),
                  iconBuilder: (value) => value
                      ? const Icon(Icons.cancel_outlined, color: Colors.white, size: 28)
                      : const Icon(Icons.check_circle_outline, color: Colors.white, size: 28),
                  textBuilder: (value) => value
                      ? Center(child: Text('not_voted'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)))
                      : Center(child: Text('voted'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16))),
                );
              }
            ),

            const SizedBox(height: 20),

            // Detailed Information List
            Card(
              child: Column(
                children: [
                  _detailRow(context, icon: Icons.cake, title: 'age'.tr(), value: voter.age.toString()),
                  _detailRow(context, icon: Icons.person_outline, title: 'gender'.tr(), value: voter.gender),
                  _detailRow(context, icon: Icons.location_city, title: 'village'.tr(), value: voter.village),
                  _detailRow(context, icon: Icons.map, title: 'taluka'.tr(), value: voter.taluka),
                  _detailRow(context, icon: Icons.home, title: 'address'.tr(), value: voter.address),
                  _detailRow(context, icon: Icons.how_to_vote, title: 'booth'.tr(), value: voter.boothInfo, isLast: true),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _actionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _detailRow(BuildContext context, {required IconData icon, required String title, required String value, bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey[600], size: 28),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6, // To prevent overflow
                    child: Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
          if (!isLast)
            const Divider(height: 24)
        ],
      ),
    );
  }
}