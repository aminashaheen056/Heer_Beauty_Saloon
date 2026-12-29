import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// User roles supported by HEER Beauty Saloon.
/// Note: Receptionist role is intentionally excluded.
class UserRoles {
  UserRoles._();

  static const String customer = 'customer';
  static const String owner = 'owner';
  static const String admin = 'admin'; // Admin / Manager
  static const String staff = 'staff'; // Staff / Beautician

  static const List<String> privileged = [owner, admin, staff];

  static bool isOwner(String role) => role == owner;

  static bool isStaffOrAbove(String role) =>
      role == owner || role == admin || role == staff;

  static bool isAdminOrOwner(String role) => role == owner || role == admin;

  static String label(String role) {
    switch (role) {
      case owner:
        return 'Owner';
      case admin:
        return 'Admin / Manager';
      case staff:
        return 'Staff / Beautician';
      default:
        return 'Customer';
    }
  }
}

/// Result of authentication operations.
class AuthResult {
  final bool success;
  final String? errorMessage;
  final String? role;

  const AuthResult.ok({this.role})
      : success = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage)
      : success = false,
        role = null;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  String get uid => _auth.currentUser?.uid ?? '';

  String get displayName {
    final user = _auth.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Guest';
  }

  String get email => _auth.currentUser?.email ?? '';

  String normalizeRole(String? raw) {
    final value = raw?.trim().toLowerCase() ?? '';
    if (value == 'owner') return UserRoles.owner;
    if (value == 'admin' || value == 'admin/manager') return UserRoles.admin;
    if (value == 'staff' || value == 'staff/beautician') return UserRoles.staff;
    return UserRoles.customer;
  }

  /// Saves or updates the user profile document in Firestore `users/{uid}`.
  /// Customers are always created with `role: 'customer'`.
  Future<void> _saveUserProfile({
    required User user,
    required String fullName,
    String role = UserRoles.customer,
  }) async {
    final docRef = _usersRef.doc(user.uid);
    final existing = await docRef.get();
    if (existing.exists) {
      await docRef.update({
        'fullName': fullName.trim(),
        'email': (user.email ?? '').trim().toLowerCase(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.set({
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': (user.email ?? '').trim().toLowerCase(),
        'role': role,
        'phone': '',
        'address': '',
        'blocked': false,
        'notificationsEnabled': true,
        'favouriteServices': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Fetches the current user's role from Firestore (`users/{uid}`).
  Future<String> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return UserRoles.customer;
    try {
      final doc = await _usersRef.doc(user.uid).get();
      if (!doc.exists) return UserRoles.customer;
      return normalizeRole(doc.data()?['role'] as String?);
    } on FirebaseException catch (e) {
      debugPrint('getCurrentUserRole failed: ${e.code} ${e.message}');
      return UserRoles.customer;
    } catch (_) {
      return UserRoles.customer;
    }
  }

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _usersRef.doc(user.uid).get();
    return doc.data();
  }

  /// Updates the current user's Firestore profile and Firebase Auth display name.
  Future<AuthResult> updateOwnProfile({
    required String fullName,
    required String phone,
    required String address,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      return const AuthResult.failure('Please log in first.');
    }
    try {
      await user.updateDisplayName(fullName.trim());
      await _usersRef.doc(user.uid).set({
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();
      return const AuthResult.ok();
    } on FirebaseException catch (e) {
      return AuthResult.failure(e.message ?? 'Could not update profile.');
    } catch (_) {
      return const AuthResult.failure('Could not update profile.');
    }
  }

  // SIGN UP (Customer registration)
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        await _saveUserProfile(
          user: user,
          fullName: name.trim(),
          role: UserRoles.customer,
        );
        await user.reload();
      }

      return const AuthResult.ok(role: UserRoles.customer);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyMessage(e));
    } on FirebaseException catch (e) {
      return AuthResult.failure(
        e.message ?? 'Could not save user profile. Please try again.',
      );
    } catch (_) {
      return const AuthResult.failure(
        'Something went wrong. Please try again.',
      );
    }
  }

  // LOGIN (Routes based on Firestore role and checks blocked status)
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        final doc = await _usersRef.doc(user.uid).get();
        if (!doc.exists) {
          await _saveUserProfile(
            user: user,
            fullName: user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : (user.email?.split('@').first ?? 'Customer'),
            role: UserRoles.customer,
          );
        } else if (doc.data()?['blocked'] == true) {
          await _auth.signOut();
          return const AuthResult.failure(
            'Your account has been deactivated or blocked. Please contact salon management.',
          );
        }
      }

      final role = await getCurrentUserRole();
      return AuthResult.ok(role: role);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyMessage(e));
    } on FirebaseException catch (e) {
      return AuthResult.failure(
        'Firestore [${e.code}]: ${e.message ?? 'Could not verify user profile.'}',
      );
    } catch (_) {
      return const AuthResult.failure(
        'Something went wrong. Please try again.',
      );
    }
  }

  // ADMIN / OWNER LOGIN (Firebase Auth + Owner or Admin/Manager role)
  Future<AuthResult> adminLogin({
    required String email,
    required String password,
  }) async {
    final result = await login(email: email, password: password);
    if (!result.success) return result;

    final role = result.role ?? UserRoles.customer;
    if (!UserRoles.isAdminOrOwner(role)) {
      await _auth.signOut();
      return const AuthResult.failure(
        'Access denied. This account does not have Owner or Admin/Manager privileges.',
      );
    }
    return AuthResult.ok(role: role);
  }

  // STAFF / ADMIN / OWNER LOGIN (Firebase Auth + Firestore Role Check)
  Future<AuthResult> staffLogin({
    required String email,
    required String password,
  }) async {
    final result = await login(email: email, password: password);
    if (!result.success) return result;

    final role = result.role ?? UserRoles.customer;
    if (!UserRoles.isStaffOrAbove(role)) {
      await _auth.signOut();
      return const AuthResult.failure(
        'Access denied. This account does not have Owner, Admin/Manager, or Staff privileges.',
      );
    }
    return AuthResult.ok(role: role);
  }

  // CHANGE PASSWORD (Firebase Auth)
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final userEmail = user?.email;
    if (user == null || userEmail == null) {
      return const AuthResult.failure('No authenticated user found.');
    }
    try {
      final cred = EmailAuthProvider.credential(
        email: userEmail,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyMessage(e));
    } catch (_) {
      return const AuthResult.failure('Could not update password.');
    }
  }

  // FORGOT PASSWORD
  Future<AuthResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const AuthResult.ok();
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyMessage(e));
    } catch (_) {
      return const AuthResult.failure(
        'Something went wrong. Please try again.',
      );
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  String _friendlyMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please login.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Incorrect email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network request failed. Check your internet connection.';
      case 'operation-not-allowed':
        return 'Email/Password authentication is not enabled in Firebase.';
      case 'configuration-not-found':
        return 'Firebase Authentication configuration was not found.';
      case 'api-key-not-valid':
      case 'invalid-api-key':
      case 'app-not-authorized':
        return 'Firebase configuration is incorrect.';
      case 'requires-recent-login':
        return 'Please login again to perform this operation.';
      default:
        return 'Authentication failed [${e.code}]: '
            '${e.message ?? 'Unknown Firebase error'}';
    }
  }
}
