// lib/providers/voter_provider.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/voter_model.dart';

class VoterProvider with ChangeNotifier {
  List<Voter> _allVoters = []; // Holds all 1000+ voters
  List<Voter> _filteredVoters = []; // The list currently shown to the user
  
  bool isLoading = true;
  String _searchQuery = '';
  Map<String, dynamic> _activeFilters = {};

  static const int _pageSize = 50; // How many items to load at a time
  int _currentPage = 0;

  List<Voter> get voters => _filteredVoters;
  int get totalResults => _allVoters.where(_passesFilters).length;

  VoterProvider() {
    _loadVoters();
  }

  Future<void> _loadVoters() async {
    final String response = await rootBundle.loadString('assets/data/voters.json');
    final List<dynamic> data = json.decode(response);
    _allVoters = data.map((json) => Voter.fromJson(json)).toList();
    isLoading = false;
    applyFiltersAndSearch(); // Initial load
  }

  // The main filtering and searching logic
  void applyFiltersAndSearch({String? query, Map<String, dynamic>? filters}) {
    _searchQuery = query ?? _searchQuery;
    _activeFilters = filters ?? _activeFilters;
    _currentPage = 0; // Reset pagination
    _filteredVoters = [];

    // This gets the full list of voters that match the current filters and search
    List<Voter> matchingVoters = _allVoters.where(_passesFilters).toList();
    
    // Load the first page
    int end = _pageSize > matchingVoters.length ? matchingVoters.length : _pageSize;
    _filteredVoters.addAll(matchingVoters.sublist(0, end));

    notifyListeners();
  }

  // Lazy loading function
  void loadMore() {
    _currentPage++;
    List<Voter> matchingVoters = _allVoters.where(_passesFilters).toList();
    
    int start = _currentPage * _pageSize;
    int end = start + _pageSize;

    if (start >= matchingVoters.length) {
      // No more items to load
      return;
    }

    if (end > matchingVoters.length) {
      end = matchingVoters.length;
    }
    
    _filteredVoters.addAll(matchingVoters.sublist(start, end));
    notifyListeners();
  }

  // Helper to check if a single voter passes all active filters and search
  bool _passesFilters(Voter voter) {
    // Check search query
    bool matchesSearch = _searchQuery.isEmpty || voter.name.toLowerCase().contains(_searchQuery.toLowerCase());
    
    // Check filters
    bool matchesVillage = _activeFilters['village'] == null || voter.village == _activeFilters['village'];
    bool matchesPartNo = _activeFilters['partNo'] == null || voter.partNo == _activeFilters['partNo'];
    
    return matchesSearch && matchesVillage && matchesPartNo;
  }

  // Get unique values for filter dropdowns
  List<String> getUniqueVillages() {
    return _allVoters.map((v) => v.village).toSet().toList()..sort();
  }

  List<String> getUniquePartNos() {
    return _allVoters.map((v) => v.partNo).toSet().toList()..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
  }

  void toggleVotedStatus(String voterId) {
    final voterIndex = _allVoters.indexWhere((v) => v.id == voterId);
    if (voterIndex != -1) {
      _allVoters[voterIndex].hasVoted = !_allVoters[voterIndex].hasVoted;
      notifyListeners();
    }
  }
}