import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _TestDef {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> questions;
  final String expertHint;

  const _TestDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.questions,
    required this.expertHint,
  });
}

class SelfAssessmentScreen extends StatefulWidget {
  const SelfAssessmentScreen({super.key});

  @override
  State<SelfAssessmentScreen> createState() => _SelfAssessmentScreenState();
}

class _SelfAssessmentScreenState extends State<SelfAssessmentScreen> {
  static const _tests = [
    _TestDef(
      id: 'stress',
      title: 'Stres & Tükenmişlik Ölçeği',
      subtitle: 'Son 2 haftadaki zihinsel yükünüzü ve stres düzeyinizi değerlendirin.',
      icon: Icons.bolt_rounded,
      expertHint: 'Klinik Psikoloji veya İş/Kariyer Danışmanlığı',
      questions: [
        'Son iki haftada günlük sorumluluklarınızın altında ezildiğinizi hissettiniz mi?',
        'Küçük aksilikler karşısında normalden daha çabuk gerildiğiniz oldu mu?',
        'Dinlenmeye vakit ayırsanız bile zihninizin durmadığını hissediyor musunuz?',
        'İş, okul veya ev düzeninde odaklanmakta zorlandığınız günler arttı mı?',
        'Sabahları güne başlamak için enerjinizin düşük olduğunu hissediyor musunuz?',
      ],
    ),
    _TestDef(
      id: 'anxiety',
      title: 'Kaygı Farkındalık Ölçeği',
      subtitle: 'Endişe düşüncelerinizin günlük yaşantınıza etkisini gözden geçirin.',
      icon: Icons.psychology_alt_rounded,
      expertHint: 'Bilişsel Davranışçı Terapi (BDT) Uzmanı',
      questions: [
        'Gelecekle ilgili kontrol edemediğiniz endişeler zihninizi sıkça meşgul ediyor mu?',
        'Kötü bir şey olacakmış hissiyle bedensel gerginlik (çarpıntı, nefes darlığı) yaşadınız mı?',
        'Rahatlamak ve gevşemek istediğinizde bunu başarmakta zorlanıyor musunuz?',
        'Karar verirken "ya yanlış olursa" düşüncesi sizi sıkça durduruyor mu?',
        'Sosyal ortamlarda veya yeni durumlarda aşırı tedirginlik hissediyor musunuz?',
      ],
    ),
    _TestDef(
      id: 'sleep',
      title: 'Uyku Kalitesi & Dinlenme Ölçeği',
      subtitle: 'Uyku düzeninizin ve gece dinlenmenizin kalitesini ölçün.',
      icon: Icons.bedtime_rounded,
      expertHint: 'Uyku Hijyeni & Stres Yönetimi Danışmanlığı',
      questions: [
        'Yatağa girdikten sonra uykuya dalmanız sık sık 30 dakikadan uzun sürüyor mu?',
        'Gece boyunca uyanıp tekrar uykuya geçmekte zorlandığınız oluyor mu?',
        'Yatmadan hemen önce telefon/ekran kullanımı uykunuzu geciktiriyor mu?',
        'Sabah uyandığınızda kendinizi yeterince dinlenmiş hissetmediğiniz oluyor mu?',
        'Gün içinde uykusuzluk nedeniyle dikkat dağınıklığı veya yorgunluk yaşıyor musunuz?',
      ],
    ),
  ];

  static const _choices = [
    (label: 'Hiç', score: 0),
    (label: 'Bazen', score: 1),
    (label: 'Sık sık', score: 2),
    (label: 'Neredeyse her gün', score: 3),
  ];

  _TestDef? _activeTest;
  final Map<int, int> _answers = {};
  bool _showResult = false;

  void _start(_TestDef t) {
    setState(() {
      _activeTest = t;
      _answers.clear();
      _showResult = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final test = _activeTest;
    return Scaffold(
      appBar: AppBar(
        title: Text(test?.title ?? 'Öz-Değerlendirme Testleri'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (test != null) {
              setState(() {
                _activeTest = null;
                _showResult = false;
              });
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: test == null
          ? _buildMenu()
          : (_showResult ? _buildResult(test) : _buildQuestions(test)),
    );
  }

  Widget _buildMenu() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Bilgilendirme: Bu ölçekler yalnızca öz-farkındalık amaçlıdır; klinik veya tıbbi tanı yerine geçmez.',
            style: TextStyle(fontSize: 12.5, color: AppTheme.primaryDark),
          ),
        ),
        const SizedBox(height: 14),
        for (final t in _tests)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                child: Icon(t.icon, color: AppTheme.primary),
              ),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(t.subtitle, style: const TextStyle(fontSize: 12.5)),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _start(t),
            ),
          ),
      ],
    );
  }

  Widget _buildQuestions(_TestDef test) {
    final allAnswered = _answers.length == test.questions.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        for (int i = 0; i < test.questions.length; i++)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}. ${test.questions[i]}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _choices.map((c) {
                      final selected = _answers[i] == c.score;
                      return ChoiceChip(
                        label: Text(c.label),
                        selected: selected,
                        onSelected: (_) => setState(() => _answers[i] = c.score),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: allAnswered ? () => setState(() => _showResult = true) : null,
            child: const Text('Sonucu Görüntüle'),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(_TestDef test) {
    final total = _answers.values.fold<int>(0, (s, v) => s + v);
    final maxScore = test.questions.length * 3;
    final pct = total / maxScore;

    String level;
    String advice;
    Color badgeColor;
    if (pct < 0.35) {
      level = 'Düşük Düzey';
      badgeColor = AppTheme.successText;
      advice =
          'Genel olarak dengeli bir dönemdesiniz. Mevcut uyku, nefes ve günlük rutinlerinizi korumanız iyi oluşunuzu desteklemeye devam edecektir.';
    } else if (pct < 0.7) {
      level = 'Orta Düzey';
      badgeColor = const Color(0xFFB45309);
      advice =
          'Zaman zaman sizi zorlayan dalgalanmalar yaşıyorsunuz. 4-7-8 nefes egzersizleri, günlük duygu takibi ve bir uzmanla ön görüşme yapmak yükünüzü hafifletebilir.';
    } else {
      level = 'Yüksek Düzey — Uzman Desteği Önerilir';
      badgeColor = AppTheme.danger;
      advice =
          'Son dönemde kendinizi oldukça yoğun ve yorgun hissediyor olabilirsiniz. Bunu tek başınıza taşımak zorunda değilsiniz; platformdaki bir uzmanla görüşme planlamanızı öneririz.';
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    '$total / $maxScore Puan',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      level,
                      style: TextStyle(color: badgeColor, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: pct,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(99),
                    color: badgeColor,
                  ),
                  const SizedBox(height: 16),
                  Text(advice, textAlign: TextAlign.center, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      'Önerilen Uzmanlık Alanı: ${test.expertHint}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İyi Oluş Ekranına Dön'),
          ),
        ],
      ),
    );
  }
}
