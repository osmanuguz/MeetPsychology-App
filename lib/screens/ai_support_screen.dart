import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class AiSupportScreen extends StatefulWidget {
  final UserProfile profile;
  const AiSupportScreen({super.key, required this.profile});

  @override
  State<AiSupportScreen> createState() => _AiSupportScreenState();
}

class _AiSupportScreenState extends State<AiSupportScreen> {
  final _firestore = FirestoreService();
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<Map<String, String>> _messages = [];
  StreamSubscription<List<Map<String, String>>>? _chatSub;
  bool _loading = true;
  bool _sending = false;

  static const _quickPrompts = [
    'Bugün kendimi çok kaygılı hissediyorum',
    'Uyku düzenim bozuldu, rahatlayamıyorum',
    'İş/okul stresiyle nasıl başa çıkabilirim?',
    'İlk terapi seansıma nasıl hazırlanmalıyım?',
  ];

  @override
  void initState() {
    super.initState();
    _subscribeHistory();
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _subscribeHistory() {
    _chatSub = _firestore.watchAiChat(widget.profile.uid).listen(
      (saved) {
        if (!mounted) return;
        setState(() {
          _messages = saved.isNotEmpty
              ? saved
              : [
                  {
                    'role': 'assistant',
                    'text':
                        'Merhaba ${widget.profile.adSoyad.split(' ').first}, ben MeetPsychology 7/24 ön destek asistanıyım. Klinik tanı koymam ama düşüncelerini düzenlemene, sakinleşmene ve uzman seansına hazırlanmana yardımcı olabilirim. Şu an aklından neler geçiyor?',
                  },
                ];
          _loading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() {
          if (_messages.isEmpty) {
            _messages = [
              {
                'role': 'assistant',
                'text':
                    'Merhaba, ben MeetPsychology ön destek asistanıyım. Şu an nasıl hissediyorsun?',
              },
            ];
          }
          _loading = false;
        });
      },
    );
  }

  String _generateReply(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('intihar') ||
        lower.contains('kendime zarar') ||
        lower.contains('ölmek') ||
        lower.contains('yaşamak istemiyorum')) {
      return 'Şu an çok ağır bir dönemden geçtiğini duyuyorum ve yalnız değilsin. Lütfen vakit kaybetmeden 112 Acil Çağrı Merkezi veya 183 Sosyal Destek Hattı ile iletişime geç. Sağ üstteki acil destek butonundan da hatlara ulaşabilirsin.';
    }
    if (lower.contains('kaygı') || lower.contains('panik') || lower.contains('endişe')) {
      return 'Kaygı yükseldiğinde bedenimiz alarm moduna geçer. Şu an İyi Oluş sekmesindeki 4-7-8 nefes egzersizini 3 tur denemek ve 5-4-3-2-1 topraklanma tekniğiyle ana dönmek iyi gelebilir. Bu kaygıyı bugün en çok ne tetikledi?';
    }
    if (lower.contains('uyku') || lower.contains('uyuyam')) {
      return 'Uyku zorlandığında zihin genellikle yarının kaygılarını tekrarlar. Yatmadan 45 dakika önce ekranı bırakmak, aklındaki maddeleri kağıda yazıp "yarın bakacağım" demek ve yavaş nefes almak geçişi kolaylaştırır. Kaç gündür uyku güçlüğü yaşıyorsun?';
    }
    if (lower.contains('stres') || lower.contains('tüken') || lower.contains('yorgun')) {
      return 'Uzun süreli stres zihinsel enerjimizi hızla tüketir. Bugün kontrol edebileceğin tek küçük adımı seçip diğerlerini ertelemek yükünü hafifletebilir. Kendine bugün 15 dakikalık bir mola alanı açabilir misin?';
    }
    if (lower.contains('seans') || lower.contains('terapi') || lower.contains('psikolog')) {
      return 'İlk seans için mükemmel hazırlanmana gerek yok. Son haftalarda seni en çok zorlayan 2-3 duyguyu ve seanstan beklentini kısa maddeler halinde not alman yeterli. Uzmanlar sekmesinden sana uygun bir psikologla hemen randevu planlayabilirsin.';
    }
    return 'Paylaştığın için teşekkür ederim. Bunu dillendirmek bile önemli bir adım. Şu an bu durumun sende uyandırdığı en baskın duygu hangisi ve son günlerde seni en çok ne destekledi? Dilersen bunu bir uzmanla da seansında ele alabilirsin.';
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    _inputCtrl.clear();
    final updated = [
      ..._messages,
      {'role': 'user', 'text': text},
      {'role': 'assistant', 'text': _generateReply(text)},
    ];
    setState(() {
      _messages = updated;
      _sending = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });

    try {
      await _firestore.saveAiChat(widget.profile.uid, updated);
    } catch (_) {
      // Offline veya gecici hata durumunda yerel sohbeti koru
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Not: AI ön destek sohbeti tıbbi tanı veya terapi yerine geçmez. Sohbet geçmişiniz yalnızca sizin hesabınızda saklanır.',
            style: TextStyle(fontSize: 12, color: AppTheme.primaryDark),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _quickPrompts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) => ActionChip(
              label: Text(_quickPrompts[idx], style: const TextStyle(fontSize: 12)),
              onPressed: () => _send(_quickPrompts[idx]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            itemCount: _messages.length,
            itemBuilder: (_, idx) {
              final msg = _messages[idx];
              final isUser = msg['role'] == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.78,
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: isUser ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: isUser ? null : Border.all(color: const Color(0xFFE6E2D8)),
                  ),
                  child: Text(
                    msg['text'] ?? '',
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      height: 1.38,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Düşüncelerini yaz...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : () => _send(),
                  style: IconButton.styleFrom(backgroundColor: AppTheme.primary),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
