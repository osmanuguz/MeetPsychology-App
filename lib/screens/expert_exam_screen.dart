import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class _ExamQ {
  final String q;
  final List<String> opts;
  final int correct;
  const _ExamQ(this.q, this.opts, this.correct);
}

class ExpertExamScreen extends StatefulWidget {
  final UserProfile profile;
  const ExpertExamScreen({super.key, required this.profile});

  @override
  State<ExpertExamScreen> createState() => _ExpertExamScreenState();
}

class _ExpertExamScreenState extends State<ExpertExamScreen> {
  final _firestore = FirestoreService();
  final Map<int, int> _answers = {};
  bool _submitting = false;

  static const _questions = [
    _ExamQ(
      'Danışan görüşme sırasında gizlilik ilkesinin istisnası hangi durumda doğar?',
      [
        'Danışanın iş değiştirme kararı aldığında',
        'Danışanın kendisine veya başkasına yönelik ciddi ve yakın zarar riski bulunduğunda',
        'Danışanın ailesi bilgi talep ettiğinde',
        'Seans ücreti geciktiğinde',
      ],
      1,
    ),
    _ExamQ(
      'Online psikolojik danışmanlıkta seansa başlamadan önce uzman hangisini öncelikle sağlamalıdır?',
      [
        'Aydınlatılmış onam, gizli ortam ve acil durum iletişim planı',
        'Sosyal medya hesaplarının paylaşımı',
        'Seansın herkese açık kaydedilmesi',
        'İlaç reçetesi düzenlenmesi',
      ],
      0,
    ),
    _ExamQ(
      'Bilişsel Davranışçı Terapide (BDT) "felaketleştirme" bilişsel çarpıtması neyi ifade eder?',
      [
        'Olumlu olayları büyütmeyi',
        'Bir durumun olası en kötü sonucunun kesinlikle gerçekleşeceğine inanmayı',
        'Duyguları tamamen bastırmayı',
        'Başkalarının başarılarını kutlamayı',
      ],
      1,
    ),
    _ExamQ(
      'Aktif dinleme sürecinde terapistin temel tutumu nasıl olmalıdır?',
      [
        'Hemen kesin tavsiyeler vermek',
        'Kendi yaşam öyküsünü uzun uzun anlatmak',
        'Yargılamadan, empatik ve danışanın duygusunu yansıtarak dinlemek',
        'Sürekli konuyu değiştirmek',
      ],
      2,
    ),
    _ExamQ(
      'Psikologların (tıp doktoru olmayan) klinik sınırlarıyla ilgili hangisi doğrudur?',
      [
        'Psikiyatrik ilaç reçete edebilirler',
        'Mevcut antidepresan dozunu tek başına değiştirebilirler',
        'İlaç reçete edemez; tıbbi değerlendirme gerektiğinde psikiyatriye yönlendirirler',
        'Acil kriz durumunda yönlendirme yapmazlar',
      ],
      2,
    ),
    _ExamQ(
      'Kriz anında intihar düşüncesi paylaşan bir danışanla çalışırken öncelikli adım nedir?',
      [
        'Seansı hemen kapatıp iletişimi kesmek',
        'Güvenlik planı oluşturmak, 112 / acil destek hatlarına ve yakın desteğine yönlendirmek',
        'Konuyu gelecek haftaki seansa ertelemek',
        'Yalnızca kitap önermek',
      ],
      1,
    ),
  ];

  Future<void> _submit() async {
    setState(() => _submitting = true);
    int correct = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correct) correct++;
    }
    final score = ((correct / _questions.length) * 100).round();
    final passed = score >= 70;
    try {
      await _firestore.submitExpertExamResult(
        uid: widget.profile.uid,
        score: score,
        passed: passed,
      );
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(passed ? '🎉 Tebrikler! Sınavı Geçtiniz' : 'Sınav Sonucu'),
          content: Text(
            passed
                ? 'Puanınız: $score/100. Uzman hesabınız aktif edildi ve danışanlar artık sizden randevu alabilir!'
                : 'Puanınız: $score/100. Onay için en az 70 puan gereklidir. Dilediğiniz zaman tekrar deneyebilirsiniz.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allDone = _answers.length == _questions.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Uzman Yeterlilik Sınavı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'MeetPsychology etik ve klinik yeterlilik sınavında 70 ve üzeri puan aldığınızda uzman profiliniz otomatik olarak aktif olur.',
              style: TextStyle(fontSize: 13, color: AppTheme.primaryDark),
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < _questions.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${i + 1}. ${_questions[i].q}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    for (int j = 0; j < _questions[i].opts.length; j++)
                      RadioListTile<int>(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: j,
                        groupValue: _answers[i],
                        onChanged: (v) => setState(() => _answers[i] = v!),
                        title: Text(_questions[i].opts[j], style: const TextStyle(fontSize: 13)),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: allDone && !_submitting ? _submit : null,
            child: Text(_submitting ? 'Gönderiliyor...' : 'Sınavı Tamamla ve Gönder'),
          ),
        ],
      ),
    );
  }
}
