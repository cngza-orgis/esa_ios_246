part of 'main.dart';

// ============================================================
// KAYITLI HESAPLAR (geçmiş + favoriler)
// Cihazda saklanır; internet gerekmez.
// ============================================================

class EsaKayit {
  final int zaman; // milisaniye
  final String baslik;
  final String metin;
  final bool favori;
  const EsaKayit(this.zaman, this.baslik, this.metin, this.favori);

  EsaKayit kopya({bool? favori}) =>
      EsaKayit(zaman, baslik, metin, favori ?? this.favori);

  Map<String, dynamic> toJson() =>
      {'z': zaman, 'b': baslik, 'm': metin, 'f': favori};

  static EsaKayit? fromJson(Object? o) {
    if (o is! Map) return null;
    final z = o['z'], b = o['b'], m = o['m'];
    if (z is! int || b is! String || m is! String) return null;
    return EsaKayit(z, b, m, o['f'] == true);
  }
}

class EsaKayitlar {
  static const int enFazla = 100;
  static final ValueNotifier<List<EsaKayit>> liste = ValueNotifier([]);
  static bool _yuklendi = false;

  static Future<void> yenidenYukle() async {
    _yuklendi = false;
    await yukle();
  }

  static Future<void> yukle() async {
    if (_yuklendi) return;
    _yuklendi = true;
    final ham = await EsaDepo.oku('kayitlar');
    if (ham == null || ham.isEmpty) return;
    try {
      final cozulen = jsonDecode(ham);
      if (cozulen is List) {
        liste.value = [
          for (final e in cozulen)
            if (EsaKayit.fromJson(e) != null) EsaKayit.fromJson(e)!,
        ];
      }
    } catch (_) {}
  }

  static Future<void> _yaz() =>
      EsaDepo.yaz('kayitlar', jsonEncode([for (final k in liste.value) k.toJson()]));

  static Future<void> ekle(String baslik, String metin, {bool favori = false}) async {
    await yukle();
    var yeni = [
      EsaKayit(DateTime.now().millisecondsSinceEpoch, baslik, metin, favori),
      ...liste.value,
    ];
    // Sınırı aşınca en eski favori olmayanlar silinir.
    while (yeni.length > enFazla) {
      final i = yeni.lastIndexWhere((k) => !k.favori);
      if (i < 0) break;
      yeni.removeAt(i);
    }
    liste.value = yeni;
    await _yaz();
  }

  static Future<void> favoriDegistir(EsaKayit k) async {
    liste.value = [
      for (final e in liste.value) e.zaman == k.zaman ? e.kopya(favori: !e.favori) : e,
    ];
    await _yaz();
  }

  static Future<void> sil(EsaKayit k) async {
    liste.value = [for (final e in liste.value) if (e.zaman != k.zaman) e];
    await _yaz();
  }

  static Future<void> tumunuSil({bool favoriKalsin = true}) async {
    liste.value = favoriKalsin ? [for (final e in liste.value) if (e.favori) e] : [];
    await _yaz();
  }
}

String _tarihYaz(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String i(int n) => n.toString().padLeft(2, '0');
  return '${i(d.day)}.${i(d.month)}.${d.year} ${i(d.hour)}:${i(d.minute)}';
}

class KayitliHesaplarEkrani extends StatefulWidget {
  const KayitliHesaplarEkrani({super.key});
  @override
  State<KayitliHesaplarEkrani> createState() => _KayitliHesaplarEkraniState();
}

class _KayitliHesaplarEkraniState extends State<KayitliHesaplarEkrani> {
  bool sadeceFavori = false;

  @override
  void initState() {
    super.initState();
    EsaKayitlar.yukle();
  }

  void _ac(EsaKayit k) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k.baslik,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(_tarihYaz(k.zaman), style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 10),
              Flexible(child: SingleChildScrollView(child: SelectableText(k.metin))),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('PAYLAŞ'),
                    onPressed: () => metniPaylas(c, k.metin),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('SİL'),
                    onPressed: () {
                      EsaKayitlar.sil(k);
                      Navigator.of(c).pop();
                    },
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Kayıtlı Hesaplar',
      body: ValueListenableBuilder<List<EsaKayit>>(
        valueListenable: EsaKayitlar.liste,
        builder: (context, hepsi, _) {
          final liste = sadeceFavori ? hepsi.where((k) => k.favori).toList() : hepsi;
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Row(children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: !sadeceFavori,
                  onSelected: (_) => setState(() => sadeceFavori = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Favoriler'),
                  selected: sadeceFavori,
                  onSelected: (_) => setState(() => sadeceFavori = true),
                ),
                const Spacer(),
                if (hepsi.any((k) => !k.favori))
                  TextButton(
                    onPressed: () => EsaKayitlar.tumunuSil(),
                    child: const Text('Favori dışını sil'),
                  ),
              ]),
              const SizedBox(height: 8),
              if (liste.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Henüz kayıt yok. Bir hesap ekranında HESAPLA\'dan sonra '
                    'KAYDET\'e basın. Kayıtlar yalnızca bu cihazda saklanır.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final k in liste)
                Card(
                  child: ListTile(
                    title: Text(k.baslik, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${_tarihYaz(k.zaman)}\n${_ozet(k.metin)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    onTap: () => _ac(k),
                    trailing: IconButton(
                      icon: Icon(k.favori ? Icons.star_rounded : Icons.star_border_rounded),
                      tooltip: 'Favori',
                      onPressed: () => EsaKayitlar.favoriDegistir(k),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _ozet(String metin) {
    final i = metin.indexOf('SONUÇLAR');
    final s = i < 0 ? metin : metin.substring(i + 8);
    return s.replaceAll('*', '').trim().split('\n').take(2).join(' · ');
  }
}
