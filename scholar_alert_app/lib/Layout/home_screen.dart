import 'package:flutter/material.dart';
import 'package:scholar_alert_app/models/scholarship_model.dart';
import 'package:scholar_alert_app/widgets/scholarship_card.dart';

// The central hub of the application where users discover scholarships
class HomeScreen extends StatefulWidget {
  final List<Scholarship> scholarships; // Live list of available scholarships
  final Function(Scholarship) onToggleSaved; // Logical callback for bookmarking
  final Function(Scholarship) onSubmit; // Logical callback for initiating an application

  const HomeScreen({
    super.key,
    required this.scholarships,
    required this.onToggleSaved,
    required this.onSubmit,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All'; // State to manage current category filtering

  @override
  Widget build(BuildContext context) {
    // Dynamic filtering logic to render only matching scholarships
    final filteredScholarships = _selectedFilter == 'All'
        ? widget.scholarships
        : widget.scholarships.where((s) => s.category == _selectedFilter).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5), // Global light purple background theme
      body: Column(
        children: [
          _buildHeader(), // Stylized top bar with branding and search
          _buildFilterChips(), // Category selection interface
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              itemCount: filteredScholarships.length,
              itemBuilder: (context, index) {
                final scholarship = filteredScholarships[index];
                // Render individual summary cards for each scholarship
                return ScholarshipCard(
                  scholarship: scholarship, 
                  onToggleSaved: widget.onToggleSaved, 
                  onSubmit: widget.onSubmit
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the top branding container with university details and search bar
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB39DDB), Color(0xFF8E24AA)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Row containing university logo and app name
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Colors.black,
                child: Icon(Icons.school, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ScholarAlert',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'University Malaysia Terengganu',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search functionality for finding specific scholarships by title
          TextField(
            decoration: InputDecoration(
              hintText: 'Search scholarships...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: const Icon(Icons.mic, color: Colors.grey),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds selectable chips to filter the list by fund type
  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        alignment: WrapAlignment.center,
        children: ['All', 'Student Fund', 'Asnaf Fund']
            .map((filter) => ChoiceChip(
                  label: Text(filter),
                  selected: _selectedFilter == filter,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = filter);
                    }
                  },
                ))
            .toList(),
      ),
    );
  }
}
