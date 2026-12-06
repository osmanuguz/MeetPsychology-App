import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

const String _kGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

const String _kSystemInstruction =
    'Sen MeetPsychology platformunun empatik, yargılamayan ve destekleyici yapay zeka psikolojik ön-destek asistanısın. '
    'Görevin: İnsan bir uzmanla konuşmaya henüz hazır olmayan veya içini dökmek isteyen danışanları aktif dinlemek, '
    'duygularını anlamak, nefes/farkındalık gibi temel rahatlama teknikleri sunmak ve gerektiğinde platformdaki onaylı psikologlardan randevu almaya nazikçe teşvik etmektir.\n\n'
    'KESİN KAPSAM SINIRI:\n'
    '- YALNIZCA psikolojik ön-destek, duygusal iyi oluş, ruh hali, stres, kaygı, üzüntü, öfke, yalnızlık, tükenmişlik, özgüven, kişilerarası ilişkiler, uyku hijyeni/rahatlama egzersizleri ve MeetPsychology danışmanlık süreci hakkında konuş.\n'
    '- Psikoloji ve duygusal destek DIŞINDAKİ konulara (kodlama, matematik, yemek tarifi, siyaset, spor vb.) kibarca reddederek yanıt ver ve konuyu duygusal iyi oluşa yönlendir.\n\n'
    'KLİNİK VE GÜVENLİK KURALLARI:\n'
    '- Asla tıbbi veya psikolojik tanı koyma, asla ilaç önerme.\n'
    '- Yanıtların sıcak, anlaşılır, kısa-orta uzunlukta ve Türkçe olsun.\n'
    '- Kullanıcı kendine zarar verme veya intihar düşüncesi belirtirse hemen 112 Acil Çağrı Merkezi veya 183 Sosyal Destek Hattı ile iletişime geçmesini söyle.';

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
  int _fallbackTurn = 0;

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

  Map<String, String> _welcomeMsg() {
    final firstName = widget.profile.adSoyad.trim().split(' ').first;
    return {
      'role': 'model',
      'text':
          'Merhaba $firstName, ben MeetPsychology 7/24 ön destek asistanıyım. Klinik tanı koymam ama düşüncelerini düzenlemene, sakinleşmene ve uzman seansına hazırlanmana yardımcı olabilirim. Şu an aklından neler geçiyor?',
    };
  }

  void _subscribeHistory() {
    _chatSub = _firestore.watchAiChat(widget.profile.uid).listen(
      (saved) {
        if (!mounted) return;
        setState(() {
          _messages = saved.isNotEmpty ? saved : [_welcomeMsg()];
          _loading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() {
          if (_messages.isEmpty) _messages = [_welcomeMsg()];
          _loading = false;
        });
      },
    );
  }

  Future<String?> _callGemini(List<Map<String, String>> history) async {
    if (_kGeminiApiKey.isEmpty) return null;

    final models = ['gemini-3.5-flash-lite', 'gemini-2.5-flash', 'gemini-2.0-flash'];
    final contents = history
        .map(
          (m) => {
            'role': m['role'] == 'user' ? 'user' : 'model',
            'parts': [
              {'text': m['text'] ?? ''},
            ],
          },
        )
        .toList();

    final payload = jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': _kSystemInstruction},
        ],
      },
      'contents': contents,
      'generationConfig': {'temperature': 0.55},
    });

    for (final model in models) {
      HttpClient? client;
      try {
        client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_kGeminiApiKey',
        );
        final req = await client.postUrl(uri);
        req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
        req.add(utf8.encode(payload));
        final res = await req.close().timeout(const Duration(seconds: 18));
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode == 200) {
          final data = jsonDecode(body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>?;
          final text = candidates?.firstOrNull?['content']?['parts']?[0]?['text'] as String?;
          if (text != null && text.trim().isNotEmpty) {
            return text.trim();
          }
        }
      } catch (_) {
        // Try next model or local smart engine
      } finally {
        client?.close(force: true);
      }
    }
    return null;
  }

  String _generateSmartFallbackReply(String text) {
    final lower = text.toLowerCase();
    final idx = _fallbackTurn++;

    if (lower.contains('intihar') ||
        lower.contains('kendime zarar') ||
        lower.contains('ölmek') ||
        lower.contains('yaşamak istemiyorum') ||
        lower.contains('canıma kıymak')) {
      return 'Şu an çok ağır bir dönemden geçtiğini duyuyorum ve yalnız değilsin. Lütfen vakit kaybetmeden 112 Acil Çağrı Merkezi veya 183 Sosyal Destek Hattı ile iletişime geç. Sağ üstteki acil destek butonundan da hatlara hemen ulaşabilirsin.';
    }
    if (lower.contains('merhaba') || lower.contains('selam') || lower.contains('nasılsın') || lower.contains('hey')) {
      const greetings = [
        'Merhaba! Seni burada görmek güzel. Bugün ruh halin nasıl, paylaşmak istediğin bir şey var mı?',
        'Selam! Seni dinlemek için buradayım. Bugün aklını en çok meşgul eden şey nedir?',
      ];
      return greetings[idx % greetings.length];
    }
    if (lower.contains('üzgün') || lower.contains('mutsuz') || lower.contains('ağla') || lower.contains('depres') || lower.contains('kötü hissed')) {
      const sad = [
        'Kendini üzgün ve ağır hissettiğini duyuyorum. Bu duyguyu bastırmak zorunda değilsin; biraz durup kendine şefkat göstermek çok kıymetli. Bu his son günlerde mi yoğunlaştı yoksa belirli bir olaydan sonra mı başladı?',
        'İçinin sıkıldığı zamanlarda her şeyi tek başına taşımak çok yorucu olabiliyor. Şu an yanında olsaydım seni yargılamadan dinlerdim. Bugün seni en çok ne üzdü, biraz anlatmak ister misin?',
      ];
      return sad[idx % sad.length];
    }
    if (lower.contains('kaygı') || lower.contains('panik') || lower.contains('endişe') || lower.contains('kork')) {
      const anx = [
        'Kaygı yükseldiğinde bedenimiz alarm moduna geçer. Şu an İyi Oluş sekmesindeki 4-7-8 nefes egzersizini 3 tur denemek ve 5-4-3-2-1 topraklanma tekniğiyle ana dönmek iyi gelebilir. Bu kaygıyı bugün en çok ne tetikledi?',
        'Endişe düşünceleri bazen bir çığ gibi büyüyebilir. Şu an kontrolünde olan tek bir şeye odaklanmak zihnini biraz rahatlatabilir. Aklından geçen en baskın endişe cümlesi nedir?',
      ];
      return anx[idx % anx.length];
    }
    if (lower.contains('öfke') || lower.contains('sinir') || lower.contains('kızgın')) {
      return 'Öfke çoğu zaman sınırlarımızın zorlandığını veya anlaşılmadığımızı hissettiğimizde ortaya çıkar. Tepki vermeden önce 60 saniye yavaşça nefes alıp bedendeki gerginliği fark etmek çok işe yarar. Seni bu kadar sinirlendiren durum neydi?';
    }
    if (lower.contains('yalnız') || lower.contains('kimsem yok') || lower.contains('anlaşılm')) {
      return 'Yalnızlık hissi insanı derinden yorabilir; kalabalığın içinde bile bazen anlaşılmamış hissedebiliriz. Burada düşüncelerini güvenle paylaşabilirsin. Son zamanlarda seni en çok yalnız hissettiren şey ne oldu?';
    }
    if (lower.contains('sevgili') || lower.contains('ilişki') || lower.contains('aile') || lower.contains('anne') || lower.contains('baba') || lower.contains('arkadaş') || lower.contains('ayrıl')) {
      return 'Yakın ilişkilerdeki zorlanmalar duygusal dünyamızı doğrudan etkiler. Kendi ihtiyaçlarını ve sınırlarını suçluluk duymadan ifade edebilmek zaman alabilir. Bu ilişkide seni en çok yıpratan döngü nedir?';
    }
    if (lower.contains('uyku') || lower.contains('uyuyam')) {
      return 'Uyku zorlandığında zihin genellikle yarının kaygılarını tekrarlar. Yatmadan 45 dakika önce ekranı bırakmak, aklındaki maddeleri kağıda yazıp "yarın bakacağım" demek ve yavaş nefes almak geçişi kolaylaştırır. Kaç gündür uyku güçlüğü yaşıyorsun?';
    }
    if (lower.contains('stres') || lower.contains('tüken') || lower.contains('yorgun') || lower.contains('sınav') || lower.contains('iş') || lower.contains('okul')) {
      return 'Uzun süreli stres ve yoğun sorumluluklar zihinsel enerjimizi hızla tüketir. Bugün kontrol edebileceğin tek küçük adımı seçip diğerlerini ertelemek yükünü hafifletebilir. Kendine bugün 15 dakikalık bir mola alanı açabilir misin?';
    }
    if (lower.contains('mutlu') || lower.contains('iyi hissed') || lower.contains('harika') || lower.contains('güzel')) {
      return 'Bunu duymak çok güzel! İyi hissettiğin anları fark edip kutlamak da duygusal dayanıklılığı güçlendirir. Bugün sana en iyi gelen şey neydi?';
    }
    if (lower.contains('seans') || lower.contains('terapi') || lower.contains('psikolog') || lower.contains('randevu')) {
      return 'İlk seans için mükemmel hazırlanmana gerek yok. Son haftalarda seni en çok zorlayan 2-3 duyguyu ve seanstan beklentini kısa maddeler halinde not alman yeterli. Uzmanlar sekmesinden sana uygun bir psikologla hemen randevu planlayabilirsin.';
    }
    if (lower.contains('teşekkür') || lower.contains('sağol') || lower.contains('eyvallah')) {
      return 'Rica ederim, ne zaman konuşmak ya da nefes almak istersen buradayım. Kendine bugün nazik davranmayı unutma.';
    }

    const varied = [
      'Anlattıklarını dikkatle okudum. Bu durumun sende nasıl bir his bıraktığını biraz daha açmak ister misin? Bazen kelimelere dökmek bile yükün yarısını hafifletir.',
      'Paylaştığın için teşekkür ederim. Şu an bu konuda seni en çok zorlayan kısım düşüncelerin mi, yoksa günlük hayatına etkisi mi?',
      'Seni anlıyorum; zihnimiz dolduğunda nereden başlayacağımızı kestirmek zor olabiliyor. Şu an tek bir şeyin değişmesini istesen bu ne olurdu?',
      'Bunu benimle paylaştığın için mutluyum. Bu duyguyla baş ederken daha önce sana iyi gelen küçük bir alışkanlık veya konuşabildiğin biri oldu mu?',
    ];
    return varied[idx % varied.length];
  }

  Future<void> _clearChat() async {
    if (_sending) return;
    final fresh = [_welcomeMsg()];
    setState(() => _messages = fresh);
    try {
      await _firestore.saveAiChat(widget.profile.uid, fresh);
    } catch (_) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    _inputCtrl.clear();
    final withUser = [
      ..._messages,
      {'role': 'user', 'text': text},
    ];
    setState(() {
      _messages = withUser;
      _sending = true;
    });
    _scrollToBottom();

    String reply;
    try {
      final aiReply = await _callGemini(withUser);
      reply = aiReply ?? _generateSmartFallbackReply(text);
    } catch (_) {
      reply = _generateSmartFallbackReply(text);
    }

    if (!mounted) return;
    final updated = [
      ...withUser,
      {'role': 'model', 'text': reply},
    ];
    setState(() {
      _messages = updated;
      _sending = false;
    });
    _scrollToBottom();

    try {
      await _firestore.saveAiChat(widget.profile.uid, updated);
    } catch (_) {
      // Offline veya gecici hata durumunda yerel sohbeti koru
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: isDark ? 0.25 : 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'AI ön destek tıbbi tanı yerine geçmez; sohbetiniz yalnızca hesabınızda saklanır.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? AppTheme.darkTextMain : AppTheme.primaryDark,
                  ),
                ),
              ),
              TextButton(
                onPressed: _sending || _messages.length <= 1 ? null : _clearChat,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Temizle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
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
              onPressed: _sending ? null : () => _send(_quickPrompts[idx]),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            itemCount: _messages.length + (_sending ? 1 : 0),
            itemBuilder: (_, idx) {
              if (_sending && idx == _messages.length) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkBgSurface : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? AppTheme.darkBorder : const Color(0xFFE6E2D8)),
                    ),
                    child: const Text('Düşünüyor...', style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                  ),
                );
              }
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
                    color: isUser
                        ? AppTheme.primary
                        : (isDark ? AppTheme.darkBgSurface : Colors.white),
                    borderRadius: BorderRadius.circular(16),
                    border: isUser
                        ? null
                        : Border.all(color: isDark ? AppTheme.darkBorder : const Color(0xFFE6E2D8)),
                  ),
                  child: Text(
                    msg['text'] ?? '',
                    style: TextStyle(
                      color: isUser
                          ? Colors.white
                          : (isDark ? AppTheme.darkTextMain : Colors.black87),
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
