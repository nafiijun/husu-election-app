import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _firebaseUser;
  AppUser? _appUser;
  bool _isLoading = false;
  String? _error;

  User? get firebaseUser => _firebaseUser;
  AppUser? get appUser => _appUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isEmailVerified => true; // Bypassed per user request
  bool get isAdmin => _appUser?.isAdmin ?? false;

  // Legacy getter kept for backward compatibility
  Map<String, dynamic>? get userData => _appUser == null
      ? null
      : {
          'name': _appUser!.name,
          'email': _appUser!.email,
          'role': _appUser!.role,
          'studentId': _appUser!.studentId,
          'isVerified': _appUser!.isVerified,
        };

  // Legacy getter
  User? get user => _firebaseUser;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _firebaseUser = user;
      if (user != null) {
        _loadUserData();
      } else {
        _appUser = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData() async {
    if (_firebaseUser == null) return;
    try {
      final doc =
          await _firestore.collection('users').doc(_firebaseUser!.uid).get();
      if (doc.exists) {
        _appUser = AppUser.fromMap(doc.id, doc.data()!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  // ─── Sign In ────────────────────────────────────────────────────────────────
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred.';
      _setLoading(false);
      return false;
    }
  }

  // ─── Register ───────────────────────────────────────────────────────────────
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String studentId,
  }) async {
    _setLoading(true);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user profile to Firestore
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name,
        'email': email,
        'studentId': studentId,
        'role': 'voter',
        'isVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Send verification email
      await credential.user!.sendEmailVerification();

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Registration failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  // ─── Forgot Password ────────────────────────────────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code, e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Failed to send reset email.';
      _setLoading(false);
      return false;
    }
  }

  // ─── Resend Verification Email ──────────────────────────────────────────────
  Future<bool> resendVerificationEmail() async {
    try {
      await _firebaseUser?.sendEmailVerification();
      return true;
    } catch (e) {
      _error = 'Failed to send verification email.';
      notifyListeners();
      return false;
    }
  }

  // ─── Reload (check email verified) ─────────────────────────────────────────
  Future<void> reloadUser() async {
    await _firebaseUser?.reload();
    _firebaseUser = _auth.currentUser;
    notifyListeners();
  }

  // ─── Sign Out ───────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _appUser = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────
  String? getUserRole() => _appUser?.role;
  bool hasRole(String role) => _appUser?.role == role;
  bool canVote() => _appUser?.isVoter ?? false;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }

  String _authError(String code, String? message) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return message ?? 'Authentication failed.';
    }
  }
}
