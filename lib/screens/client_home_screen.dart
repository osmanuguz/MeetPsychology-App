import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../models/user_profile.dart';
import '../services/app_lock_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../utils/session_links.dart';
import '../widgets/crisis_button.dart';
import 'ai_support_screen.dart';
import 'expert_matcher_screen.dart';
import 'profile_screen.dart';
import 'session_chat_screen.dart';
import 'wellness_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  final UserProfile profile;
  const ClientHomeScreen({super.key, required this.profile});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final _firestore = FirestoreService();
  int _tabIndex = 0;
  String _searchQuery = '';
  String _selectedSpecialty = 'Tümü';
  bool _onlyFavorites = false;
  Set<String> _favExpertIds = {};
  List<UserProfile> _latestExperts = [];

  @override
  void initState() {
    super.initState();
    _loadFavs();
  }

  Future<void> _loadFavs() async {
    final localFavs = await AppPreferencesService.getFavoriteExperts();
    Set<String> merged = {...localFavs};
    try {
      final remote = await _firestore.getFavoriteExperts(widget.profile.uid);
      merged.addAll(remote);
    } catch (_) {}
    if (mounted) setState(() => _favExpertIds = merged);
  }

  Future<void> _toggleFav(String uid) async {
    final updated = await AppPreferencesService.toggleFavoriteExpert(uid);
    if (mounted) setState(() => _favExpertIds = updated);
    try {
      await _firestore.setFavoriteExperts(widget.profile.uid, updated.toList());
    } catch (_) {}
  }

  static const _specialties = [
    'Tümü',
    'Klinik Psikoloji',
    'Bilişsel Davranışçı Terapi',
    'Çift & Aile Terapisi',
    'Çocuk & Ergen Psikolojisi',
    'Kaygı & Stres Yönetimi',
  ];

  static const _timeSlots = [
    '10:00',
    '11:30',
    '13:30',
    '15:00',
    '16:30',
    '18:00',
    '20:00',
  ];

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Uzman Keşfet',
      'Seanslarım',
      'İyi Oluş',
      'AI Ön Destek',
      'Profilim',
    ];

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
          _buildExpertsTab(),
          _buildAppointmentsTab(),
          WellnessScreen(profile: widget.profile),
          AiSupportScreen(profile: widget.profile),
          ProfileScreen(profile: widget.profile),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.psychology_outlined),
            selectedIcon: Icon(Icons.psychology_rounded),
            label: 'Uzmanlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Seanslar',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'İyi Oluş',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'AI Destek',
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

  Widget _buildExpertsTab() {
    return Column(
      children: [
        // Website .ai-banner burgundy gradient card
        Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            gradient: AppTheme.aiBannerGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '7/24 Psikolojik Ön-Destek AI',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Seans öncesi düşüncelerini düzenlemek için hemen konuş.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () => setState(() => _tabIndex = 3),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                child: const Text('Sohbete Başla'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Uzman adı veya alan ara...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpertMatcherScreen(
                        experts: _latestExperts,
                        onBookExpert: _openBookingSheet,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Eşleştir'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text('❤️ Favoriler (${_favExpertIds.length})'),
                  selected: _onlyFavorites,
                  onSelected: (v) => setState(() => _onlyFavorites = v),
                ),
              ),
              for (final spec in _specialties)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(spec),
                    selected: _selectedSpecialty == spec,
                    onSelected: (_) => setState(() => _selectedSpecialty = spec),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder<List<UserProfile>>(
            stream: _firestore.watchExperts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final allExperts = snapshot.data ?? [];
              _latestExperts = allExperts;
              final filtered = allExperts.where((e) {
                final matchesFav = !_onlyFavorites || _favExpertIds.contains(e.uid);
                final matchesQuery = _searchQuery.isEmpty ||
                    e.adSoyad.toLowerCase().contains(_searchQuery) ||
                    e.uzmanlik.toLowerCase().contains(_searchQuery) ||
                    e.biyografi.toLowerCase().contains(_searchQuery);
                final matchesSpec = _selectedSpecialty == 'Tümü' ||
                    e.uzmanlik.toLowerCase().contains(_selectedSpecialty.toLowerCase());
                return matchesFav && matchesQuery && matchesSpec;
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.psychology_alt_rounded, size: 52, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        const Text(
                          'Aramanıza uygun uzman bulunamadı.',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Filtreyi temizleyebilir veya yeni uzmanlar eklendiğinde tekrar bakabilirsiniz.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: filtered.length,
                itemBuilder: (_, idx) => _expertCard(filtered[idx]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _expertCard(UserProfile expert) {
    final initials = expert.adSoyad.trim().isNotEmpty
        ? expert.adSoyad
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join()
        : 'U';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expert.adSoyad,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        expert.uzmanlik,
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.accentWarm, size: 17),
                      const SizedBox(width: 3),
                      Text(
                        expert.ortalamaPuan.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      Text(
                        ' (${expert.degerlendirmeSayisi})',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (expert.biyografi.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                expert.biyografi,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade700, height: 1.35, fontSize: 13.5),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Seans Ücreti', style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
                    Text(
                      '₺${expert.ucret} / 50 dk',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Favorilere Ekle',
                  onPressed: () => _toggleFav(expert.uid),
                  icon: Icon(
                    _favExpertIds.contains(expert.uid)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _favExpertIds.contains(expert.uid) ? AppTheme.danger : AppTheme.textMuted,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openBookingSheet(expert),
                  icon: const Icon(Icons.event_available_rounded, size: 18),
                  label: const Text('Randevu Al'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openBookingSheet(UserProfile expert) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String selectedSlot = _timeSlots[1];
    final noteCtrl = TextEditingController();
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
          final displayDate = DateFormat('dd.MM.yyyy').format(selectedDate);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${expert.adSoyad} ile Randevu',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${expert.uzmanlik} • ₺${expert.ucret} / 50 dk',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) {
                        setModalState(() => selectedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text('Tarih Seç: $displayDate'),
                  ),
                  const SizedBox(height: 14),
                  const Text('Saat Dilimi', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timeSlots.map((slot) {
                      final active = slot == selectedSlot;
                      return ChoiceChip(
                        label: Text(slot),
                        selected: active,
                        onSelected: (_) => setModalState(() => selectedSlot = slot),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Uzmana ön not (isteğe bağlı)',
                      hintText: 'Görüşmek istediğiniz konuyu kısaca yazabilirsiniz...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            setModalState(() => submitting = true);
                            try {
                              await _firestore.createAppointment(
                                client: widget.profile,
                                expert: expert,
                                tarih: dateStr,
                                saat: selectedSlot,
                                not: noteCtrl.text,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              setState(() => _tabIndex = 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Randevu talebiniz uzmana iletildi!'),
                                ),
                              );
                            } catch (e) {
                              setModalState(() => submitting = false);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Hata oluştu: $e')),
                              );
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Randevu Talebini Gönder'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppointmentsTab() {
    return StreamBuilder<List<Appointment>>(
      stream: _firestore.watchClientAppointments(widget.profile.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_note_rounded, size: 54, color: Colors.grey.shade400),
                  const SizedBox(height: 10),
                  const Text(
                    'Henüz randevunuz yok',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Uzmanlar sekmesinden size uygun psikoloğu seçip ilk seansınızı planlayabilirsiniz.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() => _tabIndex = 0),
                    child: const Text('Uzmanları İncele'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          itemCount: list.length,
          itemBuilder: (_, idx) => _appointmentCard(list[idx]),
        );
      },
    );
  }

  Widget _appointmentCard(Appointment appt) {
    final badge = _statusBadge(appt.durum);
    final canChat = appt.durum == 'onaylandi' || appt.durum == 'tamamlandi';
    final canCancel = appt.durum == 'bekliyor' || appt.durum == 'onaylandi';
    final canRate = appt.durum == 'tamamlandi' && appt.puan == null;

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
                    appt.uzmanAd,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
                badge,
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 15, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text('${appt.tarih}  •  ${appt.saat}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            if (appt.not.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Not: ${appt.not}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
            if (appt.puan != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Değerlendirmeniz: ', style: TextStyle(fontSize: 13)),
                  ...List.generate(
                    appt.puan!,
                    (_) => const Icon(Icons.star_rounded, color: AppTheme.accentWarm, size: 18),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (appt.durum == 'onaylandi')
                  FilledButton.icon(
                    onPressed: () => openVideoSession(appt),
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text('Görüntülü Seans'),
                  ),
                if (appt.durum == 'onaylandi')
                  OutlinedButton.icon(
                    onPressed: () => openGoogleCalendarEvent(appt),
                    icon: const Icon(Icons.event_rounded, size: 17),
                    label: const Text('Takvime Ekle'),
                  ),
                if (canChat)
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
                    label: const Text('Seans Sohbeti'),
                  ),
                if (canRate)
                  OutlinedButton.icon(
                    onPressed: () => _openRatingDialog(appt),
                    icon: const Icon(Icons.star_outline_rounded, size: 18),
                    label: const Text('Puanla & Yorum'),
                  ),
                if (canCancel)
                  TextButton.icon(
                    onPressed: () async {
                      await _firestore.updateAppointmentStatus(appt.id, 'iptal');
                    },
                    icon: const Icon(Icons.cancel_outlined, size: 18, color: AppTheme.danger),
                    label: const Text('İptal Et', style: TextStyle(color: AppTheme.danger)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openRatingDialog(Appointment appt) {
    int selectedStars = 5;
    final commentCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('${appt.uzmanAd} Değerlendir'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Seans deneyiminizi 1 ile 5 arasında puanlayın:'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => selectedStars = star),
                    icon: Icon(
                      star <= selectedStars ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppTheme.accentWarm,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: commentCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Kısa yorumunuz (isteğe bağlı)...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () async {
                await _firestore.rateAppointment(
                  appt: appt,
                  stars: selectedStars,
                  yorum: commentCtrl.text,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Değerlendirmeniz kaydedildi. Teşekkürler!')),
                );
              },
              child: const Text('Gönder'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String durum) {
    Color bg;
    Color fg;
    String label;
    switch (durum) {
      case 'onaylandi':
        bg = const Color(0xFFE3F4EC);
        fg = AppTheme.primaryDark;
        label = 'Onaylandı';
        break;
      case 'tamamlandi':
        bg = const Color(0xFFE7EEF8);
        fg = const Color(0xFF1E4E8C);
        label = 'Tamamlandı';
        break;
      case 'iptal':
        bg = const Color(0xFFFFECEC);
        fg = AppTheme.danger;
        label = 'İptal';
        break;
      default:
        bg = const Color(0xFFFFF4DE);
        fg = const Color(0xFF9C6500);
        label = 'Onay Bekliyor';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
