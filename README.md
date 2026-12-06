# MeetPsychology App (Flutter & Dart)

**MeetPsychology** online psikolojik danışmanlık platformunun **Flutter & Dart** ile geliştirilmiş mobil/çoklu platform uygulamasıdır. Web platformu ile aynı **Firebase (`meetpsychology-dd7bf`)** projesi, Firestore şeması ve güvenlik kuralları üzerinden canlı olarak senkronize çalışır.

## Özellikler

- **Rol Bazlı Kimlik Doğrulama:** Danışan ve Uzman Psikolog kayıt/giriş akışı, şifre sıfırlama, KVKK onayı.
- **Danışan Paneli:**
  - **Uzman Keşfi & Canlı Randevu:** Uzmanlık alanına göre arama/filtreleme, tarih ve saat dilimi seçimiyle canlı randevu talebi.
  - **Seanslarım:** Durum takibi (`Onay Bekliyor`, `Onaylandı`, `Tamamlandı`, `İptal`), seans sohbeti, iptal ve 5 yıldızlı değerlendirme.
  - **İyi Oluş Araçları:** Firestore senkronlu günlük duygu günlüğü (`moodLogs`), animasyonlu **4-7-8 Nefes Egzersizi** sayacı ve **5-4-3-2-1 Topraklanma** rehberi.
  - **7/24 AI Ön Destek:** Hesaba özel kaydedilen (`aiChats/{uid}`) empatik ön destek sohbeti ve kriz kelimesi algılama.
- **Uzman Psikolog Paneli:**
  - Gelen randevu taleplerini onaylama, reddetme ve tamamlama.
  - Danışanlarla gerçek zamanlı seans sohbeti (`appointments/{id}/messages`).
  - Yalnızca uzmana özel şifreli/kısıtlı klinik not defteri (`privateExpertNotes/{uzmanId}_{danisanId}`).
- **7/24 Acil Psikolojik Destek Butonu:** Her ekrandan tek dokunuşla `112`, `182` ve `183` hatlarına erişim.

## Kurulum ve Çalıştırma

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Web derlemesi için:

```bash
flutter build web
```
