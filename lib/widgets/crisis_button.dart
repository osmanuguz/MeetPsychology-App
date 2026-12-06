import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CrisisSupportButton extends StatelessWidget {
  const CrisisSupportButton({super.key});

  void _showCrisisSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.emergency_rounded, color: AppTheme.danger, size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Acil Psikolojik Destek Hatları',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Kendinize veya bir başkasına zarar verme düşünceniz varsa lütfen vakit kaybetmeden aşağıdaki ücretsiz 7/24 hatları arayın:',
                style: TextStyle(fontSize: 13.5, color: Colors.black87),
              ),
              const SizedBox(height: 14),
              _lineTile('112', 'Acil Çağrı Merkezi (7/24 Ücretsiz)'),
              _lineTile('182', 'MHRS Psikiyatri & Sağlık Randevu Hattı'),
              _lineTile('183', 'Sosyal Destek ve Danışma Hattı'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Anladım'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lineTile(String number, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF3C4C4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.danger,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Acil Destek (112 / 183)',
      icon: const Icon(Icons.health_and_safety_rounded, color: AppTheme.danger),
      onPressed: () => _showCrisisSheet(context),
    );
  }
}
