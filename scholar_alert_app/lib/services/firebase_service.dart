import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/application_model.dart';
import '../models/scholarship_model.dart';

// Service class handling all Firebase interactions (Auth, Firestore)
class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==========================================
  // AUTHENTICATION METHODS
  // ==========================================

  // Registers a new user and creates their profile document in Firestore
  Future<UserCredential?> signUp(String email, String password, Map<String, dynamic> userData) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (userCredential.user != null) {
        // Store extra user details (name, phone, etc.) in 'users' collection
        await _db.collection('users').doc(userCredential.user!.uid).set({
          'email': email,
          ...userData,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return userCredential;
    } catch (e) { rethrow; }
  }

  // Logs in an existing user
  Future<UserCredential?> logIn(String email, String password) async => 
      await _auth.signInWithEmailAndPassword(email: email, password: password);

  // Signs out the current user
  Future<void> logOut() async => await _auth.signOut();

  // ==========================================
  // PROFILE METHODS
  // ==========================================

  // Returns a real-time stream of the current user's profile data
  Stream<DocumentSnapshot>? getUserData() {
    final user = _auth.currentUser;
    return user == null ? null : _db.collection('users').doc(user.uid).snapshots();
  }

  // Updates existing user profile data
  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user != null) await _db.collection('users').doc(user.uid).set(data, SetOptions(merge: true));
  }

  // ==========================================
  // SCHOLARSHIP METHODS
  // ==========================================

  // Fetches a real-time list of all available scholarships
  Stream<List<Scholarship>> getScholarships() {
    return _db.collection('scholarships').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Scholarship(
          title: data['title'] ?? 'No Title',
          category: data['category'] ?? 'General',
          description: data['description'] ?? '',
          deadline: (data['deadline'] as Timestamp).toDate(),
          funding: data['funding'] ?? '',
          eligibility: List<String>.from(data['eligibility'] ?? []),
          requirements: List<String>.from(data['requirements'] ?? []),
        );
      }).toList();
    });
  }

  // Initial seed method to populate database (Sanitizes IDs to prevent path errors)
  Future<void> seedScholarships(List<Scholarship> scholarships) async {
    final batch = _db.batch();
    for (var scholarship in scholarships) {
      // Replace '/' with '-' because Firestore IDs cannot contain slashes
      String docId = scholarship.title.replaceAll('/', '-');
      var docRef = _db.collection('scholarships').doc(docId);
      batch.set(docRef, scholarship.toMap());
    }
    await batch.commit();
  }

  // ==========================================
  // APPLICATION METHODS (CRUD)
  // ==========================================

  // Submits a new scholarship application for the current user
  Future<void> addApplication(Scholarship scholarship, Map<String, dynamic> formData) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _db.collection('applications').add({
      'userId': user.uid,
      'scholarshipTitle': scholarship.title,
      'scholarshipCategory': scholarship.category,
      'applicationDate': FieldValue.serverTimestamp(),
      'status': 'Pending', // Initial status is always Pending
      'formData': formData,
    });
  }

  // Fetches real-time list of applications belonging ONLY to the logged-in user
  Stream<List<Application>> getApplications() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);
    return _db.collection('applications').where('userId', isEqualTo: user.uid).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Application(
          id: doc.id,
          scholarship: Scholarship(
            title: data['scholarshipTitle'] ?? 'Unknown',
            category: data['scholarshipCategory'] ?? 'General',
            description: '', 
            deadline: DateTime.now(), 
            funding: '', 
            eligibility: [], 
            requirements: [],
          ),
          applicationDate: data['applicationDate'] != null ? (data['applicationDate'] as Timestamp).toDate() : DateTime.now(),
          status: _parseStatus(data['status']),
        );
      }).toList();
    });
  }

  // Updates a previously submitted application
  Future<void> updateApplication(String id, Map<String, dynamic> data) async => 
      await _db.collection('applications').doc(id).update(data);

  // Permanently deletes an application from the database
  Future<void> deleteApplication(String id) async => 
      await _db.collection('applications').doc(id).delete();

  // ==========================================
  // DOCUMENT VAULT METHODS (CRUD)
  // ==========================================

  // Fetches all documents uploaded to the user's vault
  Stream<List<Map<String, dynamic>>> getDocuments() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);
    return _db.collection('vault').where('userId', isEqualTo: user.uid).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Adds a new file reference to the Document Vault
  Future<void> addDocument(String name) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _db.collection('vault').add({
        'userId': user.uid,
        'name': name,
        'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });
    }
  }

  // Removes a file reference from the vault
  Future<void> deleteDocument(String id) async => await _db.collection('vault').doc(id).delete();

  // Internal helper to map String status from DB to App Enum
  ApplicationStatus _parseStatus(String? status) {
    if (status == 'Approved') return ApplicationStatus.Approved;
    if (status == 'Rejected') return ApplicationStatus.Rejected;
    return ApplicationStatus.Pending;
  }
}
