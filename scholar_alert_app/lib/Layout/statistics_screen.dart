import 'package:flutter/material.dart';
import 'package:scholar_alert_app/models/application_model.dart';

class StatisticsScreen extends StatelessWidget {
  final List<Application> applications;

  const StatisticsScreen({super.key, required this.applications});

  @override
  Widget build(BuildContext context) {
    int total = applications.length;
    int pending = applications.where((a) => a.status == ApplicationStatus.Pending).length;
    int approved = applications.where((a) => a.status == ApplicationStatus.Approved).length;
    int rejected = applications.where((a) => a.status == ApplicationStatus.Rejected).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Insights'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB39DDB), Color(0xFF8E24AA)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard('Total\nApplied', total.toString(), Colors.blue),
                const SizedBox(width: 16),
                _buildStatCard('Pending\nReview', pending.toString(), Colors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatCard('Successful\nApplications', approved.toString(), Colors.green),
                const SizedBox(width: 16),
                _buildStatCard('Not\nSuccessful', rejected.toString(), Colors.red),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Insights', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildInsightItem(
              Icons.trending_up,
              'Success Rate',
              total == 0 ? '0%' : '${((approved / total) * 100).toStringAsFixed(1)}%',
              'Keep improving your profile!',
            ),
            _buildInsightItem(
              Icons.timer,
              'Avg. Response Time',
              '5-7 Days',
              'Estimated based on current processing speed.',
            ),
            _buildInsightItem(
              Icons.folder_special,
              'Recommended for you',
              '3 New',
              'Based on your CGPA and background.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String title, String value, String sub) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.purple.shade50, child: Icon(icon, color: Colors.purple)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub),
        trailing: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple)),
      ),
    );
  }
}
