// lib/screens/voter_list_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/models/voter_model.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:election_app/screens/voter_detail_screen.dart';
import 'package:election_app/widgets/filter_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class VoterListScreen extends StatefulWidget {
  final String screenTitle;
  const VoterListScreen({super.key, required this.screenTitle});

  @override
  State<VoterListScreen> createState() => _VoterListScreenState();
}

class _VoterListScreenState extends State<VoterListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<VoterProvider>(context, listen: false);
    // Clear old search/filters when entering the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.applyFiltersAndSearch(query: '', filters: {});
    });

    _searchController.addListener(() {
      provider.applyFiltersAndSearch(query: _searchController.text);
    });

    // Listener for lazy loading
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        provider.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.screenTitle.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => FilterBottomSheet(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'search_voters'.tr(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.mic),
                  onPressed: () {
                    // TODO: Implement voice search
                  },
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // Total Results Count
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Consumer<VoterProvider>(
              builder: (context, provider, child) {
                return Text(
                  '${'total_results'.tr()}: ${provider.totalResults}',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                );
              },
            ),
          ),

          // Voter List
          Expanded(
            child: Consumer<VoterProvider>(
              builder: (context, voterProvider, child) {
                if (voterProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (voterProvider.voters.isEmpty &&
                    _searchController.text.isEmpty) {
                  return Center(child: Text("no_voters_loaded".tr()));
                }
                if (voterProvider.voters.isEmpty) {
                  return Center(child: Text("no_voters_found".tr()));
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: voterProvider.voters.length,
                  itemBuilder: (context, index) {
                    final voter = voterProvider.voters[index];
                    return VoterListTile(voter: voter);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Updated VoterListTile without the checkbox
// lib/screens/voter_list_screen.dart

// ... all the code for VoterListScreen stays the same ...

// vvv REPLACE THE OLD VOTER LIST TILE WITH THIS NEW VERSION vvv
// lib/screens/voter_list_screen.dart

// ... all the code for VoterListScreen and imports stay the same ...

class VoterListTile extends StatelessWidget {
  final Voter voter;
  const VoterListTile({super.key, required this.voter});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VoterProvider>(context, listen: false);

    return Consumer<VoterProvider>(
      builder: (context, voterProvider, child) {
        final latestVoterState = voterProvider.voters.firstWhere(
          (v) => v.id == voter.id,
          orElse: () => voter,
        );

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              child: Text(latestVoterState.name.substring(0, 1)),
            ),
            title: Text(latestVoterState.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
                "List No: ${latestVoterState.partNo}, Sr No: ${latestVoterState.srn}"),
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          VoterDetailScreen(voter: latestVoterState)));
            },
            trailing: GestureDetector(
              onTap: () {
                provider.togglePaidStatus(latestVoterState.id);
              },
              child: Tooltip(
                message: latestVoterState.isPaid ? 'Paid' : 'Unpaid',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: latestVoterState.isPaid
                        ? Colors.green.shade100
                        : Colors.grey.shade200,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: latestVoterState.isPaid
                          ? Colors.green
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  // vvv THIS IS THE ONLY PART THAT CHANGED vvv
                  child: Center(
                    child: Text(
                      '₹', // The Rupee text symbol
                      style: TextStyle(
                        fontSize: 22, // Made it a bit bigger than the icon
                        fontWeight: FontWeight.bold, // Make it look solid
                        color: latestVoterState.isPaid
                            ? Colors.green.shade800
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                  // ^^^ END OF CHANGE ^^^
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
