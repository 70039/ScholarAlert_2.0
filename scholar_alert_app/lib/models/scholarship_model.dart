/// Blueprint for Scholarship data objects
class Scholarship {
  final String title;        // Name of the scholarship
  final String category;     // e.g., 'Student Fund' or 'Asnaf Fund'
  final String description;  // Detailed explanation of the fund
  final DateTime deadline;   // Closing date for applications
  final String funding;      // Amount or type of financial support
  final List<String> eligibility; // List of requirements to qualify
  final List<String> requirements; // List of documents needed
  bool isSaved;              // Tracks if user has bookmarked this locally

  Scholarship({
    required this.title,
    required this.category,
    required this.description,
    required this.deadline,
    required this.funding,
    required this.eligibility,
    required this.requirements,
    this.isSaved = false,
  });

  /// Converts the Scholarship object into a Map for Firebase Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'description': description,
      'deadline': deadline,
      'funding': funding,
      'eligibility': eligibility,
      'requirements': requirements,
    };
  }
}
