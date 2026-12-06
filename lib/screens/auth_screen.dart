import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  final bool initialLogin;
  final String initialRole;
  final bool showBackButton;

  const AuthScreen({
    super.key,
    this.initialLogin = true,
    this.initialRole = 'danisan',
    this.showBackButton = false,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = AuthService();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _specCtrl = TextEditingController(text: 'Klinik Psikoloji');

  late bool _isLogin;
  late String _role;
  bool _kvkkAccepted = false;
  bool _consentAccepted = false;
  bool _loading = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.initialLogin;
    _role = widget.initialRole;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  String _friendlyAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'account-exists-with-different-credential':
          return 'Bu e-posta adresi daha önce E-posta/Şifre ile kayıt edilmiş. Lütfen e-posta ve şifrenizle giriş yapın.';
        case 'invalid-credential':
        case 'wrong-password':
          return 'E-posta veya şifre hatalı.';
        case 'user-not-found':
          return 'Bu e-posta ile kayıtlı hesap bulunamadı.';
        case 'email-already-in-use':
          return 'Bu e-posta adresi zaten kullanımda.';
        case 'network-request-failed':
          return 'İnternet bağlantınızı kontrol edin.';
        case 'web-context-canceled':
        case 'canceled':
          return 'Google girişi iptal edildi.';
        default:
          return '${e.message ?? e.code} (${e.code})';
      }
    }
    return e.toString().replaceAll('Exception: ', '');
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _info = null;
    });

    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 6) {
      setState(() => _error = 'Geçerli bir e-posta ve en az 6 karakterli şifre girin.');
      return;
    }

    if (!_isLogin) {
      if (_nameCtrl.text.trim().length < 2) {
        setState(() => _error = 'Lütfen ad soyad bilginizi girin.');
        return;
      }
      if (!_kvkkAccepted || !_consentAccepted) {
        setState(() => _error = 'Devam etmek için KVKK Aydınlatma Metni ve Açık Rıza onaylarını işaretlemelisiniz.');
        return;
      }
    }

    setState(() => _loading = true);
    try {
      if (_isLogin) {
        await _auth.signIn(_emailCtrl.text, _passCtrl.text);
      } else {
        await _auth.register(
          adSoyad: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
          role: _role,
          uzmanlik: _specCtrl.text.trim().isEmpty ? 'Klinik Psikoloji' : _specCtrl.text.trim(),
        );
      }
      if (mounted && widget.showBackButton && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'İşlem başarısız: ${_friendlyAuthError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleAuth() async {
    setState(() {
      _error = null;
      _info = null;
    });

    if (!_isLogin) {
      if (!_kvkkAccepted || !_consentAccepted) {
        setState(
          () => _error =
              'Google ile kayıt olmak için KVKK ve Açık Rıza onaylarını işaretlemelisiniz.',
        );
        return;
      }
      if (_role == 'uzman' && _specCtrl.text.trim().isEmpty) {
        setState(
          () => _error =
              'Psikolog / Yardımcı kaydı için Ünvan / Uzmanlık alanını doldurmalısınız.',
        );
        return;
      }
    }

    setState(() => _loading = true);
    try {
      await _auth.signInWithGoogle(
        role: _role,
        uzmanlik: _specCtrl.text.trim(),
      );
      if (mounted && widget.showBackButton && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Google ile giriş başarısız: ${_friendlyAuthError(e)}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Şifre sıfırlama bağlantısı almak için önce e-posta adresinizi yazın.');
      return;
    }
    try {
      await _auth.sendPasswordReset(email);
      setState(() {
        _error = null;
        _info = 'Şifre sıfırlama bağlantısı $email adresine gönderildi. Gelen kutunuzu ve spam klasörünü kontrol edin.';
      });
    } catch (e) {
      setState(() => _error = 'Şifre sıfırlama e-postası gönderilemedi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppTheme.darkBgSurface : AppTheme.bgSurface;
    final softBg = isDark ? AppTheme.darkBgSoft : AppTheme.bgSoft;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;
    final muted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final primaryColor = isDark ? AppTheme.darkPrimary : AppTheme.primary;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.fromLTRB(26, 22, 26, 28),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: isDark ? 0.25 : 0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (widget.showBackButton)
                          TextButton.icon(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: muted,
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 17),
                            label: const Text('Ana Sayfaya Dön', style: TextStyle(fontSize: 12.5)),
                          )
                        else
                          const SizedBox.shrink(),
                        const ThemeToggleButton(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const MeetBrandMark(size: 38),
                        const SizedBox(width: 11),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MeetPsychology',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: isDark ? AppTheme.darkPrimaryLight : AppTheme.primary,
                              ),
                            ),
                            Text(
                              'Güvenli Psikolojik Danışmanlık',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isLogin ? 'Hesabınıza Giriş Yapın' : 'Yeni Hesap Oluşturun',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLogin
                          ? 'Seanslarınıza, duygu günlüğünüze ve mesajlarınıza erişin.'
                          : 'Danışan veya uzman olarak MeetPsychology topluluğuna katılın.',
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                    const SizedBox(height: 18),

                    if (_info != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: AppTheme.successBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFBFE4CC)),
                        ),
                        child: Text(
                          _info!,
                          style: const TextStyle(
                            color: AppTheme.successText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: AppTheme.dangerBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF3C6CD)),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: AppTheme.danger, fontSize: 13),
                        ),
                      ),

                    if (!_isLogin) ...[
                      // Exact .role-switch from AuthPage.jsx
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: softBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _roleSwitchBtn(
                                label: 'Danışanım',
                                active: _role == 'danisan',
                                primaryColor: primaryColor,
                                muted: muted,
                                onTap: () => setState(() => _role = 'danisan'),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _roleSwitchBtn(
                                label: 'Psikolog / Yardımcı',
                                active: _role == 'uzman',
                                primaryColor: primaryColor,
                                muted: muted,
                                onTap: () => setState(() => _role = 'uzman'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(hintText: 'Ad Soyad'),
                      ),
                      const SizedBox(height: 12),
                      if (_role == 'uzman') ...[
                        TextField(
                          controller: _specCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Ünvan / Uzmanlık (Örn: Klinik Psikolog, PDR)',
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],

                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'E-posta'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(hintText: 'Şifre (en az 6 karakter)'),
                    ),

                    if (_isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _resetPassword,
                          child: Text(
                            'Şifremi Unuttum?',
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        value: _kvkkAccepted,
                        onChanged: (v) => setState(() => _kvkkAccepted = v ?? false),
                        title: const Text(
                          'KVKK Aydınlatma Metni\'ni okudum ve onaylıyorum.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        value: _consentAccepted,
                        onChanged: (v) => setState(() => _consentAccepted = v ?? false),
                        title: const Text(
                          'Açık Rıza Metni\'ni kabul ediyorum.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(_isLogin ? 'Giriş Yap' : 'Kayıt Ol'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: Divider(color: borderColor)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('veya', style: TextStyle(fontSize: 12, color: muted)),
                        ),
                        Expanded(child: Divider(color: borderColor)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _googleAuth,
                      icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
                      label: Text(_isLogin ? 'Google ile Giriş Yap' : 'Google ile Kayıt Ol'),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLogin ? 'Hesabınız yok mu?' : 'Zaten hesabınız var mı?',
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _isLogin = !_isLogin;
                            _error = null;
                            _info = null;
                          }),
                          child: Text(
                            _isLogin ? 'Kayıt Ol' : 'Giriş Yap',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleSwitchBtn({
    required String label,
    required bool active,
    required Color primaryColor,
    required Color muted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
