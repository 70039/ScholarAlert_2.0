import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_alert_app/services/firebase_service.dart';

// UI for students to modify their personal and academic profile details
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>(); // Key used for overall form validation
  
  // Text controllers to capture and manage user input
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cgpaController = TextEditingController();
  final _facultyController = TextEditingController();
  final _yearController = TextEditingController();
  
  final FirebaseService _firebaseService = FirebaseService();
  bool _isInitialLoad = true; // Prevents StreamBuilder from overwriting local changes while typing

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          // Gradient header matching the application theme
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB39DDB), Color(0xFF8E24AA)],
            ),
          ),
        ),
      ),
      // Listen to real-time data from Firestore to pre-fill the form
      body: StreamBuilder<DocumentSnapshot>(
        stream: _firebaseService.getUserData(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists && _isInitialLoad) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            _nameController.text = data['name'] ?? '';
            _phoneController.text = data['phone'] ?? '';
            _cgpaController.text = data['cgpa'] ?? '';
            _facultyController.text = data['faculty'] ?? '';
            _yearController.text = data['year'] ?? '';
            _isInitialLoad = false;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile Information',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  // Render input fields with consistent underlined styling
                  _buildTextField(_nameController, 'Full Name', Icons.person),
                  const SizedBox(height: 16),
                  _buildTextField(_phoneController, 'Phone Number', Icons.phone),
                  const SizedBox(height: 16),
                  _buildTextField(_facultyController, 'Faculty', Icons.school),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_yearController, 'Year of Study', Icons.calendar_today)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextField(_cgpaController, 'CGPA', Icons.grade, keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // Button to trigger the Firebase update process
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          await _firebaseService.updateProfile({
                            'name': _nameController.text.trim(),
                            'phone': _phoneController.text.trim(),
                            'cgpa': _cgpaController.text.trim(),
                            'faculty': _facultyController.text.trim(),
                            'year': _yearController.text.trim(),
                          });
                          if (mounted) {
                            Navigator.pop(context); // Return to profile screen
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profile Updated Successfully')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Reusable method to build stylized underlined text input fields
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.purple),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  labelText: label,
                  labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                  border: InputBorder.none, // Removes default Material border
                ),
                validator: (v) => v!.isEmpty ? 'This field is required' : null,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
