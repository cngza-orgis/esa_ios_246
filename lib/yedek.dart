part of 'main.dart';

// Yedekleme: tüm yerel veriyi tek metin olarak paylaşır / yapıştırılan metinden geri yükler.
const _yedekAnahtarlari = ['profil', 'ayar_profil', 'ayar_sor', 'kayitlar', 'takip'];
const _yedekBaslik = 'ESA-YEDEK-1';

Future<String> yedekMetniOlustur() async {
  final m = <String, String>{};
  for (final k in _yedekAnahtarlari) {
    final v = await EsaDepo.oku(k);
    if (v != null && v.isNotEmpty) m[k] = v;
  }
  return '$_yedekBaslik\n${base64Encode(utf8.encode(jsonEncode(m)))}';
}

/// Başarılıysa null, değilse hata metni döndürür.
Future<String?> yedekGeriYukle(String metin) async {
  try {
    final satirlar = metin.trim().split(RegExp(r'\s+'));
    final i = satirlar.indexOf(_yedekBaslik);
    if (i < 0 || i + 1 >= satirlar.length) return 'ESA yedek metni bulunamadı.';
    final c = jsonDecode(utf8.decode(base64Decode(satirlar[i + 1])));
    if (c is! Map) return 'Yedek biçimi geçersiz.';
    for (final k in _yedekAnahtarlari) {
      final v = c[k];
      if (v is String) await EsaDepo.yaz(k, v);
    }
    await EsaKayitlar.yenidenYukle();
    await EsaTakip.yenidenYukle();
    await EsaProfil.yukle();
    return null;
  } catch (_) {
    return 'Yedek okunamadı; metni eksiksiz yapıştırdığınızdan emin olun.';
  }
}

Future<void> yedekGeriYuklePenceresi(BuildContext context) async {
  final kutu = TextEditingController();
  final m = ScaffoldMessenger.of(context);
  final nav = Navigator.of(context);
  final tamam = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Yedeği geri yükle'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Yedek metnini aşağıya yapıştırın. Bu cihazdaki kayıtlar, takip verileri ve profil yedektekiyle değişir.'),
        const SizedBox(height: 8),
        TextField(controller: kutu, maxLines: 4, decoration: const InputDecoration(border: OutlineInputBorder())),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('VAZGEÇ')),
        TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('GERİ YÜKLE')),
      ],
    ),
  );
  if (tamam != true) return;
  final hata = await yedekGeriYukle(kutu.text);
  if (hata == null) {
    m.showSnackBar(const SnackBar(content: Text('Yedek geri yüklendi')));
    nav.pop();
  } else {
    m.showSnackBar(SnackBar(content: Text(hata)));
  }
}
