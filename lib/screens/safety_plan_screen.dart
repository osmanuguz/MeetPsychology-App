import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../services/app_lock_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class SafetyAndGratitudeScreen extends StatefulWidget {
  const SafetyAndGratitudeScreen({super.key});

  @override
  State<SafetyAndGratitudeScreen> createState() => _SafetyAndGratitudeScreenState();
}

class _SafetyAndGratitudeScreenState extends State<SafetyAndGratitudeScreen> {
  final _firestore = FirestoreService();
  final _calmCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _gratitudeCtrl = TextEditingController();

  List<Map<String, String>> _gratitudeLogs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    var plan = await AppPreferencesService.getSafetyPlan();
    var logs = await AppPreferencesService.getGratitudeLogs();
    if (uid != null) {
      try {
        final remotePlan = await _firestore.getSafetyPlan(uid);
        if (remotePlan.isNotEmpty) plan = remotePlan;
        final remoteLogs = await _firestore.getGratitudeLogs(uid);
        if (remoteLogs.isNotEmpty) logs = remoteLogs;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _calmCtrl.text = plan['calm'] ?? 'Derin nefes almak, yürüyüşe çıkmak, sevdiğim müziği açmak';
      _contactNameCtrl.text = plan['contactName'] ?? '';
      _contactPhoneCtrl.text = plan['contactPhone'] ?? '';
      _gratitudeLogs = logs;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _calmCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _gratitudeCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePlan() async {
    final plan = {
      'calm': _calmCtrl.text.trim(),
      'contactName': _contactNameCtrl.text.trim(),
      'contactPhone': _contactPhoneCtrl.text.trim(),
    };
    await AppPreferencesService.saveSafetyPlan(plan);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.saveSafetyPlan(uid, plan);
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('🆘 Kişisel Güvenlik Planınız web & mobilde senkronize kaydedildi.')),
    );
  }

  Future<void> _addGratitude() async {
    if (_gratitudeCtrl.text.trim().isEmpty) return;
    final date = DateFormat('dd.MM.yyyy').format(DateTime.now());
    final text = _gratitudeCtrl.text.trim();
    await AppPreferencesService.addGratitudeLog(date, text);
    _gratitudeCtrl.clear();
    final updated = [{'date': date, 'text': text}, ..._gratitudeLogs].take(30).toList();
    if (mounted) setState(() => _gratitudeLogs = updated);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.saveGratitudeLogs(uid, updated);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('🆘 Güvenlik Planı & 📓 Şükran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '🆘 Kişisel Güvenlik Planım',
                    style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Zorlandığınız anlarda hızlıca başvurabileceğiniz kişisel sakinleşme kartınız:',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _calmCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Beni sakinleştiren 3 şey'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _contactNameCtrl,
                    decoration: const InputDecoration(labelText: 'Arayabileceğim güvendiğim yakınım (Ad)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _contactPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Yakınımın telefon numarası'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _savePlan,
                          child: const Text('Planı Kaydet'),
                        ),
                      ),
                      if (_contactPhoneCtrl.text.trim().isNotEmpty) ...[
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(Uri.parse('tel:${_contactPhoneCtrl.text.trim()}')),
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Ara'),
                        ),
                      ],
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '📓 Şükran & Olumlu Düşünce Günlüğü',
                    style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bugün yüzünüzü güldüren veya size iyi gelen küçük bir anı yazın:',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _gratitudeCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'Örn: Sabah kahvemi sakin içtim, arkadaşım aradı...'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _addGratitude,
                    icon: const Icon(Icons.favorite_outline_rounded, size: 18),
                    label: const Text('İyi Anılarıma Ekle'),
                  ),
                ],
              ),
            ),
          ),
          if (_gratitudeLogs.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('İyi Anılarım', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 8),
            for (final log in _gratitudeLogs)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded, color: AppTheme.accentWarm),
                  title: Text(log['text'] ?? '', style: const TextStyle(fontSize: 13.5)),
                  subtitle: Text(log['date'] ?? '', style: const TextStyle(fontSize: 11.5)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
