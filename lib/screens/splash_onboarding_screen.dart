import 'package:flutter/material.dart';
import '../services/app_lock_service.dart';
import '../theme/app_theme.dart';

class BrandedSplashGate extends StatefulWidget {
  final Widget child;
  const BrandedSplashGate({super.key, required this.child});

  @override
  State<BrandedSplashGate> createState() => _BrandedSplashGateState();
}

class _BrandedSplashGateState extends State<BrandedSplashGate> {
  bool _splashDone = false;
  bool _showOnboarding = false;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final results = await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 950)),
      AppPreferencesService.isOnboardingDone(),
      AppPreferencesService.getPin(),
    ]);
    if (!mounted) return;
    final onboardingDone = results[1] as bool;
    final pin = results[2] as String?;
    setState(() {
      _splashDone = true;
      _showOnboarding = !onboardingDone;
      _locked = pin != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const MeetBrandMark(size: 84),
              const SizedBox(height: 18),
              const Text(
                'MeetPsychology',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Güvenli Psikolojik Danışmanlık & İyi Oluş',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13.5),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
              ),
            ],
          ),
        ),
      );
    }

    if (_showOnboarding) {
      return _OnboardingFlow(
        onFinish: () async {
          await AppPreferencesService.markOnboardingDone();
          if (mounted) setState(() => _showOnboarding = false);
        },
      );
    }

    if (_locked) {
      return _UnlockWrapper(
        onUnlocked: () => setState(() => _locked = false),
      );
    }

    return widget.child;
  }
}

class _UnlockWrapper extends StatelessWidget {
  final VoidCallback onUnlocked;
  const _UnlockWrapper({required this.onUnlocked});

  @override
  Widget build(BuildContext context) {
    // Lazy import avoidance handled cleanly via direct widget
    return _PinGateShim(onUnlocked: onUnlocked);
  }
}

class _PinGateShim extends StatefulWidget {
  final VoidCallback onUnlocked;
  const _PinGateShim({required this.onUnlocked});

  @override
  State<_PinGateShim> createState() => _PinGateShimState();
}

class _PinGateShimState extends State<_PinGateShim> {
  String _pin = '';
  String? _err;

  Future<void> _tap(String d) async {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += d;
      _err = null;
    });
    if (_pin.length == 4) {
      final saved = await AppPreferencesService.getPin();
      if (!mounted) return;
      if (saved == null || saved == _pin) {
        widget.onUnlocked();
      } else {
        setState(() {
          _err = 'Hatalı PIN, tekrar deneyin.';
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const MeetBrandMark(size: 56),
                const SizedBox(height: 16),
                const Text(
                  'Gizlilik PIN Kilidi',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    4,
                    (i) => Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _pin.length ? Colors.white : Colors.transparent,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
                if (_err != null) ...[
                  const SizedBox(height: 10),
                  Text(_err!, style: const TextStyle(color: Color(0xFFFFD1D9))),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: 240,
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                        _btn(d, () => _tap(d)),
                      const SizedBox.shrink(),
                      _btn('0', () => _tap('0')),
                      _btn('⌫', () {
                        if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _btn(String t, VoidCallback onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _OnboardingFlow extends StatefulWidget {
  final Future<void> Function() onFinish;
  const _OnboardingFlow({required this.onFinish});

  @override
  State<_OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<_OnboardingFlow> {
  final _ctrl = PageController();
  int _idx = 0;

  static const _slides = [
    (
      icon: Icons.verified_user_rounded,
      title: 'Onaylı Uzmanlarla Güvenli Seanslar',
      desc: 'Klinik psikolog ve PDR uzmanlarını inceleyin, takviminize uygun görüntülü seans planlayın.',
    ),
    (
      icon: Icons.auto_awesome_rounded,
      title: '7/24 AI Ön Destek & İyi Oluş',
      desc: 'Canlı yapay zekâ asistanıyla konuşun, haftalık duygu grafiğinizi ve nefes egzersizlerinizi takip edin.',
    ),
    (
      icon: Icons.lock_outline_rounded,
      title: 'Gizliliğiniz Her Şeyden Önemli',
      desc: 'KVKK uyumlu sohbet geçmişi, kişisel PIN kilidi ve tek tıkla 112 / 183 acil destek erişimi.',
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onFinish,
                child: const Text('Atla'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _idx = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            gradient: AppTheme.brandMarkGradient,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(s.icon, color: Colors.white, size: 46),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.desc,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14.5, color: AppTheme.textMuted, height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _idx == i ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _idx == i ? AppTheme.primary : AppTheme.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_idx < _slides.length - 1) {
                      _ctrl.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
                    } else {
                      widget.onFinish();
                    }
                  },
                  child: Text(_idx == _slides.length - 1 ? 'Başlayalım' : 'Devam Et'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
