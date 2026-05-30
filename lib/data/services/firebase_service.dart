import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Singleton wrapper around Firebase instances.
class FirebaseService {
  FirebaseService._internal();
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;

  // Collection references
  CollectionReference<Map<String, dynamic>> get usersCollection =>
      firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get reportsCollection =>
      firestore.collection('emergency_reports');

  // Storage references
  Reference get reportImagesRef => storage.ref().child('report_images');

  /// Returns currently authenticated Firebase user.
  User? get currentFirebaseUser => auth.currentUser;

  /// Stream of auth state changes.
  Stream<User?> get authStateChanges => auth.authStateChanges();
}
