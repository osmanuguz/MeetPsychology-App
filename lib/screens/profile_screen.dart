import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/app_lock_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'pin_lock_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile profile;
  const ProfileScreen({super.key, required this.profile});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _specCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _feeCtrl;
  bool _saving = false;
  bool _hasPin = false;
  bool _reminderOn = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.adSoyad);
    _specCtrl = TextEditingController(text: widget.profile.uzmanlik);
    _bioCtrl = TextEditingController(text: widget.profile.biyografi);
    _feeCtrl = TextEditingController(text: widget.profile.ucret.toString());
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final pin = await AppPreferencesService.getPin();
    final rem = await AppPreferencesService.isReminderEnabled();
    if (!mounted) return;
    setState(() {
      _hasPin = pin != null;
      _reminderOn = rem;
    });
  }

  Future<void> _togglePin(bool enable) async {
    if (!enable) {
      await AppPreferencesService.setPin(null);
      if (!mounted) return;
      setState(() => _hasPin = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN gizlilik kilidi kapatıldı.')),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => PinLockScreen(
          isSetupMode: true,
          onUnlocked: () => Navigator.pop(ctx),
        ),
      ),
    );
    await _loadPrefs();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specCtrl.dispose();
    _bioCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'adSoyad': _nameCtrl.text.trim(),
      };
      if (widget.profile.role == 'uzman') {
        data['uzmanlik'] = _specCtrl.text.trim();
        data['biyografi'] = _bioCtrl.text.trim();
        data['ucret'] = int.tryParse(_feeCtrl.text.trim()) ?? widget.profile.ucret;
      }
      await _auth.updateProfile(widget.profile.uid, data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil bilgileriniz güncellendi.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Güncelleme hatası: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpert = widget.profile.role == 'uzman';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
                  child: const Icon(Icons.person_rounded, color: AppTheme.primaryDark, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile.adSoyad,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.profile.email,
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isExpert ? 'Uzman Psikolog' : 'Danışan',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Hesap Bilgileri',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Ad Soyad'),
                ),
                if (isExpert) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _specCtrl,
                    decoration: const InputDecoration(labelText: 'Uzmanlık Alanı'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _feeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Seans Ücreti (₺)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bioCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Kısa Biyografi'),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Kaydediliyor...' : 'Değişiklikleri Kaydet'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.lock_outline_rounded, color: AppTheme.primary),
                  title: const Text('Gizlilik PIN Kilidi', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    _hasPin ? '4 haneli PIN koruması aktif' : 'Duygu günlüğü ve sohbetler için PIN koy',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _hasPin,
                  onChanged: _togglePin,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primary),
                  title: const Text('Seans & Günlük Hatırlatıcı', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Yaklaşan seanslar ve günlük iyi oluş hatırlatması', style: TextStyle(fontSize: 12)),
                  value: _reminderOn,
                  onChanged: (v) async {
                    await AppPreferencesService.setReminderEnabled(v);
                    if (mounted) setState(() => _reminderOn = v);
                  },
                ),
                const Divider(height: 1),
                ValueListenableBuilder<String>(
                  valueListenable: AppPreferencesService.lang,
                  builder: (_, currentLang, _) => ListTile(
                    leading: const Icon(Icons.language_rounded, color: AppTheme.primary),
                    title: const Text('Uygulama Dili', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(currentLang == 'en' ? 'English' : 'Türkçe', style: const TextStyle(fontSize: 12)),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'tr', label: Text('TR')),
                        ButtonSegment(value: 'en', label: Text('EN')),
                      ],
                      selected: {currentLang},
                      onSelectionChanged: (s) async {
                        await AppPreferencesService.setLanguage(s.first);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.first == 'en' ? 'Language preference saved: English' : 'Dil tercihi kaydedildi: Türkçe',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => _auth.signOut(),
          icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
          label: const Text('Çıkış Yap', style: TextStyle(color: AppTheme.danger)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFF3C4C4)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
