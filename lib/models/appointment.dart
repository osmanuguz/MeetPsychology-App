class Appointment {
  final String id;
  final String danisanId;
  final String danisanAd;
  final String uzmanId;
  final String uzmanAd;
  final String tarih; // YYYY-MM-DD
  final String saat; // HH:mm
  final String durum; // bekliyor | onaylandi | tamamlandi | iptal
  final String not;
  final int? puan;

  const Appointment({
    required this.id,
    required this.danisanId,
    required this.danisanAd,
    required this.uzmanId,
    required this.uzmanAd,
    required this.tarih,
    required this.saat,
    required this.durum,
    this.not = '',
    this.puan,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> map) {
    final rawRating = map['danisanPuani'] ?? map['puan'];
    return Appointment(
      id: id,
      danisanId: (map['danisanId'] ?? '').toString(),
      danisanAd: (map['danisanAdi'] ?? map['danisanAd'] ?? 'Danışan').toString(),
      uzmanId: (map['uzmanId'] ?? '').toString(),
      uzmanAd: (map['uzmanAdi'] ?? map['uzmanAd'] ?? 'Uzman').toString(),
      tarih: (map['tarih'] ?? '').toString(),
      saat: (map['saat'] ?? '').toString(),
      durum: (map['status'] ?? map['durum'] ?? 'bekliyor').toString(),
      not: (map['not'] ?? '').toString(),
      puan: rawRating is num ? rawRating.toInt() : null,
    );
  }
}
