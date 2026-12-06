import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
    await _db.collection('users').doc(uid).set({
      'adSoyad': adSoyad.trim(),
      'email': email.trim(),
      'role': role,
      'uzmanlik': uzmanlik,
      'biyografi': role == 'uzman'
          ? 'Online psikolojik danışmanlık ve kanıta dayalı terapi desteği.'
          : '',
      'ucret': 950,
      'onayDurumu': role == 'uzman' ? 'bekliyor' : 'onayli',
      'ortalamaPuan': 5.0,
      'degerlendirmeSayisi': 0,
      'createdAt': FieldValue.serverTimestamp(),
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
