import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/crisis_button.dart';
import 'auth_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const _steps = [
    (
      no: '01',
      title: 'Güvenle Kayıt Olun',
      desc:
          'KVKK güvencesiyle saniyeler içinde danışan hesabı açın veya uzman olarak yeterlilik doğrulama sürecini tamamlayın.',
    ),
    (
      no: '02',
      title: 'Uzmanınızı ve Saatinizi Seçin',
      desc:
          'Onaylı uzmanları uzmanlık alanına göre filtreleyin, puanları inceleyin ve açık saat dilimlerinden canlı randevu alın.',
    ),
    (
      no: '03',
      title: 'Canlı Seans & Günlük Takip',
      desc:
          'Güvenli seans sohbetine katılın; seans dışında duygu günlüğü, 4-7-8 nefes egzersizi ve 7/24 AI ön-destek araçlarını kullanın.',
    ),
  ];

  static const _features = [
    (
      title: 'Doğrulanmış Uzman Kadrosu',
      desc: 'Mesleki etik ve klinik yeterlilik standartlarına uygun psikolog ve psikolojik danışmanlarla güvenle görüşün.',
    ),
    (
      title: 'Seans Sohbeti & Kişisel Takip',
      desc: '50 dakikalık planlı seanslar, anlık mesajlaşma ve uzmanın bıraktığı yönlendirmelerle düzenli ilerleme.',
    ),
    (
      title: 'İyi Oluş Araçları',
      desc: 'Günlük duygu durumu takibi (Mood Tracker), animasyonlu 4-7-8 nefes egzersizi ve 5-4-3-2-1 topraklanma tekniği.',
    ),
    (
      title: '7/24 Psikolojik Ön-Destek AI',
      desc: 'Bir uzmanla görüşmeye henüz hazır hissetmediğinizde yalnızca duygusal destek odaklı yapay zeka asistanıyla konuşun.',
    ),
  ];

  static const _guides = [
    (
      cat: 'Kaygı Yönetimi',
      time: '3 dk okuma',
      title: 'Panik ve Yoğun Kaygı Anında İlk 3 Adım',
      summary: 'Zihin alarm verdiğinde bedeni sakinleştiren kanıta dayalı nefes ve odaklanma adımları.',
      body:
          '1. Bedeni fark et: Omuzlarını gevşet ve ayaklarının yere bastığını hisset.\n\n2. 4-7-8 nefes ritmini uygula: 4 saniye burundan nefes al, 7 saniye tut, 8 saniyede ağızdan yavaşça ver.\n\n3. 5-4-3-2-1 topraklanma: Gördüğün 5 nesneyi, dokunduğun 4 yüzeyi, duyduğun 3 sesi adlandırarak zihnini şu ana getir.',
    ),
    (
      cat: 'Uyku Hijyeni',
      time: '4 dk okuma',
      title: 'Zihni Susturan Akşam Rutini',
      summary: 'Gece artan düşünceleri hafifletmek ve uyku kalitesini yükseltmek için pratik öneriler.',
      body:
          'Yatmadan 45 dakika önce ekran ışığını azaltın. Aklınızdan geçen görev ve endişeleri kısa maddeler halinde kağıda yazıp "yarın ilgileneceğim" şeklinde not düşün. Yatağı yalnızca uyku için kullanarak beynin uyku çağrışımını güçlendirin.',
    ),
    (
      cat: 'Terapiye Başlangıç',
      time: '3 dk okuma',
      title: 'İlk Online Terapi Seansına Hazırlık',
      summary: 'İlk görüşmede ne konuşulur, kendinizi rahat hissetmek için nelere dikkat edebilirsiniz?',
      body:
          'İlk seans tanışma ve güvenli alan kurma adımıdır. Kendinizi kusursuz ifade etmeniz gerekmez; son haftalarda sizi en çok zorlayan 2-3 duyguyu ve seanstan beklentinizi kısaca not almanız yeterlidir.',
    ),
  ];

  void _openAuth(BuildContext context, {required bool isLogin, required String role}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          initialLogin: isLogin,
          initialRole: role,
          showBackButton: true,
        ),
      ),
    );
  }

  void _openGuide(BuildContext context, ({String body, String cat, String summary, String time, String title}) g) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.bgAccentSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${g.cat} • ${g.time}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(g.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(g.body, style: const TextStyle(height: 1.55, fontSize: 14)),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppTheme.darkBgSurface : AppTheme.bgSurface;
    final softBg = isDark ? AppTheme.darkBgSoft : AppTheme.bgSoft;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final primaryColor = isDark ? AppTheme.darkPrimaryLight : AppTheme.primary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Topbar (matches .topbar in index.css)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 12,
                      spacing: 12,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const MeetBrandMark(size: 38),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MeetPsychology',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17,
                                    letterSpacing: -0.3,
                                    color: primaryColor,
                                  ),
                                ),
                                Text(
                                  'Online Psikolojik Danışmanlık Platformu',
                                  style: TextStyle(fontSize: 11.5, color: muted),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const CrisisSupportButton(),
                            const ThemeToggleButton(),
                            OutlinedButton(
                              onPressed: () => _openAuth(context, isLogin: true, role: 'danisan'),
                              child: const Text('Giriş Yap'),
                            ),
                            FilledButton(
                              onPressed: () => _openAuth(context, isLogin: false, role: 'danisan'),
                              child: const Text('Hemen Başla'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Hero Card (matches .hero-card burgundy gradient)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.22),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'KVKK UYUMLU • DOĞRULANMIŞ UZMANLAR • 7/24 İYİ OLUŞ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Zihinsel sağlığınız için güvenli, etik ve erişilebilir online terapi alanı.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Alanında uzman psikologlarla tek tıkla randevu alın, günlük duygu durumunuzu takip edin ve ihtiyaç duyduğunuz her an 7/24 AI ön-destek asistanına ulaşın.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ElevatedButton(
                              onPressed: () => _openAuth(context, isLogin: false, role: 'danisan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              child: const Text('Danışan Olarak Başla'),
                            ),
                            OutlinedButton(
                              onPressed: () => _openAuth(context, isLogin: false, role: 'uzman'),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.14),
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              child: const Text('Uzman Olarak Katıl'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Nasıl Çalışır?
                  const Text(
                    'Nasıl Çalışır?',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (_, c) {
                      final wide = c.maxWidth >= 760;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: _steps.map((s) {
                          return SizedBox(
                            width: wide ? (c.maxWidth - 28) / 3 : c.maxWidth,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark ? AppTheme.darkBgAccentSoft : AppTheme.bgAccentSoft,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'Adım ${s.no}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      s.title,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      s.desc,
                                      style: TextStyle(fontSize: 13.5, color: muted, height: 1.55),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 26),

                  // Neden MeetPsychology?
                  const Text(
                    'Neden MeetPsychology?',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (_, c) {
                      final wide = c.maxWidth >= 720;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: _features.map((f) {
                          return Container(
                            width: wide ? (c.maxWidth - 14) / 2 : c.maxWidth,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: softBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  f.title,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  f.desc,
                                  style: TextStyle(fontSize: 13.5, color: muted, height: 1.55),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 26),

                  // Psikoeğitim & Farkındalık Rehberleri
                  const Text(
                    'Psikoeğitim & Farkındalık Rehberleri',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (_, c) {
                      final wide = c.maxWidth >= 760;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: _guides.map((g) {
                          return SizedBox(
                            width: wide ? (c.maxWidth - 28) / 3 : c.maxWidth,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark ? AppTheme.darkBgAccentSoft : AppTheme.bgAccentSoft,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: isDark ? AppTheme.darkBorder : const Color(0xFFEAD5DC),
                                        ),
                                      ),
                                      child: Text(
                                        g.cat.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      g.title,
                                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      g.summary,
                                      style: TextStyle(fontSize: 13, color: muted, height: 1.5),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(g.time, style: TextStyle(fontSize: 12, color: muted)),
                                        OutlinedButton(
                                          onPressed: () => _openGuide(context, g),
                                          child: const Text('Rehberi Oku'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
