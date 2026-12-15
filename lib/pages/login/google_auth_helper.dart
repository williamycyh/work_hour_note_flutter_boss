import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class GoogleAuthHelper {
  static final GoogleAuthHelper instance = GoogleAuthHelper._internal();
  
  GoogleAuthHelper._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // 获取当前用户
  User? get currentUser => _auth.currentUser;

  // 监听用户状态变化
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Google 登录
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // 用户取消

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      debugPrint('Google sign in error: $e');
      return null;
    }
  }

  // 退出登录
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('[GoogleAuthHelper] Sign out failed: $e');
      }
    }
  }

  // 邮箱脱敏处理
  // 例如: example@gmail.com -> e*****e@gmail.com
  String maskEmail(String? email) {
    if (email == null || email.isEmpty) return 'Unknow Mail';
    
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
