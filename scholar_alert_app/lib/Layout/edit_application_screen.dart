import 'package:flutter/material.dart';
import 'package:scholar_alert_app/models/application_model.dart';

// Screen allowing students to update their submitted scholarship application
class EditApplicationScreen extends StatefulWidget {
  final Application application; // The existing application data to be edited

  const EditApplicationScreen({super.key, required this.application});

  @override
  State<EditApplicationScreen> createState() => _EditApplicationScreenState();
}

class _EditApplicationScreenState extends State<EditApplicationScreen> {
  final _formKey = GlobalKey<FormState>(); // Key for form validation
  late TextEditingController _reasonController; // Controller for the statement of purpose field

  @override
  void initState() {
    super.initState();
    // Initialize the controller with existing data (if applicable)
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    // Clean up controller when the widget is removed
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Application'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          // Unified purple gradient header
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB39DDB), Color(0xFF8E24AA)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Display the title of the scholarship being edited
              Text(
                widget.application.scholarship.title,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              // Display the category (e.g., Student Fund)
              Text(
                widget.application.scholarship.category,
                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 24),
              // Section for the personal statement
              const Text('Reason for Applying', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonController,
                maxLines: 8, // Large text area for statement of purpose
                decoration: InputDecoration(
                  hintText: 'Update your statement of purpose...',
                  contentPadding: const EdgeInsets.all(16),
                  // Styled border matching the app theme
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.grey, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Button to save changes to Firebase (Update logic happens here)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Implement actual update call to FirebaseService
                    Navigator.pop(context); // Return to previous screen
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
      ),
    );
  }
}
