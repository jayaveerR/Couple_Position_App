import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get user => _authService.currentUser;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Sign In logic
  Future<bool> signIn(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      await _authService.signIn(email, password);
      setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      setError(e.message ?? "An error occurred during sign in");
      setLoading(false);
      return false;
    } catch (e) {
      setError("An unexpected error occurred");
      setLoading(false);
      return false;
    }
  }

  // Sign Up logic
  Future<bool> signUp(String email, String password) async {
    setLoading(true);
    setError(null);
    try {
      await _authService.signUp(email, password);
      setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      setError(e.message ?? "An error occurred during sign up");
      setLoading(false);
      return false;
    } catch (e) {
      setError("An unexpected error occurred");
      setLoading(false);
      return false;
    }
  }

  // Sign Out logic
  Future<void> signOut() async {
    await _authService.signOut();
    notifyListeners();
  }

  // Password Reset logic
  Future<bool> sendPasswordReset(String email) async {
    setLoading(true);
    setError(null);
    try {
      await _authService.sendPasswordResetEmail(email);
      setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      setError(e.message ?? "An error occurred during password reset");
      setLoading(false);
      return false;
    } catch (e) {
      setError("An unexpected error occurred");
      setLoading(false);
      return false;
    }
  }
}
