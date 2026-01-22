import 'package:flutter/material.dart';
import 'package:scholar_alert_app/models/scholarship_model.dart';
import 'package:scholar_alert_app/widgets/common_header.dart';
import 'package:scholar_alert_app/widgets/scholarship_card.dart';

class SavedScholarshipsScreen extends StatelessWidget {
  final List<Scholarship> scholarships;
  final Function(Scholarship) onToggleSaved;
  final Function(Scholarship) onSubmit;

  const SavedScholarshipsScreen({
    super.key,
    required this.scholarships,
    required this.onToggleSaved,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final savedScholarships = scholarships.where((s) => s.isSaved).toList();

    return Scaffold(
      appBar: const CommonHeader(),
      backgroundColor: const Color(0xFFF3E5F5),
      body: savedScholarships.isEmpty
          ? _buildEmptyState()
          : _buildSavedList(savedScholarships),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('No Scholarship found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Bookmark scholarship for easy access', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedList(List<Scholarship> savedScholarships) {
    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: savedScholarships.length,
      itemBuilder: (context, index) {
        final scholarship = savedScholarships[index];
        return ScholarshipCard(
          scholarship: scholarship,
          onToggleSaved: onToggleSaved,
          onSubmit: onSubmit,
        );
      },
    );
  }
}
