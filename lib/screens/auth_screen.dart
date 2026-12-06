import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _authService = AuthService();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _specCtrl = TextEditingController(text: 'Klinik Psikoloji');

  bool _isRegister = false;
  String _role = 'danisan';
  bool _kvkkAccepted = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 6) {
      setState(() => _error = 'Geçerli bir e-posta ve en az 6 karakterli şifre girin.');
      return;
    }
    if (_isRegister && _nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Lütfen ad soyad bilginizi girin.');
      return;
    }
    if (_isRegister && !_kvkkAccepted) {
      setState(() => _error = 'Devam etmek için KVKK aydınlatma metnini onaylamalısınız.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_isRegister) {
        await _authService.register(
          adSoyad: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
          role: _role,
          uzmanlik: _specCtrl.text.trim().isEmpty ? 'Klinik Psikoloji' : _specCtrl.text.trim(),
        );
      } else {
        await _authService.signIn(_emailCtrl.text, _passCtrl.text);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'İşlem başarısız: ${e.toString().replaceAll('Exception: ', '')}');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Şifre sıfırlama bağlantısı için önce e-posta adresinizi yazın.');
      return;
    }
    try {
      await _authService.sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.')),
      );
    } catch (e) {
      setState(() => _error = 'Sıfırlama hatası: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.spa_rounded, color: Colors.white, size: 46),
                        SizedBox(height: 10),
                        Text(
                          'MeetPsychology',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Güvenli Online Psikolojik Danışmanlık & İyi Oluş',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: false, label: Text('Giriş Yap')),
                              ButtonSegment(value: true, label: Text('Kayıt Ol')),
                            ],
                            selected: {_isRegister},
                            onSelectionChanged: (s) => setState(() {
                              _isRegister = s.first;
                              _error = null;
                            }),
                          ),
                          const SizedBox(height: 16),
                          if (_isRegister) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Ad Soyad',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Danışan'),
                                    selected: _role == 'danisan',
                                    onSelected: (_) => setState(() => _role = 'danisan'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Psikolog / Uzman'),
                                    selected: _role == 'uzman',
                                    onSelected: (_) => setState(() => _role = 'uzman'),
                                  ),
                                ),
                              ],
                            ),
                            if (_role == 'uzman') ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _specCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Uzmanlık Alanı',
                                  prefixIcon: Icon(Icons.psychology_outlined),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'E-posta',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Şifre',
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                          ),
                          if (_isRegister) ...[
                            const SizedBox(height: 8),
                            CheckboxListTile(
                              value: _kvkkAccepted,
                              onChanged: (v) => setState(() => _kvkkAccepted = v ?? false),
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: const Text(
                                'KVKK Aydınlatma Metni ve Gizlilik Politikasını onaylıyorum.',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AppTheme.danger,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(_isRegister ? 'Hesap Oluştur' : 'Giriş Yap'),
                          ),
                          if (!_isRegister)
                            TextButton(
                              onPressed: _resetPassword,
                              child: const Text('Şifremi Unuttum'),
                            ),
                        ],
                      ),
                    ),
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
