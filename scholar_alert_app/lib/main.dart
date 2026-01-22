import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/intl.dart';
import 'package:scholar_alert_app/models/scholarship_model.dart';
import 'package:scholar_alert_app/models/application_model.dart';

// Import layout screens
import 'Layout/splash_screen.dart';
import 'Layout/login_screen.dart';
import 'Layout/signup_screen.dart';
import 'Layout/home_screen.dart';
import 'Layout/profile_screen.dart';
import 'Layout/application_form_screen.dart';
import 'Layout/scholarship_details_screen.dart';
import 'Layout/edit_application_screen.dart';
import 'Layout/view_application_screen.dart';
import 'Layout/document_vault_screen.dart';
import 'Layout/statistics_screen.dart';
import 'Layout/edit_profile_screen.dart';

// Import services and styles
import 'services/firebase_service.dart';
import 'styles/app_styles.dart';

void main() async {
  // Ensure Flutter framework is initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase connection
  await Firebase.initializeApp();
  
  runApp(const ScholarAlertApp());
}

// Root Widget of the application
class ScholarAlertApp extends StatelessWidget {
  const ScholarAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScholarAlert',
      debugShowCheckedModeBanner: false,
      theme: AppStyles.theme, // Applying global theme from app_styles.dart
      initialRoute: '/', // App starts at the Splash Screen
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainScreen(),
        '/vault': (context) => const DocumentVaultScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
      },
      // Handling dynamic navigation with arguments
      onGenerateRoute: (settings) {
        // Navigation to Application Form with scholarship data
        if (settings.name == '/apply') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => ApplicationFormScreen(
              scholarship: args['scholarship'],
              onSubmit: args['onSubmit'],
            ),
          );
        }
        // Navigation to Scholarship Details
        if (settings.name == '/details') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => ScholarshipDetailsScreen(
              scholarship: args['scholarship'],
              onSubmit: args['onSubmit'],
            ),
          );
        }
        // Navigation to Edit submitted Application
        if (settings.name == '/edit_application') {
          final application = settings.arguments as Application;
          return MaterialPageRoute(
            builder: (context) => EditApplicationScreen(application: application),
          );
        }
        // Navigation to View submitted Application details
        if (settings.name == '/view_application') {
          final application = settings.arguments as Application;
          return MaterialPageRoute(
            builder: (context) => ViewApplicationScreen(application: application),
          );
        }
        // Navigation to Application Insights/Statistics
        if (settings.name == '/statistics') {
          final apps = settings.arguments as List<Application>;
          return MaterialPageRoute(
            builder: (context) => StatisticsScreen(applications: apps),
          );
        }
        return null;
      },
    );
  }
}

// Main Navigation Controller (Handles Bottom Navigation Bar)
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; // Tracks active tab
  final FirebaseService _firebaseService = FirebaseService();

  // Logic to toggle bookmark/save status of a scholarship
  void _toggleSavedStatus(Scholarship scholarship) {
    setState(() {
      scholarship.isSaved = !scholarship.isSaved;
    });
  }

  // Logic to handle formal application submission to Firebase
  void _submitApplication(Scholarship scholarship) async {
    await _firebaseService.addApplication(scholarship, {}); 
  }

  @override
  Widget build(BuildContext context) {
    // Listen to real-time updates for user applications
    return StreamBuilder<List<Application>>(
      stream: _firebaseService.getApplications(),
      builder: (context, appSnapshot) {
        final applications = appSnapshot.data ?? [];
        
        // Listen to real-time updates for available scholarships
        return StreamBuilder<List<Scholarship>>(
          stream: _firebaseService.getScholarships(),
          builder: (context, scholarshipSnapshot) {
            final scholarships = scholarshipSnapshot.data ?? [];

            // List of screens corresponding to bottom nav icons
            final List<Widget> screens = [
              HomeScreen(
                scholarships: scholarships, 
                onToggleSaved: _toggleSavedStatus, 
                onSubmit: _submitApplication
              ),
              _buildApplicationsTab(applications), // Dedicated Applications list
              const DocumentVaultScreen(),
              ProfileScreen(applications: applications),
            ];

            return Scaffold(
              body: IndexedStack(index: _currentIndex, children: screens), // Keeps state alive when switching tabs
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
                selectedItemColor: Colors.purple,
                unselectedItemColor: Colors.grey,
                type: BottomNavigationBarType.fixed,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                  BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Applications'),
                  BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Vault'),
                  BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
                ],
              ),
            );
          }
        );
      }
    );
  }

  // Builds the "My Applications" screen within the main navigation
  Widget _buildApplicationsTab(List<Application> applications) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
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
      backgroundColor: const Color(0xFFF3E5F5),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Submitted Applications',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: applications.isEmpty 
              ? const Center(child: Text('No applications yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: applications.length,
                  itemBuilder: (context, index) => ApplicationStatusCard(
                    application: applications[index],
                    onDelete: () => _firebaseService.deleteApplication(applications[index].id!),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

// A reusable card widget to display the status of a specific application
class ApplicationStatusCard extends StatelessWidget {
  final Application application;
  final VoidCallback onDelete;

  const ApplicationStatusCard({super.key, required this.application, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  application.scholarship.title, 
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _getStatusChip(application.status), // Shows Pending/Approved/Rejected tag
            ],
          ),
          const SizedBox(height: 8),
          Text('Date: ${DateFormat('dd MMM yyyy').format(application.applicationDate)}', style: const TextStyle(color: Colors.grey)),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Withdraw Application Action
              TextButton.icon(
                onPressed: () => _showDeleteDialog(context),
                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                label: const Text('Withdraw', style: TextStyle(color: Colors.red, fontSize: 13)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
              ),
              const SizedBox(width: 8),
              // View Full Details Action
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/view_application', arguments: application),
                icon: const Icon(Icons.visibility_outlined, size: 16, color: Colors.blue),
                label: const Text('View', style: TextStyle(color: Colors.blue, fontSize: 13)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
              ),
              const SizedBox(width: 8),
              // Edit Submission Action
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/edit_application', arguments: application),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit', style: TextStyle(fontSize: 13)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 30)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Confirmation dialog before deleting an application
  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw'),
        content: const Text('Withdraw this application?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              onDelete();
              Navigator.pop(context);
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Helper method to create color-coded status tags
  Widget _getStatusChip(ApplicationStatus status) {
    Color color;
    switch (status) {
      case ApplicationStatus.Pending: color = Colors.orange; break;
      case ApplicationStatus.Approved: color = Colors.green; break;
      case ApplicationStatus.Rejected: color = Colors.red; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        status.toString().split('.').last,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
