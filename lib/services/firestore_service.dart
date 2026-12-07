import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';
import '../models/user_profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<UserProfile>> watchExperts() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'uzman')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => UserProfile.fromMap(d.id, d.data()))
            .where((u) => u.status != 'reddedildi')
            .toList());
  }

  Stream<List<Appointment>> watchClientAppointments(String clientUid) {
    return _db
        .collection('appointments')
        .where('danisanId', isEqualTo: clientUid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => '${b.tarih} ${b.saat}'.compareTo('${a.tarih} ${a.saat}'));
      return list;
    });
  }

  Stream<List<Appointment>> watchExpertAppointments(String expertUid) {
    return _db
        .collection('appointments')
        .where('uzmanId', isEqualTo: expertUid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => '${b.tarih} ${b.saat}'.compareTo('${a.tarih} ${a.saat}'));
      return list;
    });
  }

  Future<void> createAppointment({
    required UserProfile client,
    required UserProfile expert,
    required String tarih,
    required String saat,
    String not = '',
  }) async {
    // Web ClientDashboard.jsx ile birebir ayni alan adlari
    await _db.collection('appointments').add({
      'danisanId': client.uid,
      'danisanAdi': client.adSoyad,
      'danisanEmail': client.email,
      'uzmanId': expert.uid,
      'uzmanAdi': expert.adSoyad,
      'uzmanEmail': expert.email,
      'uzmanlik': expert.uzmanlik,
      'tarih': tarih,
      'saat': saat,
      'not': not.trim(),
      'status': 'bekliyor',
      'olusturulmaTarihi': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateAppointmentStatus(String apptId, String status) async {
    await _db.collection('appointments').doc(apptId).update({
      'status': status,
    });
  }

  Future<void> rateAppointment({
    required Appointment appt,
    required int stars,
    String yorum = '',
  }) async {
    await _db.collection('appointments').doc(appt.id).update({
      'danisanPuani': stars,
      'puan': stars,
      if (yorum.trim().isNotEmpty) 'danisanYorumu': yorum.trim(),
    });
    final expertRef = _db.collection('users').doc(appt.uzmanId);
    final snap = await expertRef.get();
    if (snap.exists && snap.data() != null) {
      final data = snap.data()!;
      final oldAvg = (data['ortalamaPuan'] is num) ? (data['ortalamaPuan'] as num).toDouble() : 5.0;
      final oldCount = (data['degerlendirmeSayisi'] is num) ? (data['degerlendirmeSayisi'] as num).toInt() : 0;
      final newCount = oldCount + 1;
      final newAvg = double.parse((((oldAvg * oldCount) + stars) / newCount).toStringAsFixed(2));
      await expertRef.update({
        'ortalamaPuan': newAvg,
        'degerlendirmeSayisi': newCount,
      });
    }
  }

  Stream<List<Map<String, dynamic>>> watchSessionMessages(String apptId) {
    return _db
        .collection('appointments')
        .doc(apptId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Future<void> sendSessionMessage({
    required String apptId,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
  }) async {
    await _db.collection('appointments').doc(apptId).collection('messages').add({
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveMoodLog({
    required String clientUid,
    required String clientName,
    required String dateKey,
    required int moodScore,
    required String moodEmoji,
    required String moodLabel,
    required String note,
    required bool shareWithExpert,
  }) async {
    // Web MoodTracker.jsx ile birebir ayni belge ID ve alan adlari
    final docId = '${clientUid}_$dateKey';
    await _db.collection('moodLogs').doc(docId).set({
      'danisanId': clientUid,
      'danisanAdi': clientName,
      'tarih': dateKey,
      'puan': moodScore,
      'emoji': moodEmoji,
      'etiket': moodLabel,
      'not': note.trim(),
      'uzmanlaPaylas': shareWithExpert,
      'guncellenmeTarihi': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> watchMoodLogs(String clientUid) {
    return _db
        .collection('moodLogs')
        .where('danisanId', isEqualTo: clientUid)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      list.sort((a, b) => (b['tarih'] ?? '').toString().compareTo((a['tarih'] ?? '').toString()));
      return list;
    });
  }

  Future<void> submitExpertExamResult({
    required String uid,
    required int score,
    required bool passed,
  }) async {
    await _db.collection('users').doc(uid).update({
      'sinavPuani': score,
      'status': passed ? 'aktif' : 'sinav_bekliyor',
    });
  }

  Future<List<String>> getFavoriteExperts(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final list = snap.data()?['favoriUzmanlar'];
    if (list is List) return list.map((e) => e.toString()).toList();
    return [];
  }

  Future<void> setFavoriteExperts(String uid, List<String> ids) async {
    await _db.collection('users').doc(uid).set(
      {'favoriUzmanlar': ids},
      SetOptions(merge: true),
    );
  }

  Future<Map<String, String>> getSafetyPlan(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final raw = snap.data()?['safetyPlan'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return {};
  }

  Future<void> saveSafetyPlan(String uid, Map<String, String> plan) async {
    await _db.collection('users').doc(uid).set(
      {'safetyPlan': plan},
      SetOptions(merge: true),
    );
  }

  Future<List<Map<String, String>>> getGratitudeLogs(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final raw = snap.data()?['gratitudeLogs'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((m) => m.map((k, v) => MapEntry(k.toString(), v.toString())))
          .toList();
    }
    return [];
  }

  Future<void> saveGratitudeLogs(String uid, List<Map<String, String>> logs) async {
    await _db.collection('users').doc(uid).set(
      {'gratitudeLogs': logs.take(30).toList()},
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>> getWellnessBoard(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final raw = snap.data()?['wellnessBoard'];
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Future<void> saveWellnessBoard(String uid, Map<String, dynamic> board) async {
    await _db.collection('users').doc(uid).set(
      {'wellnessBoard': board},
      SetOptions(merge: true),
    );
  }

  Future<String> getPrivateExpertNote(String expertUid, String clientUid) async {
    final doc = await _db.collection('privateExpertNotes').doc('${expertUid}_$clientUid').get();
    if (!doc.exists || doc.data() == null) return '';
    return (doc.data()!['notMetni'] ?? doc.data()!['icerik'] ?? '').toString();
  }

  Future<void> savePrivateExpertNote({
    required String expertUid,
    required String clientUid,
    required String clientName,
    required String content,
  }) async {
    // Web ExpertDashboard.jsx ile birebir ayni belge ID ve alan adlari
    await _db.collection('privateExpertNotes').doc('${expertUid}_$clientUid').set({
      'uzmanId': expertUid,
      'danisanId': clientUid,
      'danisanAdi': clientName,
      'notMetni': content.trim(),
      'guncellenmeTarihi': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, String>>> watchAiChat(String uid) {
    return _db.collection('aiChats').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return <Map<String, String>>[];
      final raw = doc.data()!['messages'];
      if (raw is! List) return <Map<String, String>>[];
      return raw
          .whereType<Map>()
          .map((m) => {
                'role': (m['role'] ?? 'assistant').toString(),
                'text': (m['text'] ?? m['content'] ?? '').toString(),
              })
          .where((m) => (m['text'] ?? '').isNotEmpty)
          .toList();
    });
  }

  Future<void> saveAiChat(String uid, List<Map<String, String>> messages) async {
    final trimmed = messages.length > 60 ? messages.sublist(messages.length - 60) : messages;
    await _db.collection('aiChats').doc(uid).set({
      'uid': uid,
      'messages': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
