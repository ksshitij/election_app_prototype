// lib/widgets/filter_bottom_sheet.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:election_app/providers/voter_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? _selectedVillage;
  String? _selectedPartNo;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<VoterProvider>(context, listen: false);
    final uniqueVillages = provider.getUniqueVillages();
    final uniquePartNos = provider.getUniquePartNos();

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('filter_by'.tr(), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // Village Filter Dropdown
          DropdownButtonFormField<String>(
            decoration: InputDecoration(labelText: 'village'.tr(), border: OutlineInputBorder()),
            value: _selectedVillage,
            items: uniqueVillages.map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (newValue) => setState(() => _selectedVillage = newValue),
          ),
          const SizedBox(height: 16),

          // Part No (Ward) Filter Dropdown
          DropdownButtonFormField<String>(
            decoration: InputDecoration(labelText: 'part_no'.tr(), border: OutlineInputBorder()),
            value: _selectedPartNo,
            items: uniquePartNos.map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (newValue) => setState(() => _selectedPartNo = newValue),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  child: Text('clear_filters'.tr()),
                  onPressed: () {
                    provider.applyFiltersAndSearch(filters: {});
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  child: Text('apply_filters'.tr()),
                  onPressed: () {
                    final filters = {
                      'village': _selectedVillage,
                      'partNo': _selectedPartNo,
                    };
                    provider.applyFiltersAndSearch(filters: filters);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}