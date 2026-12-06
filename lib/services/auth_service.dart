import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Stream<UserProfile?> watchProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserProfile.fromMap(doc.id, doc.data()!);
    });
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> signInWithGoogle({
    String role = 'danisan',
    String uzmanlik = '',
  }) async {
    final provider = GoogleAuthProvider();
    provider.addScope('email');
    provider.addScope('profile');
    provider.setCustomParameters({'prompt': 'select_account'});

    final cred = kIsWeb
        ? await _auth.signInWithPopup(provider)
        : await _auth.signInWithProvider(provider);

    final user = cred.user;
    if (user == null) return;

    final userRef = _db.collection('users').doc(user.uid);
    final snap = await userRef.get();

    // Web sitesinde hesabi zaten varsa dokunmadan mevcut verilerle devam eder
    if (!snap.exists) {
      final now = DateTime.now().toIso8601String();
      await userRef.set({
        'uid': user.uid,
        'adSoyad': user.displayName ?? 'İsimsiz Kullanıcı',
        'email': user.email ?? '',
        'role': role,
        'uzmanlik': uzmanlik.trim(),
        'status': role == 'uzman' ? 'sinav_bekliyor' : 'aktif',
        'sinavPuani': null,
        'kvkkOnaylandi': true,
        'acikRizaOnaylandi': true,
        'onayTarihi': now,
        'olusturulmaTarihi': now,
        'biyografi': role == 'uzman'
            ? 'Online psikolojik danışmanlık ve kanıta dayalı terapi desteği.'
            : '',
        'ucret': 950,
        'ortalamaPuan': 5.0,
        'degerlendirmeSayisi': 0,
      });
    }
  }

  Future<void> register({
    required String adSoyad,
    required String email,
    required String password,
    required String role,
    String uzmanlik = 'Klinik Psikoloji',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final uid = cred.user!.uid;
    final now = DateTime.now().toIso8601String();

    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'adSoyad': adSoyad.trim(),
      'email': email.trim(),
      'role': role,
      'uzmanlik': uzmanlik.trim(),
      'status': role == 'uzman' ? 'sinav_bekliyor' : 'aktif',
      'sinavPuani': null,
      'kvkkOnaylandi': true,
      'acikRizaOnaylandi': true,
      'onayTarihi': now,
      'olusturulmaTarihi': now,
      'biyografi': role == 'uzman'
          ? 'Online psikolojik danışmanlık ve kanıta dayalı terapi desteği.'
          : '',
      'ucret': 950,
      'ortalamaPuan': 5.0,
      'degerlendirmeSayisi': 0,
    });
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
