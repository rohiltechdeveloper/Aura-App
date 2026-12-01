import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool success;
  final CustomerProfile? user;
  final bool isNewUser;
  final bool cancelled;
  final String? error;
  final String? code;

  const AuthResult({
    required this.success,
    this.user,
    this.isNewUser = false,
    this.cancelled = false,
    this.error,
    this.code,
  });
}

class PhoneOtpSendResult {
  final bool success;
  final String? verificationId;
  final int? resendToken;
  final bool autoVerified;
  final CustomerProfile? user;
  final String? error;

  const PhoneOtpSendResult({
    required this.success,
    this.verificationId,
    this.resendToken,
    this.autoVerified = false,
    this.user,
    this.error,
  });
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '661416561997-o1gaq6qu08thga7s9v69td9arjnen5ur.apps.googleusercontent.com',
    scopes: ['email', 'profile'],
  );

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  static bool validateIndianMobile(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return RegExp(r'^[6-9]\d{9}$').hasMatch(digits);
    }
    if (digits.length == 12 && digits.startsWith('91')) {
      return RegExp(r'^[6-9]\d{9}$').hasMatch(digits.substring(2));
    }
    return false;
  }

  static String formatE164(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
    final tail = digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
    return '+91$tail';
  }

  static String maskPhoneNumber(String phone) {
    if (phone.isEmpty) return '';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final last10 = digits.substring(digits.length - 10);
      return '+91 ${last10.substring(0, 2)}••• •${last10.substring(6)}';
    }
    return phone;
  }

  Future<CustomerProfile?> getCustomerProfile(String uid) async {
    if (uid.isEmpty) return null;
    try {
      final snap = await _db.collection('users').doc(uid).get();
      if (snap.exists && snap.data() != null) {
        return CustomerProfile.fromMap(snap.id, snap.data()!);
      }
      return null;
    } catch (e) {
      print('Error reading customer profile: $e');
      return null;
    }
  }

  Future<CustomerProfile> createOrUpdateCustomerProfile(
    String uid,
    Map<String, dynamic> profileData, {
    bool isNew = false,
  }) async {
    final userRef = _db.collection('users').doc(uid);
    final existingSnap = await userRef.get();
    final existingData = existingSnap.data() ?? <String, dynamic>{};

    final Map<String, dynamic> merged = {
      'uid': uid,
      'id': uid,
      'name': profileData.containsKey('name')
          ? profileData['name']
          : (existingData['name'] ?? ''),
      'phone': profileData.containsKey('phone')
          ? profileData['phone']
          : (existingData['phone'] ?? ''),
      'email': profileData.containsKey('email')
          ? profileData['email']
          : (existingData['email'] ?? ''),
      'role': existingData['role'] ?? 'user',
      'photoURL': profileData.containsKey('photoURL')
          ? profileData['photoURL']
          : (existingData['photoURL'] ?? ''),
      'addresses': existingData['addresses'] ?? profileData['addresses'] ?? [],
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (isNew || !existingSnap.exists) {
      merged['createdAt'] = existingData['createdAt'] ?? FieldValue.serverTimestamp();
    }

    await userRef.set(merged, SetOptions(merge: true));

    final updatedSnap = await userRef.get();
    return CustomerProfile.fromMap(uid, updatedSnap.data() ?? merged);
  }

  Future<AuthResult> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const AuthResult(success: false, cancelled: true);
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        return const AuthResult(
          success: false,
          error: 'Google did not return an authentication token. Please verify your Google account setup.',
        );
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final fbUser = userCredential.user;
      if (fbUser == null) {
        return const AuthResult(success: false, error: 'Firebase authentication failed.');
      }

      CustomerProfile? profile = await getCustomerProfile(fbUser.uid);
      final isNewUser = profile == null;

      profile ??= await createOrUpdateCustomerProfile(
        fbUser.uid,
        {
          'name': fbUser.displayName ?? 'AURA Customer',
          'email': fbUser.email ?? '',
          'phone': fbUser.phoneNumber ?? '',
          'photoURL': fbUser.photoURL ?? '',
          'role': 'user',
          'addresses': <Map<String, dynamic>>[],
        },
        isNew: true,
      );

      return AuthResult(success: true, user: profile, isNewUser: isNewUser);
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_canceled') {
        return const AuthResult(success: false, cancelled: true);
      }
      if (e.code == 'network_error') {
        return const AuthResult(
          success: false,
          error: 'Network connection failed. Please check your internet connection.',
          code: 'network_error',
        );
      }
      if (e.code == 'sign_in_failed' || (e.message?.contains('10') ?? false)) {
        return const AuthResult(
          success: false,
          error:
              'Google Sign-In configuration error (Code 10). Ensure SHA-1 fingerprint and package name (com.auraclothing.app) are registered in Firebase Console.',
          code: '10',
        );
      }
      return AuthResult(
        success: false,
        error: e.message ?? 'Google Sign-In could not be completed.',
        code: e.code,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        error: _mapFirebaseAuthError(e),
        code: e.code,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  Future<PhoneOtpSendResult> sendPhoneOtp(
    String phoneNumber, {
    int? forceResendingToken,
  }) async {
    if (!validateIndianMobile(phoneNumber)) {
      return const PhoneOtpSendResult(
        success: false,
        error: 'Please enter a valid 10-digit Indian mobile number starting with 6, 7, 8, or 9.',
      );
    }

    final formatted = formatE164(phoneNumber);
    final completer = Completer<PhoneOtpSendResult>();

    await _auth.verifyPhoneNumber(
      phoneNumber: formatted,
      forceResendingToken: forceResendingToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final cred = await _auth.signInWithCredential(credential);
          final fbUser = cred.user;
          CustomerProfile? profile;
          if (fbUser != null) {
            profile = await getCustomerProfile(fbUser.uid);
            profile ??= await createOrUpdateCustomerProfile(
              fbUser.uid,
              {
                'phone': fbUser.phoneNumber ?? formatted,
                'name': fbUser.displayName ?? '',
                'role': 'user',
                'addresses': <Map<String, dynamic>>[],
              },
              isNew: true,
            );
          }
          if (!completer.isCompleted) {
            completer.complete(PhoneOtpSendResult(
              success: true,
              autoVerified: true,
              user: profile,
            ));
          }
        } catch (e) {
          if (!completer.isCompleted) {
            completer.complete(PhoneOtpSendResult(success: false, error: e.toString()));
          }
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.complete(PhoneOtpSendResult(
            success: false,
            error: _mapFirebaseAuthError(e),
          ));
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) {
          completer.complete(PhoneOtpSendResult(
            success: true,
            verificationId: verificationId,
            resendToken: resendToken,
          ));
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) {
          completer.complete(PhoneOtpSendResult(
            success: true,
            verificationId: verificationId,
          ));
        }
      },
    );

    return completer.future;
  }

  Future<AuthResult> confirmPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final cleanOtp = smsCode.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(cleanOtp)) {
      return const AuthResult(
        success: false,
        error: 'Please enter the complete 6-digit SMS verification code.',
      );
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: cleanOtp,
      );
      final userCred = await _auth.signInWithCredential(credential);
      final fbUser = userCred.user;
      if (fbUser == null) {
        return const AuthResult(success: false, error: 'Verification failed.');
      }

      CustomerProfile? profile = await getCustomerProfile(fbUser.uid);
      final isNewUser = profile == null;
      profile ??= await createOrUpdateCustomerProfile(
        fbUser.uid,
        {
          'phone': fbUser.phoneNumber ?? '',
          'name': fbUser.displayName ?? '',
          'role': 'user',
          'addresses': <Map<String, dynamic>>[],
        },
        isNew: true,
      );

      return AuthResult(success: true, user: profile, isNewUser: isNewUser);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> signInWithEmail(String email, String password) async {
    try {
      final res = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = res.user!;
      CustomerProfile? profile = await getCustomerProfile(fbUser.uid);
      profile ??= await createOrUpdateCustomerProfile(
        fbUser.uid,
        {
          'email': fbUser.email ?? email.trim(),
          'name': fbUser.displayName ?? email.split('@').first,
          'role': 'user',
          'addresses': <Map<String, dynamic>>[],
        },
        isNew: true,
      );
      return AuthResult(success: true, user: profile);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> registerCustomer({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String city = 'Chennai',
  }) async {
    try {
      final res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = res.user!;
      await fbUser.updateDisplayName(name.trim());

      final formattedPhone = phone.trim().isNotEmpty ? formatE164(phone) : '';
      final profile = await createOrUpdateCustomerProfile(
        fbUser.uid,
        {
          'name': name.trim(),
          'email': email.trim(),
          'phone': formattedPhone,
          'role': 'user',
          'addresses': [
            {
              'id': 'addr-primary',
              'label': 'Home',
              'name': name.trim(),
              'phone': formattedPhone,
              'street': '',
              'city': city,
              'state': 'Tamil Nadu',
              'pincode': '',
              'isDefault': true,
            }
          ],
        },
        isNew: true,
      );

      return AuthResult(success: true, user: profile, isNewUser: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _mapFirebaseAuthError(e), code: e.code);
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    try {
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'The mobile number format is invalid.';
      case 'quota-exceeded':
        return 'Daily SMS quota exceeded. Please try again later or sign in with Email.';
      case 'too-many-requests':
        return 'Too many requests. Please wait a few minutes before trying again.';
      case 'invalid-verification-code':
        return 'Incorrect verification code. Please check your SMS and try again.';
      case 'code-expired':
      case 'session-expired':
        return 'The verification code has expired. Please request a new OTP.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid credentials. Please check your details and try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Please sign in instead.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'invalid-email':
        return 'Please provide a valid email address.';
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet connection.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email under another sign-in method.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
