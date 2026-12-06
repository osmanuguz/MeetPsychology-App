class UserProfile {
  final String uid;
  final String adSoyad;
  final String email;
  final String role; // danisan | uzman | admin
  final String uzmanlik;
  final String biyografi;
  final int ucret;
  final String status; // aktif | onayli | sinav_bekliyor | bekliyor | reddedildi
  final double ortalamaPuan;
  final int degerlendirmeSayisi;

  const UserProfile({
    required this.uid,
    required this.adSoyad,
    required this.email,
    required this.role,
    this.uzmanlik = 'Klinik Psikoloji',
    this.biyografi = '',
    this.ucret = 950,
    this.status = 'aktif',
    this.ortalamaPuan = 5.0,
    this.degerlendirmeSayisi = 0,
  });

  String get onayDurumu => status;

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      adSoyad: (map['adSoyad'] ?? map['name'] ?? 'Kullanıcı').toString(),
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'danisan').toString(),
      uzmanlik: (map['uzmanlik'] ?? 'Klinik Psikoloji').toString(),
      biyografi: (map['biyografi'] ?? map['hakkinda'] ?? '').toString(),
      ucret: (map['ucret'] is num) ? (map['ucret'] as num).toInt() : 950,
      status: (map['status'] ?? map['onayDurumu'] ?? 'aktif').toString(),
      ortalamaPuan: (map['ortalamaPuan'] is num)
          ? (map['ortalamaPuan'] as num).toDouble()
          : 5.0,
      degerlendirmeSayisi: (map['degerlendirmeSayisi'] is num)
          ? (map['degerlendirmeSayisi'] as num).toInt()
          : 0,
    );
  }
}
