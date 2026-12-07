import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'guides_screen.dart';
import 'safety_plan_screen.dart';
import 'self_assessment_screen.dart';

class WellnessScreen extends StatefulWidget {
  final UserProfile profile;
  const WellnessScreen({super.key, required this.profile});

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  final _firestore = FirestoreService();
  final _noteCtrl = TextEditingController();
  final _newHabitCtrl = TextEditingController();

  int _selectedMood = 4;
  bool _shareWithExpert = true;
  bool _savingMood = false;

  // İyi Oluş Panosu & Günlük Alışkanlık Takip Sistemi
  List<String> _habits = [
    '💧 8 Bardak Su İçtim',
    '🚶 20 dk Yürüyüş / Hareket',
    '🧘 Nefes veya Meditasyon Yaptım',
    '📵 Yatmadan 45 dk Ekransız',
    '📓 Duygu Günlüğümü Yazdım',
  ];
  Set<String> _todayCompleted = {};
  int _streakDays = 1;
  bool _boardLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadWellnessBoard();
  }

  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> _loadWellnessBoard() async {
    try {
      final board = await _firestore.getWellnessBoard(widget.profile.uid);
      if (!mounted) return;
      final savedHabits = board['habits'];
      final byDate = board['completedByDate'];
      setState(() {
        if (savedHabits is List && savedHabits.isNotEmpty) {
          _habits = savedHabits.map((e) => e.toString()).toList();
        }
        if (byDate is Map && byDate[_todayKey] is List) {
          _todayCompleted = (byDate[_todayKey] as List).map((e) => e.toString()).toSet();
        }
        if (byDate is Map) {
          _streakDays = byDate.values.where((v) => v is List && v.isNotEmpty).length;
          if (_streakDays == 0) _streakDays = 1;
        }
        _boardLoaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _boardLoaded = true);
    }
  }

  Future<void> _persistWellnessBoard() async {
    try {
      final existing = await _firestore.getWellnessBoard(widget.profile.uid);
      final byDate = existing['completedByDate'] is Map
          ? Map<String, dynamic>.from(existing['completedByDate'] as Map)
          : <String, dynamic>{};
      byDate[_todayKey] = _todayCompleted.toList();
      await _firestore.saveWellnessBoard(widget.profile.uid, {
        'habits': _habits,
        'completedByDate': byDate,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  void _toggleHabit(String h) {
    setState(() {
      if (_todayCompleted.contains(h)) {
        _todayCompleted.remove(h);
      } else {
        _todayCompleted.add(h);
      }
    });
    _persistWellnessBoard();
  }

  void _addCustomHabit() {
    final text = _newHabitCtrl.text.trim();
    if (text.isEmpty) return;
    final label = text.startsWith('✨') ? text : '✨ $text';
    if (!_habits.contains(label)) {
      setState(() => _habits.add(label));
      _persistWellnessBoard();
    }
    _newHabitCtrl.clear();
  }

  // 4-7-8 Breathing Timer
  Timer? _breathTimer;
  bool _breathingActive = false;
  int _phaseIndex = 0; // 0: Inhale 4s, 1: Hold 7s, 2: Exhale 8s
  int _secondsLeft = 4;
  int _completedCycles = 0;

  // Guided Meditation & Focus Timer
  Timer? _medTimer;
  bool _medActive = false;
  int _medMinutes = 3;
  int _medSecondsLeft = 180;
  String _medAmbient = '🌧️ Yağmur Sesi';
  static const _ambientOptions = ['🌧️ Yağmur Sesi', '🌲 Orman Esintisi', '🌙 Gece Sessizliği'];

  static const _moodOptions = [
    (score: 1, label: 'Çok Kötü', emoji: '😞'),
    (score: 2, label: 'Durgun', emoji: '😕'),
    (score: 3, label: 'Normal', emoji: '😐'),
    (score: 4, label: 'İyi', emoji: '🙂'),
    (score: 5, label: 'Harika', emoji: '😄'),
  ];

  static const _breathPhases = [
    (title: 'Burnundan Yavaşça Nefes Al', seconds: 4, scale: 1.15),
    (title: 'Nefesini Tut', seconds: 7, scale: 1.15),
    (title: 'Ağzından Yavaşça Ver', seconds: 8, scale: 0.85),
  ];

  @override
  void dispose() {
    _breathTimer?.cancel();
    _medTimer?.cancel();
    _noteCtrl.dispose();
    _newHabitCtrl.dispose();
    super.dispose();
  }

  void _toggleMeditation() {
    if (_medActive) {
      _medTimer?.cancel();
      setState(() => _medActive = false);
      return;
    }
    setState(() {
      _medActive = true;
      if (_medSecondsLeft <= 0) _medSecondsLeft = _medMinutes * 60;
    });
    _medTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_medSecondsLeft <= 1) {
        _medTimer?.cancel();
        setState(() {
          _medActive = false;
          _medSecondsLeft = _medMinutes * 60;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎧 Meditasyon seansı tamamlandı! Harika bir mola verdiniz.')),
        );
      } else {
        setState(() => _medSecondsLeft--);
      }
    });
  }

  void _toggleBreathing() {
    if (_breathingActive) {
      _breathTimer?.cancel();
      setState(() {
        _breathingActive = false;
        _phaseIndex = 0;
        _secondsLeft = _breathPhases[0].seconds;
      });
      return;
    }

    setState(() {
      _breathingActive = true;
      _phaseIndex = 0;
      _secondsLeft = _breathPhases[0].seconds;
    });

    _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _breathPhases.length;
          if (_phaseIndex == 0) {
            _completedCycles++;
          }
          _secondsLeft = _breathPhases[_phaseIndex].seconds;
        }
      });
    });
  }

  Future<void> _saveMood() async {
    setState(() => _savingMood = true);
    try {
      final dateKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final moodObj = _moodOptions.firstWhere((m) => m.score == _selectedMood);
      await _firestore.saveMoodLog(
        clientUid: widget.profile.uid,
        clientName: widget.profile.adSoyad,
        dateKey: dateKey,
        moodScore: moodObj.score,
        moodEmoji: moodObj.emoji,
        moodLabel: moodObj.label,
        note: _noteCtrl.text,
        shareWithExpert: _shareWithExpert,
      );
      _noteCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bugünkü duygu günlüğünüz kaydedildi.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kaydedilemedi: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingMood = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPhase = _breathPhases[_phaseIndex];
    final totalH = _habits.isEmpty ? 1 : _habits.length;
    final doneH = _habits.where(_todayCompleted.contains).length;
    final pct = doneH / totalH;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // İYİ OLUŞ PANOSU & GÜNLÜK ALIŞKANLIK TAKİP SİSTEMİ
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '📋 İyi Oluş Panosu & Takip',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '🔥 $_streakDays Gün Seri',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bugünkü Hedefler: $doneH / ${_habits.length}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '%${(pct * 100).round()}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: pct,
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(99),
                  color: pct >= 1.0 ? AppTheme.successText : AppTheme.primary,
                ),
                const SizedBox(height: 10),
                if (!_boardLoaded)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else
                  ..._habits.map((h) {
                    final checked = _todayCompleted.contains(h);
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: checked,
                      onChanged: (_) => _toggleHabit(h),
                      title: Text(
                        h,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          decoration: checked ? TextDecoration.lineThrough : null,
                          color: checked ? AppTheme.textMuted : null,
                        ),
                      ),
                      secondary: _habits.length > 3
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 17),
                              onPressed: () {
                                setState(() {
                                  _habits.remove(h);
                                  _todayCompleted.remove(h);
                                });
                                _persistWellnessBoard();
                              },
                            )
                          : null,
                    );
                  }),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newHabitCtrl,
                        onSubmitted: (_) => _addCustomHabit(),
                        decoration: const InputDecoration(
                          hintText: 'Yeni günlük hedef ekle (ör: 10 sayfa kitap)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _addCustomHabit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      child: const Text('+ Ekle'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Günlük Duygu Günlüğü',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bugün kendinizi nasıl hissediyorsunuz?',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _moodOptions.map((m) {
                    final selected = _selectedMood == m.score;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedMood = m.score),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppTheme.primary.withValues(alpha: 0.14)
                                : const Color(0xFFF6F4EE),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? AppTheme.primary : Colors.transparent,
                              width: 1.8,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(m.emoji, style: const TextStyle(fontSize: 24)),
                              const SizedBox(height: 4),
                              Text(
                                '${m.score}/5',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                  color: selected ? AppTheme.primaryDark : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    _moodOptions.firstWhere((m) => m.score == _selectedMood).label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Kısa notunuz (isteğe bağlı)',
                    hintText: 'Bugünü etkileyen düşünceler veya olaylar...',
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Uzmanımla paylaş',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  value: _shareWithExpert,
                  onChanged: (v) => setState(() => _shareWithExpert = v),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _savingMood ? null : _saveMood,
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: Text(_savingMood ? 'Kaydediliyor...' : 'Bugünü Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.air_rounded, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Text(
                      '4-7-8 Nefes Egzersizi',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Sinir sistemini sakinleştirmek için 4 sn nefes al, 7 sn tut, 8 sn yavaşça ver.',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const SizedBox(height: 18),
                AnimatedScale(
                  scale: _breathingActive ? currentPhase.scale : 1.0,
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                  child: Container(
                    width: 152,
                    height: 152,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        center: Alignment(-0.35, -0.35),
                        colors: [AppTheme.primaryLight, AppTheme.primary],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.28),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _breathingActive ? '$_secondsLeft' : '4-7-8',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _breathingActive ? 'saniye' : 'hazır',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _breathingActive ? currentPhase.title : 'Başlamak için butona dokunun',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.primaryDark,
                  ),
                ),
                if (_completedCycles > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Tamamlanan döngü: $_completedCycles',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _toggleBreathing,
                  icon: Icon(_breathingActive ? Icons.stop_rounded : Icons.play_arrow_rounded),
                  label: Text(_breathingActive ? 'Durdur' : 'Egzersizi Başlat'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '5-4-3-2-1 Topraklanma Tekniği',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                _groundingRow('5', 'Etrafında görebildiğin 5 nesneyi adlandır.'),
                _groundingRow('4', 'Dokunabildiğin 4 farklı yüzeyi hisset.'),
                _groundingRow('3', 'Duyabildiğin 3 farklı sese odaklan.'),
                _groundingRow('2', 'Alabildiğin 2 kokuyu fark et.'),
                _groundingRow('1', 'Ağzındaki 1 tadı veya derin bir nefesi hisset.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Guided Meditation & Ambient Focus Timer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🎧 Rehberli Meditasyon & Rahatlama',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppTheme.primaryDark),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: _ambientOptions.map((amb) {
                    return ChoiceChip(
                      label: Text(amb, style: const TextStyle(fontSize: 12)),
                      selected: _medAmbient == amb,
                      onSelected: (_) => setState(() => _medAmbient = amb),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final m in [3, 5, 10])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$m dk'),
                          selected: _medMinutes == m,
                          onSelected: _medActive
                              ? null
                              : (_) => setState(() {
                                    _medMinutes = m;
                                    _medSecondsLeft = m * 60;
                                  }),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '${(_medSecondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_medSecondsLeft % 60).toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _toggleMeditation,
                    icon: Icon(_medActive ? Icons.pause_rounded : Icons.self_improvement_rounded),
                    label: Text(_medActive ? 'Duraklat ($_medAmbient)' : 'Meditasyonu Başlat'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Self-Assessment Psychological Scales Card
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
              child: const Icon(Icons.assignment_turned_in_rounded, color: AppTheme.primary),
            ),
            title: const Text('📝 Öz-Değerlendirme Testleri', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text(
              'Stres, kaygı farkındalığı ve uyku kalitesi ölçekleriyle kendinizi değerlendirin.',
              style: TextStyle(fontSize: 12.5),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SelfAssessmentScreen()),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Psychoeducation Guides Library
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
              child: const Icon(Icons.menu_book_rounded, color: AppTheme.primary),
            ),
            title: const Text('📚 Psikoeğitim Kütüphanesi', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text(
              'Kaygı, sağlıklı sınırlar, uyku hijyeni ve ilk seans hazırlık rehberleri.',
              style: TextStyle(fontSize: 12.5),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GuidesScreen()),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Personal Safety Plan & Gratitude Journal
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
              child: const Icon(Icons.health_and_safety_rounded, color: AppTheme.primary),
            ),
            title: const Text('🆘 Güvenlik Planı & 📓 Şükran Günlüğü', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text(
              'Kişisel sakinleşme kartınız, güvendiğiniz yakınınız ve iyi anılar arşivi.',
              style: TextStyle(fontSize: 12.5),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SafetyAndGratitudeScreen()),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          '📊 Haftalık Duygu Grafiğim & Kayıtlarım',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 8),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _firestore.watchMoodLogs(widget.profile.uid),
          builder: (context, snapshot) {
            final logs = snapshot.data ?? [];
            if (logs.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Henüz kayıt yok. Yukarıdan ilk duygu kaydınızı ekleyebilirsiniz.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              );
            }
            final recent7 = logs.take(7).toList().reversed.toList();
            final avg = recent7.fold<double>(
                  0,
                  (sum, l) => sum + ((l['puan'] is num) ? (l['puan'] as num).toDouble() : 3.0),
                ) /
                recent7.length;
            return Column(
              children: [
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Son 7 Kayıt Eğilimi', style: TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              'Ort: ${avg.toStringAsFixed(1)}/5',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primary),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                final summary = recent7
                                    .map((l) => '${l['tarih']}: ${l['puan']}/5 (${l['etiket']})')
                                    .join('\n');
                                Clipboard.setData(
                                  ClipboardData(
                                    text: 'MeetPsychology Son 7 Gün Duygu Özeti (Ort: ${avg.toStringAsFixed(1)}/5):\n$summary',
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('📄 7 günlük duygu özeti kopyalandı — uzmanınızla paylaşabilirsiniz!')),
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 15),
                              label: const Text('Özeti Kopyala', style: TextStyle(fontSize: 11.5)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 110,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _MoodChartPainter(
                              scores: recent7
                                  .map((l) => (l['puan'] is num) ? (l['puan'] as num).toDouble() : 3.0)
                                  .toList(),
                              labels: recent7
                                  .map((l) {
                                    final t = (l['tarih'] ?? '').toString();
                                    return t.length >= 10 ? t.substring(5, 10) : t;
                                  })
                                  .toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ...logs.take(7).map((log) {
                  final score = (log['puan'] is num) ? (log['puan'] as num).toInt() : 3;
                  final emoji = _moodOptions
                      .firstWhere((m) => m.score == score, orElse: () => _moodOptions[2])
                      .emoji;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Text(emoji, style: const TextStyle(fontSize: 26)),
                      title: Text(
                        '${log['etiket'] ?? 'Kayıt'} (${log['tarih'] ?? ''})',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      subtitle: (log['not'] ?? '').toString().isNotEmpty
                          ? Text((log['not'] ?? '').toString())
                          : null,
                      trailing: Text(
                        '$score/5',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _groundingRow(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13.5, height: 1.3)),
          ),
        ],
      ),
    );
  }
}

class _MoodChartPainter extends CustomPainter {
  final List<double> scores;
  final List<String> labels;
  _MoodChartPainter({required this.scores, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.isEmpty) return;
    final chartH = size.height - 22;
    final gridPaint = Paint()
      ..color = const Color(0xFFE5DDD4)
      ..strokeWidth = 1;

    for (int i = 1; i <= 5; i++) {
      final y = chartH - ((i - 1) / 4) * (chartH - 12) - 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pts = <Offset>[];
    final stepX = scores.length == 1 ? 0.0 : (size.width - 28) / (scores.length - 1);
    for (int i = 0; i < scores.length; i++) {
      final x = scores.length == 1 ? size.width * 0.5 : 14 + i * stepX;
      final clamped = scores[i].clamp(1.0, 5.0);
      final y = chartH - ((clamped - 1) / 4) * (chartH - 12) - 6;
      pts.add(Offset(x, y));
    }

    if (pts.length >= 2) {
      final linePaint = Paint()
        ..color = AppTheme.primary
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (int i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()..color = AppTheme.primary;
    final innerDot = Paint()..color = Colors.white;
    for (int i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 5.5, dotPaint);
      canvas.drawCircle(pts[i], 2.5, innerDot);
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts[i].dx - tp.width * 0.5, size.height - 14));
    }
  }

  @override
  bool shouldRepaint(covariant _MoodChartPainter oldDelegate) => oldDelegate.scores != scores;
}
