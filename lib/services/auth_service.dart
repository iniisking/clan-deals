// ignore_for_file: avoid_returning_null_for_void

import 'package:clan_test/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoURL;
  AppUser({
    required this.uid,
    this.email,
    this.displayName,
    this.phoneNumber,
    this.photoURL,
  });
}

class AuthService {
  AppUser? _currentUser;

  Future<AppUser?> signInWithEmail(String email, String password) async {
    try {
      _currentUser = AppUser(
        uid: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: 'User',
      );
      return _currentUser;
    } catch (e) {
      AppLogger.error('Error signing in with email', e);
      return null;
    }
  }

  Future<AppUser?> registerWithEmail(
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    try {
      _currentUser = AppUser(
        uid: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: '$firstName $lastName',
      );
      return _currentUser;
    } catch (e) {
      AppLogger.error('Error registering with email', e);
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      _currentUser = null;
    } catch (e) {
      AppLogger.error('Error signing out', e);
    }
  }

  Stream<AppUser?> get user => Stream.value(_currentUser);

  AppUser? get currentUser => _currentUser;

  static const String _guestUidKey = 'guest_uid';

  Future<String> getEffectiveUid() async {
    if (_currentUser != null) return _currentUser!.uid;
    final prefs = await SharedPreferences.getInstance();
    var uid = prefs.getString(_guestUidKey);
    if (uid == null || uid.isEmpty) {
      uid = 'guest_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(_guestUidKey, uid);
    }
    return uid;
  }
}
