import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../utils/session_links.dart';
import '../widgets/crisis_button.dart';
import 'expert_exam_screen.dart';
import 'profile_screen.dart';
import 'session_chat_screen.dart';

class ExpertHomeScreen extends StatefulWidget {
  final UserProfile profile;
  const ExpertHomeScreen({super.key, required this.profile});

  @override
  State<ExpertHomeScreen> createState() => _ExpertHomeScreenState();
}

class _ExpertHomeScreenState extends State<ExpertHomeScreen> {
  final _firestore = FirestoreService();
  int _tabIndex = 0;
  String _statusFilter = 'tumu';

  @override
  Widget build(BuildContext context) {
    final titles = ['Uzman Paneli', 'Profilim'];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const MeetBrandMark(size: 32),
            const SizedBox(width: 10),
            Text(titles[_tabIndex]),
          ],
        ),
        actions: const [
          ThemeToggleButton(),
          CrisisSupportButton(),
          SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildAppointmentsTab(),
          ProfileScreen(profile: widget.profile),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Randevular',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentsTab() {
    return StreamBuilder<List<Appointment>>(
      stream: _firestore.watchExpertAppointments(widget.profile.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data ?? [];
        final pendingCount = all.where((a) => a.durum == 'bekliyor').length;
        final confirmedCount = all.where((a) => a.durum == 'onaylandi').length;
        final doneCount = all.where((a) => a.durum == 'tamamlandi').length;

        final filtered = _statusFilter == 'tumu'
            ? all
            : all.where((a) => a.durum == _statusFilter).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (widget.profile.onayDurumu == 'bekliyor' || widget.profile.status == 'sinav_bekliyor')
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEBD097)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🩺 Uzman Onay Sınavı Bekliyor: Yeterlilik sınavını mobil uygulamadan tamamlayarak hesabınızı hemen aktif edebilirsiniz.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF8A5800), fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ExpertExamScreen(profile: widget.profile)),
                      ),
                      icon: const Icon(Icons.quiz_rounded, size: 18),
                      label: const Text('Yeterlilik Sınavını Çöz'),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                _statCard('Bekleyen', pendingCount, const Color(0xFF9C6500)),
                const SizedBox(width: 8),
                _statCard('Onaylı', confirmedCount, AppTheme.primary),
                const SizedBox(width: 8),
                _statCard('Tamamlanan', doneCount, const Color(0xFF1E4E8C)),
              ],
            ),
            const SizedBox(height: 10),
            // Expert Earnings & Performance Summary Card
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: AppTheme.aiBannerGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '💼 Tahmini Seans Geliri',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '₺${doneCount * widget.profile.ucret}',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '⭐ ${widget.profile.ortalamaPuan.toStringAsFixed(1)} / 5.0',
                        style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      Text(
                        '${widget.profile.degerlendirmeSayisi} değerlendirme',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('tumu', 'Tümü (${all.length})'),
                  const SizedBox(width: 8),
                  _filterChip('bekliyor', 'Bekleyen'),
                  const SizedBox(width: 8),
                  _filterChip('onaylandi', 'Onaylandı'),
                  const SizedBox(width: 8),
                  _filterChip('tamamlandi', 'Tamamlandı'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Bu filtrede randevu bulunmuyor.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                ),
              )
            else
              ...filtered.map(_appointmentCard),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, int value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color),
              ),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _statusFilter == key,
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }

  Widget _appointmentCard(Appointment appt) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appt.danisanAd,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
                Text(
                  appt.durum.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${appt.tarih}  •  ${appt.saat}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (appt.not.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Danışan Notu: ${appt.not}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (appt.durum == 'bekliyor') ...[
                  FilledButton.icon(
                    onPressed: () => _firestore.updateAppointmentStatus(appt.id, 'onaylandi'),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Onayla'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _firestore.updateAppointmentStatus(appt.id, 'iptal'),
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.danger),
                    label: const Text('Reddet', style: TextStyle(color: AppTheme.danger)),
                  ),
                ],
                if (appt.durum == 'onaylandi') ...[
                  FilledButton.icon(
                    onPressed: () => openVideoSession(appt),
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text('Görüntülü Seans'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _firestore.updateAppointmentStatus(appt.id, 'tamamlandi'),
                    icon: const Icon(Icons.task_alt_rounded, size: 18),
                    label: const Text('Tamamla'),
                  ),
                ],
                if (appt.durum == 'onaylandi' || appt.durum == 'tamamlandi')
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SessionChatScreen(
                            appointment: appt,
                            currentUser: widget.profile,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    label: const Text('Sohbet'),
                  ),
                TextButton.icon(
                  onPressed: () => _openPrivateNoteSheet(appt),
                  icon: const Icon(Icons.lock_outline_rounded, size: 18),
                  label: const Text('Özel Klinik Not'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPrivateNoteSheet(Appointment appt) async {
    final existing = await _firestore.getPrivateExpertNote(widget.profile.uid, appt.danisanId);
    if (!mounted) return;
    final ctrl = TextEditingController(text: existing);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${appt.danisanAd} — Özel Klinik Not',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bu notlar yalnızca sizin tarafınızdan görüntülenebilir.',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Seans gözlemleri, takip planı, çalışma notları...',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        setModalState(() => saving = true);
                        await _firestore.savePrivateExpertNote(
                          expertUid: widget.profile.uid,
                          clientUid: appt.danisanId,
                          clientName: appt.danisanAd,
                          content: ctrl.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Özel klinik not kaydedildi.')),
                        );
                      },
                child: Text(saving ? 'Kaydediliyor...' : 'Notu Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
