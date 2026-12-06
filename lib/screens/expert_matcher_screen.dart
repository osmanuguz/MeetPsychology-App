import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class ExpertMatcherScreen extends StatefulWidget {
  final List<UserProfile> experts;
  final void Function(UserProfile expert) onBookExpert;

  const ExpertMatcherScreen({
    super.key,
    required this.experts,
    required this.onBookExpert,
  });

  @override
  State<ExpertMatcherScreen> createState() => _ExpertMatcherScreenState();
}

class _ExpertMatcherScreenState extends State<ExpertMatcherScreen> {
  String _topic = 'Kaygı & Stres';
  String _budget = 'tumu';
  String _timePref = 'Akşam';
  bool _showMatches = false;

  static const _topics = [
    'Kaygı & Stres',
    'İlişki & Aile',
    'Depresyon & Duygudurum',
    'İş & Kariyer Tükenmişliği',
    'Uyku & Odaklanma',
  ];

  List<({UserProfile expert, int score})> _computeMatches() {
    final scored = widget.experts.map((e) {
      int score = 78;
      final spec = '${e.uzmanlik} ${e.biyografi}'.toLowerCase();
      if (_topic.contains('Kaygı') && (spec.contains('klinik') || spec.contains('bdt') || spec.contains('kaygı'))) {
        score += 14;
      } else if (_topic.contains('İlişki') && (spec.contains('aile') || spec.contains('çift') || spec.contains('pdr'))) {
        score += 14;
      } else if (_topic.contains('Depresyon') && (spec.contains('klinik') || spec.contains('terapi'))) {
        score += 13;
      } else {
        score += 9;
      }
      if (_budget == 'ekonomik' && e.ucret <= 1000) score += 6;
      if (_budget == 'standart' && e.ucret <= 1400) score += 5;
      if (e.ortalamaPuan >= 4.7) score += 3;
      return (expert: e, score: score.clamp(75, 99));
    }).toList();
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🎯 Akıllı Uzman Eşleştirme')),
      body: _showMatches ? _buildResults() : _buildWizard(),
    );
  }

  Widget _buildWizard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('1. Hangi konuda destek arıyorsunuz?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _topics.map((t) {
                    return ChoiceChip(
                      label: Text(t),
                      selected: _topic == t,
                      onSelected: (_) => setState(() => _topic = t),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('2. Tercih ettiğiniz seans bütçesi?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Fark etmez'),
                      selected: _budget == 'tumu',
                      onSelected: (_) => setState(() => _budget = 'tumu'),
                    ),
                    ChoiceChip(
                      label: const Text('₺1000 ve altı'),
                      selected: _budget == 'ekonomik',
                      onSelected: (_) => setState(() => _budget = 'ekonomik'),
                    ),
                    ChoiceChip(
                      label: const Text('₺1000 - ₺1400'),
                      selected: _budget == 'standart',
                      onSelected: (_) => setState(() => _budget = 'standart'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('3. Seans için en uygun zaman dilimi?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Sabah', 'Öğleden Sonra', 'Akşam'].map((slot) {
                    return ChoiceChip(
                      label: Text(slot),
                      selected: _timePref == slot,
                      onSelected: (_) => setState(() => _timePref = slot),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => setState(() => _showMatches = true),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Bana En Uygun Uzmanları Bul'),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final matches = _computeMatches();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.successBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBFE4CC)),
          ),
          child: Text(
            'Konu: $_topic • Tercih: $_timePref — En uyumlu uzmanlar sizin için sıralandı.',
            style: const TextStyle(color: AppTheme.successText, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        const SizedBox(height: 12),
        if (matches.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Şu an aktif uzman bulunamadı.'),
            ),
          )
        else
          for (final m in matches)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.expert.adSoyad, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              Text(m.expert.uzmanlik, style: const TextStyle(color: AppTheme.primary, fontSize: 13)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.successBg,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '%${m.score} Uyumlu',
                            style: const TextStyle(color: AppTheme.successText, fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text('₺${m.expert.ucret} / 50 dk', style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(width: 12),
                        Text('⭐ ${m.expert.ortalamaPuan.toStringAsFixed(1)}'),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onBookExpert(m.expert);
                          },
                          child: const Text('Randevu Al'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        OutlinedButton(
          onPressed: () => setState(() => _showMatches = false),
          child: const Text('Tercihleri Değiştir'),
        ),
      ],
    );
  }
}
