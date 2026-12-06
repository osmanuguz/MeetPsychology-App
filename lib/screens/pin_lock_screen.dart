import 'package:flutter/material.dart';
import '../services/app_lock_service.dart';
import '../theme/app_theme.dart';

class PinLockScreen extends StatefulWidget {
  final bool isSetupMode;
  final VoidCallback onUnlocked;

  const PinLockScreen({
    super.key,
    this.isSetupMode = false,
    required this.onUnlocked,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  String? _firstPin;
  String? _error;

  Future<void> _onDigit(String digit) async {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _error = null;
    });
    if (_entered.length < 4) return;

    if (widget.isSetupMode) {
      if (_firstPin == null) {
        setState(() {
          _firstPin = _entered;
          _entered = '';
        });
      } else if (_firstPin == _entered) {
        await AppPreferencesService.setPin(_entered);
        if (!mounted) return;
        widget.onUnlocked();
      } else {
        setState(() {
          _error = 'PIN kodları eşleşmedi, tekrar deneyin.';
          _firstPin = null;
          _entered = '';
        });
      }
      return;
    }

    final saved = await AppPreferencesService.getPin();
    if (!mounted) return;
    if (saved == null || saved == _entered) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = 'Hatalı PIN kodu. Tekrar deneyin.';
        _entered = '';
      });
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isSetupMode
        ? (_firstPin == null ? 'Yeni 4 Haneli PIN Belirleyin' : 'PIN Kodunu Tekrar Girin')
        : 'Gizlilik Kilidi';
    final subtitle = widget.isSetupMode
        ? 'Duygu günlüğünüz ve sohbetleriniz için kişisel şifre oluşturun.'
        : 'Devam etmek için 4 haneli PIN kodunuzu girin.';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const MeetBrandMark(size: 58),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13.5),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _entered.length;
                  return Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? Colors.white : Colors.transparent,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  );
                }),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: const TextStyle(color: Color(0xFFFFD1D9), fontWeight: FontWeight.w700),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: 260,
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  children: [
                    for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                      _keyBtn(d, () => _onDigit(d)),
                    widget.isSetupMode
                        ? _keyBtn('İptal', () => Navigator.pop(context), isSmall: true)
                        : const SizedBox.shrink(),
                    _keyBtn('0', () => _onDigit('0')),
                    _keyBtn('⌫', _onBackspace),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _keyBtn(String label, VoidCallback onTap, {bool isSmall = false}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 14 : 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
