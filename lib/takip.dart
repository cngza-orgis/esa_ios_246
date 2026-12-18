part of 'main.dart';

// ============================================================
// MÜŞTERİ TAKİBİ (Kompanzasyon)
// Takip yeri + zaman etiketli endeks/ölçüm kayıtları.
// Dönemsel tüketim, reaktif oranlar ve olası sorun işaretleri.
// Tüm veri cihazda saklanır.
// ============================================================

// Reaktif oran sınırları (kontrol amaçlıdır; güncel mevzuattan doğrulayın).
const double takipEnduktifSinir = 20.0; // % (endüktif / aktif)
const double takipKapasitifSinir = 15.0; // % (kapasitif / aktif)

class TakipOlcum {
  final int z; // zaman etiketi (ms)
  final double? ae; // aktif endeks, kWh
  final double? ei; // endüktif reaktif endeks, kVArh
  final double? ek; // kapasitif reaktif endeks, kVArh
  final double? cos; // anlık cosφ
  final double? kw; // anlık / demant gücü, kW
  final String not;
  const TakipOlcum(this.z, {this.ae, this.ei, this.ek, this.cos, this.kw, this.not = ''});

  Map<String, dynamic> toJson() =>
      {'z': z, 'ae': ae, 'ei': ei, 'ek': ek, 'c': cos, 'k': kw, 'n': not};

  static double? _d(Object? o) => o is num ? o.toDouble() : null;

  static TakipOlcum? fromJson(Object? o) {
    if (o is! Map || o['z'] is! int) return null;
    return TakipOlcum(o['z'] as int,
        ae: _d(o['ae']), ei: _d(o['ei']), ek: _d(o['ek']),
        cos: _d(o['c']), kw: _d(o['k']), not: o['n'] is String ? o['n'] as String : '');
  }
}

class TakipYer {
  final String id;
  final String ad;
  final String not;
  final List<TakipOlcum> olcumler;
  const TakipYer(this.id, this.ad, this.not, this.olcumler);

  TakipYer kopya({String? ad, String? not, List<TakipOlcum>? olcumler}) =>
      TakipYer(id, ad ?? this.ad, not ?? this.not, olcumler ?? this.olcumler);

  Map<String, dynamic> toJson() => {
        'id': id, 'ad': ad, 'not': not,
        'o': [for (final x in olcumler) x.toJson()],
      };

  static TakipYer? fromJson(Object? o) {
    if (o is! Map || o['id'] is! String || o['ad'] is! String) return null;
    final liste = <TakipOlcum>[];
    final ham = o['o'];
    if (ham is List) {
      for (final e in ham) {
        final x = TakipOlcum.fromJson(e);
        if (x != null) liste.add(x);
      }
    }
    return TakipYer(o['id'] as String, o['ad'] as String,
        o['not'] is String ? o['not'] as String : '', liste);
  }

  List<TakipOlcum> get sirali => [...olcumler]..sort((a, b) => a.z.compareTo(b.z));
}

/// İki ölçüm arasındaki dönem.
class TakipDonem {
  final TakipOlcum bas, son;
  final double saat;
  final double? tuketim; // kWh
  final double? enduktif, kapasitif; // kVArh
  final List<String> uyarilar = [];
  TakipDonem(this.bas, this.son, this.saat, this.tuketim, this.enduktif, this.kapasitif);

  double? get gunluk => (tuketim == null || saat < 1) ? null : tuketim! / saat * 24;
  double? get ortKw => (tuketim == null || saat < 1) ? null : tuketim! / saat;
  double? get enduktifOran =>
      (tuketim != null && tuketim! > 0 && enduktif != null) ? enduktif! / tuketim! * 100 : null;
  double? get kapasitifOran =>
      (tuketim != null && tuketim! > 0 && kapasitif != null) ? kapasitif! / tuketim! * 100 : null;
  double? get cosYaklasik {
    if (tuketim == null || tuketim! <= 0 || enduktif == null) return null;
    final q = enduktif!;
    return tuketim! / sqrt(tuketim! * tuketim! + q * q);
  }
}

List<TakipDonem> takipDonemleri(TakipYer yer) {
  final s = yer.sirali;
  final liste = <TakipDonem>[];
  for (var i = 1; i < s.length; i++) {
    final a = s[i - 1], b = s[i];
    final saat = (b.z - a.z) / 3600000.0;
    if (saat <= 0) continue;
    double? fark(double? x, double? y) => (x != null && y != null) ? y - x : null;
    final d = TakipDonem(a, b, saat, fark(a.ae, b.ae), fark(a.ei, b.ei), fark(a.ek, b.ek));
    if ((d.tuketim ?? 0) < 0 || (d.enduktif ?? 0) < 0 || (d.kapasitif ?? 0) < 0) {
      d.uyarilar.add('Endeks geriye gitmiş: yanlış okuma, sayaç değişimi veya çarpan hatası olabilir.');
    } else {
      if (saat < 1) d.uyarilar.add('Dönem 1 saatten kısa; sonuçlar güvenilir olmayabilir.');
      final eo = d.enduktifOran, ko = d.kapasitifOran;
      if (eo != null && eo > takipEnduktifSinir) {
        d.uyarilar.add('Endüktif oran %${eo.toStringAsFixed(1)} (sınır %${takipEnduktifSinir.toInt()}): kompanzasyon yetersiz veya devre dışı olabilir.');
      }
      if (ko != null && ko > takipKapasitifSinir) {
        d.uyarilar.add('Kapasitif oran %${ko.toStringAsFixed(1)} (sınır %${takipKapasitifSinir.toInt()}): düşük yükte kondansatör fazla olabilir.');
      }
      final c = d.cosYaklasik;
      if (c != null && c < 0.90) {
        d.uyarilar.add('Dönem cosφ yaklaşık ${c.toStringAsFixed(2)}: 0,90 altında.');
      }
      if (liste.isNotEmpty) {
        final onceki = liste.last.gunluk, simdi = d.gunluk;
        if (onceki != null && simdi != null && onceki > 0 && saat >= 1) {
          final degisim = (simdi - onceki) / onceki * 100;
          if (degisim.abs() >= 30) {
            d.uyarilar.add('Günlük tüketim önceki döneme göre %${degisim.abs().toStringAsFixed(0)} ${degisim > 0 ? 'arttı' : 'azaldı'}. Yük, çalışma düzeni veya arıza nedenini araştırın.');
          }
        }
      }
    }
    liste.add(d);
  }
  return liste;
}

class EsaTakip {
  static final ValueNotifier<List<TakipYer>> yerler = ValueNotifier([]);
  static bool _yuklendi = false;

  static Future<void> yenidenYukle() async {
    _yuklendi = false;
    await yukle();
  }

  static Future<void> yukle() async {
    if (_yuklendi) return;
    _yuklendi = true;
    final ham = await EsaDepo.oku('takip');
    if (ham == null || ham.isEmpty) return;
    try {
      final c = jsonDecode(ham);
      if (c is List) {
        yerler.value = [for (final e in c) if (TakipYer.fromJson(e) != null) TakipYer.fromJson(e)!];
      }
    } catch (_) {}
  }

  static Future<void> _yaz() =>
      EsaDepo.yaz('takip', jsonEncode([for (final y in yerler.value) y.toJson()]));

  static Future<void> yerEkle(String ad, String not) async {
    await yukle();
    yerler.value = [
      TakipYer(DateTime.now().microsecondsSinceEpoch.toString(), ad, not, const []),
      ...yerler.value,
    ];
    await _yaz();
  }

  static Future<void> guncelle(TakipYer y) async {
    yerler.value = [for (final e in yerler.value) e.id == y.id ? y : e];
    await _yaz();
  }

  static Future<void> yerSil(String id) async {
    yerler.value = [for (final e in yerler.value) if (e.id != id) e];
    await _yaz();
  }

  static Future<void> hepsiniSil() async {
    yerler.value = [];
    await _yaz();
  }
}

double? _sayi(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
String _f(double? v, [int n = 1]) => v == null ? '-' : v.toStringAsFixed(n);
String _p(double? v) => v == null ? '-' : '%${v.toStringAsFixed(1)}';

class TakipListesiEkrani extends StatefulWidget {
  const TakipListesiEkrani({super.key});
  @override
  State<TakipListesiEkrani> createState() => _TakipListesiEkraniState();
}

class _TakipListesiEkraniState extends State<TakipListesiEkrani> {
  @override
  void initState() {
    super.initState();
    EsaTakip.yukle();
  }

  Future<void> _yeni() async {
    final ad = TextEditingController();
    final not = TextEditingController();
    final tamam = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Yeni takip yeri'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: ad, decoration: const InputDecoration(labelText: 'Yer / müşteri adı')),
          const SizedBox(height: 8),
          TextField(controller: not, decoration: const InputDecoration(labelText: 'Not (abone no, adres... isteğe bağlı)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('EKLE')),
        ],
      ),
    );
    if (tamam == true && ad.text.trim().isNotEmpty) {
      await EsaTakip.yerEkle(ad.text.trim(), not.text.trim());
    }
    ad.dispose();
    not.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Müşteri Takibi',
      body: ValueListenableBuilder<List<TakipYer>>(
        valueListenable: EsaTakip.yerler,
        builder: (context, liste, _) => ListView(padding: const EdgeInsets.all(14), children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.add_rounded),
            label: const Text('YENİ TAKİP YERİ', style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: _yeni,
          ),
          const SizedBox(height: 8),
          if (liste.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Henüz takip yeri yok. Bir müşteri veya tesis ekleyip her ziyarette '
                'sayaç endekslerini kaydedin; uygulama dönemsel tüketimi ve olası '
                'sorunları gösterir. Veriler yalnızca bu cihazda saklanır.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final y in liste)
            Card(
              child: ListTile(
                leading: const Icon(Icons.business_rounded),
                title: Text(y.ad),
                subtitle: Text(y.olcumler.isEmpty
                    ? 'Ölçüm yok'
                    : '${y.olcumler.length} ölçüm · son: ${_tarihYaz(y.sirali.last.z)}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => TakipYerEkrani(id: y.id))),
              ),
            ),
        ]),
      ),
    );
  }
}

class TakipYerEkrani extends StatelessWidget {
  final String id;
  const TakipYerEkrani({super.key, required this.id});

  String _rapor(TakipYer y, List<TakipDonem> d) {
    final b = StringBuffer('*ESA — Müşteri Takibi*\n');
    for (final s in EsaProfil.satirlar) {
      b.writeln(s);
    }
    b.writeln('Yer: ${y.ad}');
    if (y.not.isNotEmpty) b.writeln('Not: ${y.not}');
    b.writeln('\nDÖNEMLER');
    for (final x in d.reversed) {
      b.writeln('${_tarihYaz(x.bas.z)} – ${_tarihYaz(x.son.z)}');
      b.writeln('Tüketim: ${_f(x.tuketim)} kWh · Günlük: ${_f(x.gunluk)} kWh · Ort. güç: ${_f(x.ortKw)} kW');
      b.writeln('Endüktif ${_p(x.enduktifOran)} · Kapasitif ${_p(x.kapasitifOran)}');
      for (final u in x.uyarilar) {
        b.writeln('! $u');
      }
      b.writeln('');
    }
    b.write('Ön değerlendirme niteliğindedir.\nElektrik Saha Asistanı (ESA)');
    return b.toString();
  }

  Future<void> _olcumEkle(BuildContext context, TakipYer y) async {
    var zaman = DateTime.now();
    final ae = TextEditingController(), ei = TextEditingController(), ek = TextEditingController();
    final cs = TextEditingController(), kw = TextEditingController(), nt = TextEditingController();
    final m = ScaffoldMessenger.of(context);
    final tamam = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setD) => AlertDialog(
          title: const Text('Yeni ölçüm'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(_tarihYaz(zaman.millisecondsSinceEpoch)),
                onPressed: () async {
                  final t = await showDatePicker(
                      context: d,
                      initialDate: zaman,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 1)));
                  if (t == null || !d.mounted) return;
                  final s = await showTimePicker(context: d, initialTime: TimeOfDay.fromDateTime(zaman));
                  setD(() => zaman = DateTime(t.year, t.month, t.day, s?.hour ?? zaman.hour, s?.minute ?? zaman.minute));
                },
              ),
              const SizedBox(height: 6),
              TextField(controller: ae, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Aktif endeks (kWh)')),
              TextField(controller: ei, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Endüktif reaktif endeks (kVArh)')),
              TextField(controller: ek, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kapasitif reaktif endeks (kVArh)')),
              TextField(controller: cs, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Anlık cosφ (isteğe bağlı)')),
              TextField(controller: kw, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Anlık güç, kW (isteğe bağlı)')),
              TextField(controller: nt, decoration: const InputDecoration(labelText: 'Not (isteğe bağlı)')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
            TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('KAYDET')),
          ],
        ),
      ),
    );
    if (tamam == true) {
      final o = TakipOlcum(zaman.millisecondsSinceEpoch,
          ae: _sayi(ae.text), ei: _sayi(ei.text), ek: _sayi(ek.text),
          cos: _sayi(cs.text), kw: _sayi(kw.text), not: nt.text.trim());
      if (o.ae == null && o.ei == null && o.ek == null && o.cos == null && o.kw == null) {
        m.showSnackBar(const SnackBar(content: Text('En az bir değer girin.')));
      } else {
        await EsaTakip.guncelle(y.kopya(olcumler: [...y.olcumler, o]));
      }
    }
    for (final c in [ae, ei, ek, cs, kw, nt]) {
      c.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<TakipYer>>(
      valueListenable: EsaTakip.yerler,
      builder: (context, liste, _) {
        final y = liste.where((e) => e.id == id).firstOrNull;
        if (y == null) {
          return const AppScaffold(title: 'Takip yeri', body: Center(child: Text('Kayıt bulunamadı.')));
        }
        final donemler = takipDonemleri(y);
        final enBuyuk = donemler.map((e) => e.gunluk ?? 0).fold<double>(0, max);
        return AppScaffold(
          title: y.ad,
          body: ListView(padding: const EdgeInsets.all(14), children: [
            if (y.not.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(y.not)),
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('ÖLÇÜM EKLE', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _olcumEkle(context, y),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('PAYLAŞ'),
                  onPressed: donemler.isEmpty
                      ? null
                      : () => metniPaylas(context, _rapor(y, donemler)),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            if (donemler.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Dönem analizi için en az iki ölçüm gerekir.', textAlign: TextAlign.center),
              ),
            for (final x in donemler.reversed)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${_tarihYaz(x.bas.z)} – ${_tarihYaz(x.son.z)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Tüketim ${_f(x.tuketim)} kWh · günlük ${_f(x.gunluk)} kWh · ort. güç ${_f(x.ortKw)} kW'),
                    Text('Endüktif ${_p(x.enduktifOran)} · Kapasitif ${_p(x.kapasitifOran)} · cosφ ≈ ${_f(x.cosYaklasik, 2)}'),
                    if (enBuyuk > 0 && x.gunluk != null && x.gunluk! > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: LinearProgressIndicator(value: (x.gunluk! / enBuyuk).clamp(0.0, 1.0)),
                      ),
                    for (final u in x.uyarilar)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.warning_amber_rounded, size: 17, color: Colors.orange),
                          const SizedBox(width: 6),
                          Expanded(child: Text(u, style: const TextStyle(fontSize: 13))),
                        ]),
                      ),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            const Text('Ölçümler', style: TextStyle(fontWeight: FontWeight.bold)),
            for (final o in y.sirali.reversed)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_tarihYaz(o.z)),
                subtitle: Text([
                  if (o.ae != null) 'Aktif ${_f(o.ae, 0)}',
                  if (o.ei != null) 'Endüktif ${_f(o.ei, 0)}',
                  if (o.ek != null) 'Kapasitif ${_f(o.ek, 0)}',
                  if (o.cos != null) 'cosφ ${_f(o.cos, 2)}',
                  if (o.kw != null) '${_f(o.kw)} kW',
                  if (o.not.isNotEmpty) o.not,
                ].join(' · ')),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => EsaTakip.guncelle(
                      y.kopya(olcumler: [for (final e in y.olcumler) if (e.z != o.z) e])),
                ),
              ),
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Bu takip yerini sil'),
              onPressed: () async {
                final nav = Navigator.of(context);
                final tamam = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: const Text('Silinsin mi?'),
                    content: Text('${y.ad} ve tüm ölçümleri silinir.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
                      TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('SİL')),
                    ],
                  ),
                );
                if (tamam == true) {
                  nav.pop();
                  await EsaTakip.yerSil(y.id);
                }
              },
            ),
          ]),
        );
      },
    );
  }
}
