part of 'main.dart';

// ============================================================
// HESAP PAYLAŞIMI
// Ekrandaki girdileri ve sonuçları tek metin bloğunda toplar,
// telefonun paylaşım menüsüne (WhatsApp, Keep, SMS...) verir.
// ============================================================

const MethodChannel _paylasKanali = MethodChannel('com.orgis.esa/paylas');

/// Paylaşım metnine alınmayacak bölümleri işaretler.
class PaylasHaric extends StatelessWidget {
  final Widget child;
  const PaylasHaric({super.key, required this.child});
  @override
  Widget build(BuildContext context) => child;
}

/// Hesap yapıldığı andaki girdiler (ekran başına).
final Expando<String> _hesapGirdileri = Expando<String>();

void girdileriKaydet(BuildContext context) {
  final ekran = ModalRoute.of(context);
  final kok = ekran is ModalRoute ? ekran.subtreeContext : null;
  if (kok == null) return;
  _hesapGirdileri[ekran!] = _ekraniTopla(kok).$1.join('\n');
}

/// Hesaptan sonra girdi değiştiyse true döner.
bool sonucEskimis(BuildContext context) {
  final ekran = ModalRoute.of(context);
  final kok = ekran?.subtreeContext;
  if (kok == null) return false;
  final kayit = _hesapGirdileri[ekran!];
  return kayit != null && kayit != _ekraniTopla(kok).$1.join('\n');
}

(List<String>, List<String>) _ekraniTopla(BuildContext context) {
  final girdiler = <String>[];
  final sonuclar = <String>[];
  final basliklar = <String>{}; // bölüm başlıkları metne alınmaz

  // Açılır listede seçili öğenin ekranda görünen yazısı.
  String? yazisi(Widget? w) {
    if (w is Text) return w.data ?? w.textSpan?.toPlainText();
    if (w is SizedBox) return yazisi(w.child);
    if (w is Padding) return yazisi(w.child);
    return null;
  }

  String? secimEtiketi(Element kok) {
    String? etiket;
    void ara(Element e) {
      final w = e.widget;
      if (w is InputDecorator) etiket = w.decoration.labelText;
      if (etiket == null) e.visitChildElements(ara);
    }

    kok.visitChildElements(ara);
    return etiket;
  }

  void gez(Element e) {
    final w = e.widget;
    if (w is PaylasHaric ||
        w is AppBar ||
        w is PaylasCubugu ||
        w is SnackBar ||
        w is AdviceCard && !w.error && !w.title.contains('Formül') ||
        w is ButtonStyleButton ||
        w is IconButton ||
        w is Icon ||
        w is Slider ||
        w is Offstage && w.offstage ||
        w is Visibility && !w.visible) {
      return;
    }
    if (w is TextField) {
      final etiket = w.decoration?.labelText ?? '';
      final deger = w.controller?.text.trim() ?? '';
      if (deger.isNotEmpty) girdiler.add('$etiket: $deger');
      return;
    }
    if (w is Drop) {
      girdiler.add('${w.label}: ${w.value}');
      return;
    }
    if (w is DropdownButton) {
      String? deger;
      for (final oge in w.items ?? const <DropdownMenuItem>[]) {
        if (oge.value == w.value) deger = yazisi(oge.child);
      }
      deger ??= w.value?.toString();
      if (deger != null) {
        girdiler.add('${secimEtiketi(e) ?? 'Seçim'}: $deger');
      }
      return;
    }
    if (w is CheckboxListTile) return;
    if (w is SectionCard) basliklar.add(w.title.trim());
    if (w is AdviceCard) {
      sonuclar.add('${w.title}: ${w.text}');
      return;
    }
    if (w is ResultCard) {
      final deger = '${w.value} ${w.subtitle ?? ''}'.trim();
      sonuclar.add(deger.contains('\n')
          ? '*${w.title}:*\n$deger'
          : '*${w.title}:* $deger');
      return;
    }
    if (w is Text || w is RichText) {
      final metin = (w is Text
              ? (w.data ?? w.textSpan?.toPlainText() ?? '')
              : (w as RichText).text.toPlainText())
          .trim();
      if (metin.isNotEmpty &&
          metin.length <= 220 &&
          !basliklar.contains(metin)) {
        sonuclar.add(metin);
      }
      return;
    }
    final ilk = sonuclar.length;
    final ilkGirdi = girdiler.length;
    e.visitChildElements(gez);
    // Aynı satırdaki "etiket - değer" çiftlerini birleştir.
    if (w is Row && girdiler.length == ilkGirdi) {
      final satir = sonuclar.sublist(ilk);
      if (satir.length == 2 &&
          satir.every((s) => !s.contains('\n') && s.length < 60)) {
        sonuclar
          ..removeRange(ilk, sonuclar.length)
          ..add('${satir[0]}: ${satir[1]}');
      }
    }
  }

  context.visitChildElements(gez);
  return (girdiler, sonuclar);
}

String hesapMetniOlustur(BuildContext context, String baslik) {
  final (girdiler, sonuclar) = _ekraniTopla(context);
  final akimVar = [...girdiler, ...sonuclar].any((e) => e.contains('Akım') || e.contains('kW'));
  return [
    '*ESA — $baslik*',
    if (girdiler.isNotEmpty) '\nGİRDİLER\n${girdiler.join('\n')}',
    if (sonuclar.isNotEmpty) '\nSONUÇLAR\n${sonuclar.join('\n')}',
    if (akimVar) '\nKabuller: trifaze U = 380 V, monofaze U = 230 V, √3 = 1,73',
    '\nÖn değerlendirme niteliğindedir.\nElektrik Saha Asistanı (ESA)',
  ].join('\n');
}

Future<void> metniPaylas(BuildContext context, String metin) async {
  final kutu = context.findRenderObject() as RenderBox?;
  final konum =
      kutu == null ? Offset.zero : kutu.localToGlobal(Offset.zero);
  try {
    await _paylasKanali.invokeMethod<void>('paylas', {
      'metin': metin,
      'x': konum.dx,
      'y': konum.dy,
      'w': kutu?.size.width ?? 1,
      'h': kutu?.size.height ?? 1,
    });
  } catch (_) {
    // Paylaşım menüsü yoksa (web ön izleme) metni göster.
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Paylaşılacak metin'),
        content: SingleChildScrollView(child: SelectableText(metin)),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: metin));
              if (d.mounted) Navigator.of(d).pop();
            },
            child: const Text('KOPYALA'),
          ),
          TextButton(
            onPressed: () => Navigator.of(d).pop(),
            child: const Text('KAPAT'),
          ),
        ],
      ),
    );
  }
}

class PaylasCubugu extends StatelessWidget {
  final String baslik;
  const PaylasCubugu({super.key, required this.baslik});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
        child: Builder(
          builder: (dugme) => Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: const Text('KAYDET',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () async {
                  FocusManager.instance.primaryFocus?.unfocus();
                  final m = ScaffoldMessenger.of(dugme);
                  if (sonucEskimis(dugme)) {
                    m.showSnackBar(const SnackBar(
                        content: Text('Girdiler değişti. Önce HESAPLA\'ya basın.')));
                    return;
                  }
                  final ekran = Scaffold.of(dugme).context;
                  final metin = hesapMetniOlustur(ekran, baslik);
                  if (!metin.contains('SONUÇLAR')) {
                    m.showSnackBar(const SnackBar(
                        content: Text('Kaydedilecek sonuç yok. Önce HESAPLA\'ya basın.')));
                    return;
                  }
                  final ust = await raporUstBilgisi(dugme);
                  if (ust == null) return;
                  EsaKayitlar.ekle(baslik, ustBilgiEkle(metin, ust));
                  m.hideCurrentSnackBar();
                  m.showSnackBar(const SnackBar(
                      content: Text('Kaydedildi. Ana menü > Kayıtlı Hesaplar'),
                      duration: Duration(seconds: 2)));
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child:           OutlinedButton.icon(
            icon: const Icon(Icons.share_rounded, size: 18),
            label: const Text(
              'HESABI PAYLAŞ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () async {
              FocusManager.instance.primaryFocus?.unfocus();
              if (sonucEskimis(dugme)) {
                ScaffoldMessenger.of(dugme).showSnackBar(const SnackBar(
                  content: Text(
                      'Girdiler değişti. Paylaşmadan önce HESAPLA\'ya basın.'),
                ));
                return;
              }
              final ekran = Scaffold.of(dugme).context;
              final metin = hesapMetniOlustur(ekran, baslik);
              final ust = await raporUstBilgisi(dugme);
              if (ust == null || !dugme.mounted) return;
              metniPaylas(dugme, ustBilgiEkle(metin, ust));
            },
          )),
          ]),
        ),
      ),
    );
  }
}
