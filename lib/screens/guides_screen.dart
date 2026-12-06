import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _GuideItem {
  final String category;
  final String title;
  final String readTime;
  final String summary;
  final List<String> bullets;

  const _GuideItem({
    required this.category,
    required this.title,
    required this.readTime,
    required this.summary,
    required this.bullets,
  });
}

class GuidesScreen extends StatelessWidget {
  const GuidesScreen({super.key});

  static const _guides = [
    _GuideItem(
      category: 'Kaygı Yönetimi',
      title: 'Kaygı Döngüsünü Anlamak ve Sakinleşmek',
      readTime: '3 dk okuma',
      summary:
          'Kaygı, beynimizin bizi olası tehlikelere karşı koruma alarmıdır. Ancak alarm gereksiz yere çaldığında günlük yaşamı zorlaştırabilir.',
      bullets: [
        '4-7-8 nefes egzersizi parasempatik sinir sistemini 90 saniye içinde aktive eder.',
        'Düşünceyi gerçeklikten ayırın: "Başıma kötü bir şey gelecek" yerine "Şu an endişeli bir düşünce geçiyor" deyin.',
        '5-4-3-2-1 topraklanma tekniğiyle zihni gelecek senaryolarından şimdiki ana çekin.',
      ],
    ),
    _GuideItem(
      category: 'İlişkiler',
      title: 'Suçluluk Duymadan Sağlıklı Sınırlar Koymak',
      readTime: '4 dk okuma',
      summary:
          'Sınır koymak bencil olmak değil; ilişkilerin sürdürülebilir ve saygılı kalması için kişisel kapasitenizi açıkça ifade etmektir.',
      bullets: [
        '"Hayır" derken uzun savunmalar yerine kısa ve nazik bir cümle kullanın.',
        '"Ben dili" tercih edin: "Şu an dinlenmeye ihtiyacım var, yarın konuşalım."',
        'Karşı tarafın kısa süreli hayal kırıklığı, sınırınızın yanlış olduğu anlamına gelmez.',
      ],
    ),
    _GuideItem(
      category: 'Uyku Hijyeni',
      title: 'Daha Derin ve Kesintisiz Uyku İçin 5 Adım',
      readTime: '3 dk okuma',
      summary:
          'Zihnin gece susmaması çoğu zaman gün içinde tamamlanmayan düşüncelerin yatakta tekrar açılmasından kaynaklanır.',
      bullets: [
        'Yatmadan 45 dakika önce mavi ekran ışığını azaltın.',
        'Aklınızdaki yapılacakları bir kağıda yazıp "yarın ilgileneceğim" diyerek zihni boşaltın.',
        'Her gün benzer saatlerde uyanmak biyolojik saati hızlıca dengeler.',
      ],
    ),
    _GuideItem(
      category: 'İş & Okul',
      title: 'Tükenmişlik Belirtilerini Erken Fark Etmek',
      readTime: '4 dk okuma',
      summary:
          'Sürekli yorgunluk, isteksizlik ve küçük görevlerde bile bunalma hissi zihinsel pilinizin dolmaya ihtiyaç duyduğunun işaretidir.',
      bullets: [
        'Günde en az 15 dakika tamamen ekransız ve hedefsiz dinlenme alanı açın.',
        'Mükemmeliyetçilik yerine "yeterince iyi" standardını benimseyin.',
        'Yük uzun süredir geçmiyorsa bir klinik psikologla değerlendirme yapın.',
      ],
    ),
    _GuideItem(
      category: 'Terapi Süreci',
      title: 'İlk Terapi Seansına Nasıl Hazırlanılır?',
      readTime: '2 dk okuma',
      summary:
          'İlk seans bir sınav değil, güvenli bir tanışma alanıdır. Her şeyi mükemmel anlatmanız gerekmez.',
      bullets: [
        'Son haftalarda sizi en çok zorlayan 2-3 duyguyu kısaca not alın.',
        'Sessiz, kulaklıkla rahatça konuşabileceğiniz özel bir alan seçin.',
        'Terapi sürecinden beklentilerinizi ve merak ettiklerinizi açıkça sorun.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📚 Psikoeğitim Kütüphanesi')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _guides.length,
        itemBuilder: (_, idx) {
          final g = _guides[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('${g.category} • ${g.readTime}', style: const TextStyle(color: AppTheme.primary, fontSize: 12)),
              ),
              children: [
                Text(g.summary, style: const TextStyle(height: 1.45, fontSize: 13.5)),
                const SizedBox(height: 10),
                for (final b in g.bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w900)),
                        Expanded(child: Text(b, style: const TextStyle(fontSize: 13, height: 1.38))),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
