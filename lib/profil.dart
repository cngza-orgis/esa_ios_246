part of 'main.dart';

// ============================================================
// PROFIL, AYARLAR, ILK KURULUM, RAPOR UST BILGISI
// Tüm bilgiler isteğe bağlıdır ve yalnızca cihazda saklanır.
// ============================================================

class EsaProfil {
  static String ad = '', tel = '', eposta = '', web = '', sosyal = '';
  static bool kurulumTamam = false;
  static bool projeSor = true; // KAYDET/PAYLAŞ'ta proje penceresi
  static bool profilEkle = true; // profili varsayılan ekle

  static bool get bos =>
      [ad, tel, eposta, web, sosyal].every((e) => e.trim().isEmpty);

  static Future<void> yukle() async {
    kurulumTamam = await EsaDepo.oku('kurulum') == '1';
    projeSor = await EsaDepo.oku('ayar_sor') != '0';
    profilEkle = await EsaDepo.oku('ayar_profil') != '0';
    final ham = await EsaDepo.oku('profil');
    if (ham == null || ham.isEmpty) return;
    try {
      final m = jsonDecode(ham);
      if (m is Map) {
        String g(String k) => m[k] is String ? m[k] as String : '';
        ad = g('ad');
        tel = g('tel');
        eposta = g('eposta');
        web = g('web');
        sosyal = g('sosyal');
      }
    } catch (_) {}
  }

  static Future<void> kaydet() => EsaDepo.yaz(
        'profil',
        jsonEncode({'ad': ad, 'tel': tel, 'eposta': eposta, 'web': web, 'sosyal': sosyal}),
      );

  static Future<void> kurulumBitti() async {
    kurulumTamam = true;
    await EsaDepo.yaz('kurulum', '1');
  }

  static Future<void> ayarKaydet() async {
    await EsaDepo.yaz('ayar_sor', projeSor ? '1' : '0');
    await EsaDepo.yaz('ayar_profil', profilEkle ? '1' : '0');
  }

  static List<String> get satirlar => [
        if (ad.trim().isNotEmpty) 'Hazırlayan: ${ad.trim()}',
        if (tel.trim().isNotEmpty) 'Tel: ${tel.trim()}',
        if (eposta.trim().isNotEmpty) 'E-posta: ${eposta.trim()}',
        if (web.trim().isNotEmpty) 'Web: ${web.trim()}',
        if (sosyal.trim().isNotEmpty) 'Sosyal medya: ${sosyal.trim()}',
      ];
}

/// Profil alanları (kurulum ve ayarlarda ortak).
class _ProfilFormu extends StatelessWidget {
  final TextEditingController ad, tel, eposta, web, sosyal;
  const _ProfilFormu({
    required this.ad,
    required this.tel,
    required this.eposta,
    required this.web,
    required this.sosyal,
  });

  @override
  Widget build(BuildContext context) => Column(children: [
        Field(controller: ad, label: 'Ad soyad veya firma adı', keyboardType: TextInputType.text),
        Field(controller: tel, label: 'Telefon (isteğe bağlı)', keyboardType: TextInputType.phone),
        Field(controller: eposta, label: 'E-posta (isteğe bağlı)', keyboardType: TextInputType.emailAddress),
        Field(controller: web, label: 'Web adresi (isteğe bağlı)', keyboardType: TextInputType.url),
        Field(controller: sosyal, label: 'Sosyal medya (isteğe bağlı)', keyboardType: TextInputType.text),
      ]);
}

mixin _ProfilDenetleyicileri<T extends StatefulWidget> on State<T> {
  final ad = TextEditingController(text: EsaProfil.ad);
  final tel = TextEditingController(text: EsaProfil.tel);
  final eposta = TextEditingController(text: EsaProfil.eposta);
  final web = TextEditingController(text: EsaProfil.web);
  final sosyal = TextEditingController(text: EsaProfil.sosyal);

  Future<void> profiliKaydet() async {
    EsaProfil.ad = ad.text;
    EsaProfil.tel = tel.text;
    EsaProfil.eposta = eposta.text;
    EsaProfil.web = web.text;
    EsaProfil.sosyal = sosyal.text;
    await EsaProfil.kaydet();
  }

  @override
  void dispose() {
    for (final c in [ad, tel, eposta, web, sosyal]) {
      c.dispose();
    }
    super.dispose();
  }
}

/// Uygulama açılışı: ilk kurulum yapılmadıysa kurulum ekranı gelir.
class AcilisKapisi extends StatefulWidget {
  const AcilisKapisi({super.key});
  @override
  State<AcilisKapisi> createState() => _AcilisKapisiState();
}

class _AcilisKapisiState extends State<AcilisKapisi> {
  bool? _kurulum; // null: yükleniyor

  @override
  void initState() {
    super.initState();
    EsaProfil.yukle().then((_) {
      if (mounted) setState(() => _kurulum = EsaProfil.kurulumTamam);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_kurulum == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_kurulum == false) {
      return KurulumEkrani(onBitti: () => setState(() => _kurulum = true));
    }
    return const AnaMenu();
  }
}

class KurulumEkrani extends StatefulWidget {
  final VoidCallback onBitti;
  const KurulumEkrani({super.key, required this.onBitti});
  @override
  State<KurulumEkrani> createState() => _KurulumEkraniState();
}

class _KurulumEkraniState extends State<KurulumEkrani> with _ProfilDenetleyicileri {
  Future<void> _bitir(bool kaydet) async {
    if (kaydet) await profiliKaydet();
    await EsaProfil.kurulumBitti();
    widget.onBitti();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 12),
            const Text('Hoş geldiniz',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text(
              'İsterseniz bir profil oluşturun. Bu bilgiler, paylaştığınız ve '
              'kaydettiğiniz hesap raporlarının başına eklenir. Hepsi isteğe '
              'bağlıdır, yalnızca cihazınızda saklanır ve Ayarlar\'dan her zaman '
              'değiştirilebilir.',
            ),
            const SizedBox(height: 16),
            _ProfilFormu(ad: ad, tel: tel, eposta: eposta, web: web, sosyal: sosyal),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _bitir(true),
              child: const Text('PROFİLİ KAYDET', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            TextButton(onPressed: () => _bitir(false), child: const Text('ATLA')),
          ]),
        ),
      ),
    );
  }
}

class AyarlarEkrani extends StatefulWidget {
  const AyarlarEkrani({super.key});
  @override
  State<AyarlarEkrani> createState() => _AyarlarEkraniState();
}

class _AyarlarEkraniState extends State<AyarlarEkrani> with _ProfilDenetleyicileri {
  Future<void> _onayli(String baslik, String metin, Future<void> Function() yap) async {
    final m = ScaffoldMessenger.of(context);
    final tamam = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(baslik),
        content: Text(metin),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('SİL')),
        ],
      ),
    );
    if (tamam == true) {
      await yap();
      m.showSnackBar(const SnackBar(content: Text('Silindi')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Ayarlar',
      body: ScrollBody(children: [
        SectionCard(title: 'Profil', children: [
          _ProfilFormu(ad: ad, tel: tel, eposta: eposta, web: web, sosyal: sosyal),
          ElevatedButton(
            onPressed: () async {
              final m = ScaffoldMessenger.of(context);
              await profiliKaydet();
              m.showSnackBar(const SnackBar(content: Text('Profil kaydedildi')));
            },
            child: const Text('PROFİLİ KAYDET', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ]),
        SectionCard(title: 'Rapor tercihleri', children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('KAYDET / PAYLAŞ\'ta proje bilgisi sor'),
            subtitle: const Text('Proje adı ve proje sahibi için pencere açar.'),
            value: EsaProfil.projeSor,
            onChanged: (v) async {
              setState(() => EsaProfil.projeSor = v);
              await EsaProfil.ayarKaydet();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Profil bilgilerimi varsayılan ekle'),
            subtitle: const Text('Pencerede işaretli gelir.'),
            value: EsaProfil.profilEkle,
            onChanged: (v) async {
              setState(() => EsaProfil.profilEkle = v);
              await EsaProfil.ayarKaydet();
            },
          ),
        ]),
        SectionCard(title: 'Görünüm', children: [
          ValueListenableBuilder<bool>(
            valueListenable: isDarkNotifier,
            builder: (_, koyu, __) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Koyu tema'),
              value: koyu,
              onChanged: (v) => isDarkNotifier.value = v,
            ),
          ),
        ]),
        SectionCard(title: 'Yedekleme', children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Yedeği paylaş'),
            subtitle: const Text('Kayıtlar, takip ve profil tek metin olarak paylaşılır (Keep, e-posta vb.).'),
            onTap: () async => metniPaylas(context, await yedekMetniOlustur()),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restore_rounded),
            title: const Text('Yedeği geri yükle'),
            onTap: () => yedekGeriYuklePenceresi(context),
          ),
        ]),
        SectionCard(title: 'Veriler (yalnızca bu cihazda)', children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Kayıtlı hesapları sil'),
            onTap: () => _onayli('Kayıtlı hesaplar silinsin mi?',
                'Favoriler dahil tüm kayıtlı hesaplar silinir.',
                () => EsaKayitlar.tumunuSil(favoriKalsin: false)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_outline_rounded),
            title: const Text('Müşteri takibi verilerini sil'),
            onTap: () => _onayli('Takip verileri silinsin mi?',
                'Tüm takip yerleri ve ölçümleri silinir.', () => EsaTakip.hepsiniSil()),
          ),
        ]),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Elektrik Saha Asistanı · Sürüm 2.4.6 (247)',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}

/// KAYDET / PAYLAŞ öncesi proje bilgisi. İptal edilirse null döner.
Future<List<String>?> raporUstBilgisi(BuildContext context) async {
  List<String> uret(bool profilli, String proje, String sahip) => [
        if (profilli) ...EsaProfil.satirlar,
        if (proje.trim().isNotEmpty) 'Proje: ${proje.trim()}',
        if (sahip.trim().isNotEmpty) 'Proje sahibi: ${sahip.trim()}',
      ];
  if (!EsaProfil.projeSor) return uret(EsaProfil.profilEkle, '', '');
  final proje = TextEditingController();
  final sahip = TextEditingController();
  var profilli = EsaProfil.profilEkle && !EsaProfil.bos;
  final tamam = await showDialog<bool>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setD) => AlertDialog(
        title: const Text('Rapor bilgisi'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: proje,
              decoration: const InputDecoration(labelText: 'Proje adı (isteğe bağlı)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: sahip,
              decoration: const InputDecoration(labelText: 'Proje sahibi / müşteri (isteğe bağlı)'),
            ),
            if (!EsaProfil.bos)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Profil bilgilerimi ekle'),
                value: profilli,
                onChanged: (v) => setD(() => profilli = v ?? false),
              ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('DEVAM')),
        ],
      ),
    ),
  );
  final sonuc = tamam == true ? uret(profilli, proje.text, sahip.text) : null;
  proje.dispose();
  sahip.dispose();
  return sonuc;
}

String ustBilgiEkle(String metin, List<String> ust) {
  if (ust.isEmpty) return metin;
  final i = metin.indexOf('\n');
  if (i < 0) return '$metin\n${ust.join('\n')}';
  return '${metin.substring(0, i)}\n${ust.join('\n')}${metin.substring(i)}';
}
