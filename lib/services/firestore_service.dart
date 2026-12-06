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
            .where((u) => u.onayDurumu != 'reddedildi')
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
    await _db.collection('appointments').add({
      'danisanId': client.uid,
      'danisanAd': client.adSoyad,
      'uzmanId': expert.uid,
      'uzmanAd': expert.adSoyad,
      'tarih': tarih,
      'saat': saat,
      'durum': 'bekliyor',
      'not': not.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAppointmentStatus(String apptId, String status) async {
    await _db.collection('appointments').doc(apptId).update({'durum': status});
  }

  Future<void> rateAppointment({
    required Appointment appt,
    required int stars,
  }) async {
    await _db.collection('appointments').doc(appt.id).update({'puan': stars});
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
    required String text,
  }) async {
    await _db.collection('appointments').doc(apptId).collection('messages').add({
      'senderId': senderId,
      'senderName': senderName,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveMoodLog({
    required String clientUid,
    required String dateKey,
    required int moodScore,
    required String moodLabel,
    required String note,
    required bool shareWithExpert,
  }) async {
    final docId = '${clientUid}_$dateKey';
    await _db.collection('moodLogs').doc(docId).set({
      'danisanId': clientUid,
      'tarih': dateKey,
      'puan': moodScore,
      'etiket': moodLabel,
      'not': note.trim(),
      'uzmanlaPaylas': shareWithExpert,
      'updatedAt': FieldValue.serverTimestamp(),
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

  Future<String> getPrivateExpertNote(String expertUid, String clientUid) async {
    final doc = await _db.collection('privateExpertNotes').doc('${expertUid}_$clientUid').get();
    if (!doc.exists || doc.data() == null) return '';
    return (doc.data()!['icerik'] ?? '').toString();
  }

  Future<void> savePrivateExpertNote({
    required String expertUid,
    required String clientUid,
    required String content,
  }) async {
    await _db.collection('privateExpertNotes').doc('${expertUid}_$clientUid').set({
      'uzmanId': expertUid,
      'danisanId': clientUid,
      'icerik': content.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<Map<String, String>>> loadAiChat(String uid) async {
    final doc = await _db.collection('aiChats').doc(uid).get();
    if (!doc.exists || doc.data() == null) return [];
    final raw = doc.data()!['messages'];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((m) => {
              'role': (m['role'] ?? 'assistant').toString(),
              'text': (m['text'] ?? '').toString(),
            })
        .toList();
  }

  Future<void> saveAiChat(String uid, List<Map<String, String>> messages) async {
    await _db.collection('aiChats').doc(uid).set({
      'messages': messages.take(40).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
