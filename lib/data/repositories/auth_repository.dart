import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthRepository {
  final FirebaseService _firebase;

  AuthRepository({FirebaseService? firebaseService})
      : _firebase = firebaseService ?? FirebaseService();

  Stream<User?> get authStateChanges => _firebase.authStateChanges;

  /// Sign in with email and password.
  Future<UserModel> signIn(String email, String password) async {
    try {
      final credential = await _firebase.auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw Exception('Sign-in failed: no user returned.');
      return await _getUserFromFirestore(user.uid);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    }
  }

  /// Register a new user, create Auth account and Firestore user doc.
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final credential =
          await _firebase.auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw Exception('Registration failed: no user returned.');

      final userModel = UserModel(
        uid: user.uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phoneNumber: phone.trim(),
        role: 'citizen',
        createdAt: DateTime.now(),
      );

      await _firebase.usersCollection
          .doc(user.uid)
          .set(userModel.toJson());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    }
  }

  /// Sign out current user.
  Future<void> signOut() async {
    await _firebase.auth.signOut();
  }

  /// Fetch current user's UserModel from Firestore.
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebase.currentFirebaseUser;
    if (firebaseUser == null) return null;
    try {
      return await _getUserFromFirestore(firebaseUser.uid);
    } catch (_) {
      return null;
    }
  }

  Future<UserModel> _getUserFromFirestore(String uid) async {
    final doc = await _firebase.usersCollection.doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('User profile not found in database.');
    }
    return UserModel.fromJson(doc.data()!);
  }

  String _mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
