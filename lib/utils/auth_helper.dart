import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../db/firebase_helper.dart';
import '../firebase/firebase_analytics_service.dart';
import '../models/user_profile.dart';
import '../pro/pro_service.dart';
import 'country_provider.dart';

class AuthHelper {
  static final AuthHelper instance = AuthHelper._internal();
  
  AuthHelper._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 获取当前用户
  User? get currentUser => _auth.currentUser;

  // 监听用户状态变化
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 获取当前用户的完整资料
  Future<UserProfile?> getUserProfile() async {
    final user = currentUser;
    if (user == null) return null;
    
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      if (e.toString().contains('permission-denied')) {
        debugPrint('Firestore permission denied. Please update Security Rules in Firebase Console.');
      } else {
        debugPrint('Error getting user profile: $e');
      }
    }
    return null;
  }

  // --- Login Methods ---

  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Ensure we clear any previous session to avoid stale tokens
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      await _syncUserProfile(userCredential.user, loginType: 'google');
      FirebaseAnalyticsService.instance.logLoginSuccess(loginType: 'google');
      return userCredential;
    } catch (e) {
      debugPrint('Google sign in error: $e');
      rethrow;
    }
  }

  Future<UserCredential?> signInWithApple() async {
    try {
      final appleIdCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final OAuthProvider oAuthProvider = OAuthProvider('apple.com');
      final OAuthCredential credential = oAuthProvider.credential(
        idToken: appleIdCredential.identityToken,
        accessToken: appleIdCredential.authorizationCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Apple only returns name on first sign in, so we might need to handle that
      String? name;
      if (appleIdCredential.givenName != null) {
        name = '${appleIdCredential.givenName} ${appleIdCredential.familyName ?? ''}'.trim();
      }

      await _syncUserProfile(userCredential.user, loginType: 'apple', name: name);
      FirebaseAnalyticsService.instance.logLoginSuccess(loginType: 'apple');
      return userCredential;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      debugPrint('Apple sign in error: $e');
      rethrow;
    } catch (e) {
      debugPrint('Apple sign in error: $e');
      rethrow;
    }
  }

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _syncUserProfile(userCredential.user, loginType: 'email');
      FirebaseAnalyticsService.instance.logLoginSuccess(loginType: 'email');
      return userCredential;
    } catch (e) {
      debugPrint('Email sign in error: $e');
      rethrow; // Let UI handle specific errors
    }
  }

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Proactively set display name so UI works without Firestore
      final user = userCredential.user;
      if (user != null && (user.displayName == null || user.displayName!.isEmpty)) {
         final name = 'User${user.uid.substring(0, 4)}';
         try {
           await user.updateDisplayName(name);
         } catch (e) {
           debugPrint('Failed to update display name: $e');
         }
      }

      await _syncUserProfile(userCredential.user, loginType: 'email');
      FirebaseAnalyticsService.instance.logLoginSuccess(loginType: 'email');
      return userCredential;
    } catch (e) {
      debugPrint('Email sign up error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await ProService.instance.unlinkFirebaseUser();
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }

  /// 删除当前登录账号及云端数据。
  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user logged in',
      );
    }

    final uid = user.uid;
    await FirebaseHelper.instance.deleteUserCloudData(uid);
    await user.delete();
    await signOut();
  }

  // --- User Profile Management ---

  Future<void> _syncUserProfile(User? user, {String? name, String loginType = 'email'}) async {
    if (user == null) return;

    try {
      final docRef = _firestore.collection('users').doc(user.uid);
      final docSnapshot = await docRef.get();

      final deviceId = await _getDeviceId();
      final country = CountryProvider.instance.country.code;

      if (!docSnapshot.exists) {
        await docRef.set({
          'uid': user.uid,
          'email': user.email,
          'name': name ?? user.displayName ?? 'User${user.uid.substring(0, 4)}',
          'device_id': deviceId,
          'login_type': loginType,
          'country': country,
          'created_at': FieldValue.serverTimestamp(),
          'last_login_time': FieldValue.serverTimestamp(),
        });
      } else {
        final updateData = {
          'device_id': deviceId,
          'login_type': loginType,
          'last_login_time': FieldValue.serverTimestamp(),
        };

        if (user.email != null) {
          updateData['email'] = user.email!;
        }

        if (user.displayName != null) {
          updateData['name'] = user.displayName!;
        }

        await docRef.update(updateData);
      }
    } catch (e) {
      debugPrint('Sync user profile error: $e');
    }

    unawaited(ProService.instance.linkFirebaseUser(user.uid));
    unawaited(FirebaseHelper.instance.syncUnsyncedRecordsBackgroundAuto());
  }

  Future<String> _getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id; // unique ID on Android
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'unknown_ios_id';
      }
    } catch (e) {
      debugPrint('Error getting device id: $e');
    }
    return 'unknown';
  }

  // --- Referral System ---

  // User enters an invite code (which is the inviter's UID)
  // Future<bool> redeemInviteCode(String inviteCode) async {
  //   final user = currentUser;
  //   if (user == null) return false;
  //   if (inviteCode == user.uid) return false; // Cannot invite self
  //
  //   final userDocRef = _firestore.collection('users').doc(user.uid);
  //   final inviterDocRef = _firestore.collection('users').doc(inviteCode);
  //
  //   try {
  //     return await _firestore.runTransaction((transaction) async {
  //       final userSnapshot = await transaction.get(userDocRef);
  //       final inviterSnapshot = await transaction.get(inviterDocRef);
  //
  //       if (!inviterSnapshot.exists) {
  //         throw Exception('Inviter does not exist');
  //       }
  //
  //       // Check if already invited
  //       final currentData = userSnapshot.data();
  //       if (currentData != null && currentData['invited_by'] != null) {
  //         throw Exception('Already invited');
  //       }
  //
  //       // Update Inviter: +1 count, +7 days VIP (example policy)
  //       final inviterProfile = UserProfile.fromMap(inviterSnapshot.data()!);
  //
  //       DateTime newExpireTime = inviterProfile.vipExpireTime ?? DateTime.now();
  //       if (newExpireTime.isBefore(DateTime.now())) {
  //         newExpireTime = DateTime.now();
  //       }
  //       newExpireTime = newExpireTime.add(const Duration(days: 7)); // Add 7 days VIP
  //
  //       transaction.update(inviterDocRef, {
  //         'invite_count': inviterProfile.inviteCount + 1,
  //         'is_vip': true,
  //         'vip_expire_time': newExpireTime.millisecondsSinceEpoch,
  //       });
  //
  //       // Update Invitee: Mark as invited
  //       transaction.update(userDocRef, {
  //         'invited_by': inviteCode,
  //         // Optional: Invitee also gets some VIP?
  //         // 'is_vip': true,
  //         // 'vip_expire_time': DateTime.now().add(const Duration(days: 3)).millisecondsSinceEpoch,
  //       });
  //
  //       return true;
  //     });
  //   } catch (e) {
  //     debugPrint('Redeem invite code error: $e');
  //     return false;
  //   }
  // }

  // 邮箱脱敏处理
  String maskEmail(String? email) {
    if (email == null || email.isEmpty) return 'unknow_mail';
    
    final parts = email.split('@');
    if (parts.length != 2) return email;

    final name = parts[0];
    final domain = parts[1];

    if (name.length <= 2) {
      return '$name***@$domain';
    }

    final firstChar = name[0];
    final lastChar = name[name.length - 1];
    return '$firstChar*****$lastChar@$domain';
  }
}
