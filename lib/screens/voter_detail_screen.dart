// lib/screens/voter_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/models/voter_model.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:url_launcher/url_launcher.dart';

class VoterDetailScreen extends StatefulWidget {
  final Voter voter;
  const VoterDetailScreen({super.key, required this.voter});

  @override
  State<VoterDetailScreen> createState() => _VoterDetailScreenState();
}

class _VoterDetailScreenState extends State<VoterDetailScreen> {
  // Helper function for the Call and WhatsApp buttons
  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print('Could not launch $url');
    }
  }

  // Function to show the edit dialog
  void _showEditNumberDialog({
    required BuildContext context,
    required String currentNumber,
    required Function(String) onSave,
  }) {
    final textController = TextEditingController(
      text: currentNumber.toUpperCase() == 'NA' ? '' : currentNumber,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Mobile Number'),
          content: TextField(
            controller: textController,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Enter new number'),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text('Save'),
              onPressed: () {
                onSave(
                    textController.text.isEmpty ? 'NA' : textController.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(widget.voter.name,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text('${'voter_id'.tr()}: ${widget.voter.voterId}',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _actionButton(
                          icon: Icons.call,
                          label: 'call'.tr(),
                          color: Colors.blue,
                          onTap: () =>
                              _launchURL('tel:${widget.voter.phoneNumber}'),
                        ),
                        _actionButton(
                          icon: FontAwesomeIcons.whatsapp,
                          label: 'whatsapp'.tr(),
                          color: Colors.green,
                          onTap: () => _launchURL(
                              'https://wa.me/91${widget.voter.phoneNumber}?text=Hello'),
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
                final latestVoterState = value.voters.firstWhere(
                    (v) => v.id == widget.voter.id,
                    orElse: () => widget.voter);
                return AnimatedToggleSwitch<bool>.dual(
                  current: latestVoterState.hasVoted,
                  first: false,
                  second: true,
                  spacing: 50.0,
                  style: ToggleStyle(
                    backgroundColor: Colors.grey.shade300,
                    borderColor: Colors.transparent,
                    boxShadow: const [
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
                  onChanged: (b) => provider.toggleVotedStatus(widget.voter.id),
                  styleBuilder: (b) => ToggleStyle(
                    backgroundColor: b ? Colors.green : Colors.red,
                  ),
                  iconBuilder: (value) => Icon(
                    value ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                  textBuilder: (value) {
                    final isSelected = value == latestVoterState.hasVoted;
                    final color =
                        isSelected ? Colors.white : theme.colorScheme.onSurface;
                    return Center(
                      child: Text(
                        value ? 'voted'.tr() : 'not_voted'.tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Detailed Information List
            Card(
              child: Consumer<VoterProvider>(
                builder: (context, value, child) {
                  final latestVoterState = value.voters.firstWhere(
                      (v) => v.id == widget.voter.id,
                      orElse: () => widget.voter);
                  return Column(
                    children: [
                      _detailRow(context,
                          icon: FontAwesomeIcons.hashtag,
                          title: 'List No',
                          value: latestVoterState.partNo),
                      _detailRow(context,
                          icon: FontAwesomeIcons.arrowDown19,
                          title: 'Sr No.',
                          value: latestVoterState.srn),
                      _detailRow(context,
                          icon: Icons.group,
                          title: 'Group',
                          value: latestVoterState.group),
                      _detailRow(
                        context,
                        icon: Icons.phone,
                        title: 'Mobile No',
                        value: latestVoterState.phoneNumber,
                        onEdit: () => _showEditNumberDialog(
                          context: context,
                          currentNumber: latestVoterState.phoneNumber,
                          onSave: (newNumber) => provider.updatePhoneNumber1(
                              latestVoterState.id, newNumber),
                        ),
                      ),
                      _detailRow(
                        context,
                        icon: Icons.phone_android,
                        title: 'Mobile No 2',
                        value: latestVoterState.phoneNumber2,
                        isLast: true,
                        onEdit: () => _showEditNumberDialog(
                          context: context,
                          currentNumber: latestVoterState.phoneNumber2,
                          onSave: (newNumber) => provider.updatePhoneNumber2(
                              latestVoterState.id, newNumber),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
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

  Widget _detailRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    bool isLast = false,
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey[600], size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600])),
                    const SizedBox(height: 2),
                    Text(value,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  icon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                  onPressed: onEdit,
                ),
            ],
          ),
          if (!isLast) const Divider(height: 24)
        ],
      ),
    );
  }
}
