import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_alert_app/models/application_model.dart';
import 'package:scholar_alert_app/services/firebase_service.dart';
import 'package:scholar_alert_app/widgets/common_header.dart';

// The ProfileScreen serves as the user's personal dashboard, displaying their
// academic profile, quick links to settings, and an overview of their application statistics.
class ProfileScreen extends StatelessWidget {
  final List<Application> applications; // List of applications to calculate statistics
  final FirebaseService _firebaseService = FirebaseService();

  ProfileScreen({super.key, required this.applications});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonHeader(), // Standardized app header
      backgroundColor: const Color(0xFFF3E5F5), // Light purple background theme
      body: StreamBuilder<DocumentSnapshot>(
        // Listen to real-time updates for the current user's profile data
        stream: _firebaseService.getUserData(),
        builder: (context, userSnapshot) {
          Map<String, dynamic>? userData;
          if (userSnapshot.hasData && userSnapshot.data!.exists) {
            userData = userSnapshot.data!.data() as Map<String, dynamic>;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Main profile card with personal and academic details
                        _buildProfileInfo(context, userData),
                        const SizedBox(height: 24),
                        
                        // Header for the statistics section with navigation to insights
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSectionTitle('Statistics'),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/statistics', arguments: applications),
                              child: const Text('View Insights'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Quick-view summary of application statuses
                        _buildStatisticsSummary(context),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Builds the primary profile information card
  Widget _buildProfileInfo(BuildContext context, Map<String, dynamic>? userData) {
    // Fallback values if data is still loading or missing
    final name = userData?['name'] ?? 'Loading...';
    final matric = userData?['matric'] ?? 'S00000';
    final email = userData?['email'] ?? 'Loading email...';
    final phone = userData?['phone'] ?? '000-0000000';
    final faculty = userData?['faculty'] ?? 'Faculty not set';
    final year = userData?['year'] ?? 'Year not set';
    final cgpa = userData?['cgpa'] ?? '0.00';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Header section: Avatar + Name + Matric
          Row(
            children: [
              const Icon(Icons.person_outline, size: 40, color: Colors.purple),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name, 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(matric, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
          const Divider(height: 32),
          
          // Contact and academic rows
          _buildInfoRow(Icons.email_outlined, email),
          _buildInfoRow(Icons.phone_outlined, phone),
          _buildInfoRow(Icons.school_outlined, faculty),
          const SizedBox(height: 16),
          
          // Year and CGPA highlight boxes
          Row(
            children: [
              _buildStatsCard('Year', year, Colors.blue.shade50),
              const SizedBox(width: 12),
              _buildStatsCard('CGPA', cgpa, Colors.green.shade50),
            ],
          ),
          const SizedBox(height: 16),
          
          // Navigation button to Edit Profile
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/edit_profile'),
              icon: const Icon(Icons.edit, color: Colors.white, size: 18),
              label: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          // Navigation button to Document Vault
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/vault'),
              icon: const Icon(Icons.folder_shared, size: 18),
              label: const Text('Document Vault'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.purple,
                side: const BorderSide(color: Colors.purple),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable row for profile contact information
  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14), overflow: TextOverflow.visible)),
        ],
      ),
    );
  }

  // Reusable card for highlighting specific academic stats (Year/CGPA)
  Widget _buildStatsCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  // Standard section title styling
  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  // Calculates and displays a summary of current application progress
  Widget _buildStatisticsSummary(BuildContext context) {
    // Tally applications by their current status
    int pending = applications.where((a) => a.status == ApplicationStatus.Pending).length;
    int approved = applications.where((a) => a.status == ApplicationStatus.Approved).length;
    int rejected = applications.where((a) => a.status == ApplicationStatus.Rejected).length;

    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/statistics', arguments: applications),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(pending.toString(), 'Pending', Colors.orange),
            _buildStatItem(approved.toString(), 'Approved', Colors.green),
            _buildStatItem(rejected.toString(), 'Rejected', Colors.red),
          ],
        ),
      ),
    );
  }

  // Helper widget for individual stat items in the summary card
  Widget _buildStatItem(String count, String label, Color color) {
    return Column(
      children: [
        Text(count, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}
