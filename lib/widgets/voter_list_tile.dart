// lib/widgets/voter_list_tile.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/models/voter_model.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VoterListTile extends StatelessWidget {
  final Voter voter;
  const VoterListTile({super.key, required this.voter});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VoterProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(voter.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle:
            Text("${voter.village}, Part: ${voter.partNo}, Srn: ${voter.srn}"),
        trailing: Checkbox(
          value: voter.hasVoted,
          onChanged: (bool? value) {
            provider.toggleVotedStatus(voter.id);
          },
          activeColor: Colors.green,
        ),
        // We will make the detail screen later
        // onTap: () {
        //   Navigator.push(context, MaterialPageRoute(builder: (context) => VoterDetailScreen(voter: voter)));
        // },
      ),
    );
  }
}
