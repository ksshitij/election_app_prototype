// lib/providers/voter_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/voter_model.dart';
import 'package:csv/csv.dart';
import 'dart:convert';

class VoterProvider with ChangeNotifier {
  List<Voter> _allVoters = [];
  List<Voter> _filteredVoters = [];

  bool isLoading = true;
  String _searchQuery = '';
  Map<String, dynamic> _activeFilters = {};

  static const int _pageSize = 50;
  int _currentPage = 0;

  List<Voter> get voters => _filteredVoters;
  int get totalResults => _allVoters.where(_passesFilters).length;

  VoterProvider() {
    _loadVotersFromCsv();
  }

  Future<void> _loadVotersFromCsv() async {
    try {
      List<Voter> allVotersFromFiles = [];
      final files = [
        'assets/data/data_part1.csv',
        'assets/data/data_part2.csv',
        'assets/data/data_part3.csv',
        'assets/data/data_part4.csv',
        'assets/data/data_part5.csv',
        'assets/data/data_part6.csv',
        'assets/data/data_part7.csv',
        'assets/data/data_part8.csv',
        'assets/data/data_part9.csv',
        'assets/data/data_part10.csv',
        'assets/data/data_part11.csv',
        'assets/data/data_part12.csv',
        'assets/data/data_part13.csv',
        'assets/data/data_part14.csv',
        'assets/data/data_part15.csv',
        'assets/data/data_part16.csv',
        'assets/data/data_part17.csv',
      ];

      for (String filePath in files) {
        final rawData = await rootBundle.loadString(filePath);
        List<List<dynamic>> rowsAsListOfValues =
            const CsvToListConverter(shouldParseNumbers: false)
                .convert(utf8.decode(rawData.runes.toList()));

        final headers = rowsAsListOfValues.first
            .map((h) => h.toString().trim().toLowerCase())
            .toList();

        // --- THIS SECTION IS NOW CORRECTED TO MATCH YOUR FILE'S HEADERS ---
        final srNoIndex = headers.indexOf('sr.no.');
        final nameIndex = headers.indexOf('name');
        final mobileNoIndex = headers.indexOf('mobile no.');
        final mobileNo2Index = headers.indexOf('mobile no.2');
        final voterIdIndex = headers.indexOf('voter id');
        final listNoIndex = headers.indexOf('list no.');
        final groupIndex = headers.indexOf('group');
        // --- END OF CORRECTION ---

        rowsAsListOfValues.removeAt(0);

        for (var row in rowsAsListOfValues) {
          if (row.join("").trim().isEmpty) continue;

          String mobile1 = "NA";
          if (mobileNoIndex != -1 &&
              row.length > mobileNoIndex &&
              row[mobileNoIndex] != null &&
              row[mobileNoIndex].toString().trim().isNotEmpty) {
            mobile1 = row[mobileNoIndex].toString().trim();
          }
          String mobile2 = "NA";
          if (mobileNo2Index != -1 &&
              row.length > mobileNo2Index &&
              row[mobileNo2Index] != null &&
              row[mobileNo2Index].toString().trim().isNotEmpty) {
            mobile2 = row[mobileNo2Index].toString().trim();
          }
          String group = "NA";
          if (groupIndex != -1 &&
              row.length > groupIndex &&
              row[groupIndex] != null &&
              row[groupIndex].toString().trim().isNotEmpty) {
            group = row[groupIndex].toString().trim();
          }

          if (voterIdIndex == -1 ||
              srNoIndex == -1 ||
              nameIndex == -1 ||
              listNoIndex == -1) {
            print(
                "Skipping a row due to missing essential headers in the file.");
            continue;
          }

          allVotersFromFiles.add(
            Voter.fromJson({
              'id': '${row[voterIdIndex]}-${row[srNoIndex]}',
              'name': row[nameIndex]?.toString() ?? 'N/A',
              'voterId': row[voterIdIndex]?.toString() ?? '',
              'partNo': row[listNoIndex]?.toString() ?? 'N/A',
              'srn': row[srNoIndex]?.toString() ?? '',
              'phoneNumber': mobile1,
              'phoneNumber2': mobile2,
              'group': group,
              'age': 0,
              'gender': 'N/A',
              'address': 'N/A',
              'village': 'N/A',
              'taluka': 'N/A',
              'boothInfo': 'N/A'
            }),
          );
        }
      }
      _allVoters = allVotersFromFiles;
    } catch (e) {
      print("Error loading CSV data: $e");
    }

    isLoading = false;
    applyFiltersAndSearch();
    notifyListeners();
  }

  // ... [THE REST OF THE CODE IS UNCHANGED] ...

  void applyFiltersAndSearch({String? query, Map<String, dynamic>? filters}) {
    _searchQuery = query ?? _searchQuery;
    _activeFilters = filters ?? _activeFilters;
    _currentPage = 0;
    _filteredVoters = [];
    List<Voter> matchingVoters = _allVoters.where(_passesFilters).toList();
    int end =
        _pageSize > matchingVoters.length ? matchingVoters.length : _pageSize;
    _filteredVoters.addAll(matchingVoters.sublist(0, end));
    notifyListeners();
  }

  void loadMore() {
    _currentPage++;
    List<Voter> matchingVoters = _allVoters.where(_passesFilters).toList();
    int start = _currentPage * _pageSize;
    int end = start + _pageSize;
    if (start >= matchingVoters.length) return;
    if (end > matchingVoters.length) end = matchingVoters.length;
    _filteredVoters.addAll(matchingVoters.sublist(start, end));
    notifyListeners();
  }

  bool _passesFilters(Voter voter) {
    bool matchesSearch = _searchQuery.isEmpty ||
        voter.name.toLowerCase().contains(_searchQuery.toLowerCase());
    bool matchesPartNo = _activeFilters['partNo'] == null ||
        voter.partNo == _activeFilters['partNo'];
    return matchesSearch && matchesPartNo;
  }

  List<String> getUniquePartNos() {
    return _allVoters.map((v) => v.partNo).toSet().toList()..sort();
  }

  void toggleVotedStatus(String voterId) {
    final voterIndex = _allVoters.indexWhere((v) => v.id == voterId);
    if (voterIndex != -1) {
      _allVoters[voterIndex].hasVoted = !_allVoters[voterIndex].hasVoted;
      notifyListeners();
    }
  }

  void togglePaidStatus(String voterId) {
    final voterIndex = _allVoters.indexWhere((v) => v.id == voterId);
    if (voterIndex != -1) {
      _allVoters[voterIndex].isPaid = !_allVoters[voterIndex].isPaid;
      notifyListeners();
    }
  }

  void updatePhoneNumber1(String voterId, String newNumber) {
    final voterIndex = _allVoters.indexWhere((v) => v.id == voterId);
    if (voterIndex != -1) {
      _allVoters[voterIndex].phoneNumber = newNumber.trim();
      notifyListeners();
    }
  }

  void updatePhoneNumber2(String voterId, String newNumber) {
    final voterIndex = _allVoters.indexWhere((v) => v.id == voterId);
    if (voterIndex != -1) {
      _allVoters[voterIndex].phoneNumber2 = newNumber.trim();
      notifyListeners();
    }
  }
}
