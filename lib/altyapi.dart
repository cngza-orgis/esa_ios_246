part of 'main.dart';

// ============================================================
// ALTYAPI: yerel depo + özellik katmanları
// Eklenti kullanmaz; Android SharedPreferences ve iOS UserDefaults'a
// yerel kanalla yazar. Web ön izlemede yalnızca bellekte tutulur.
// ============================================================

const MethodChannel _depoKanali = MethodChannel('com.orgis.esa/depo');

class EsaDepo {
  static final Map<String, String> _bellek = {};

  static Future<String?> oku(String anahtar) async {
    try {
      final v = await _depoKanali.invokeMethod<String>('oku', {'k': anahtar});
      if (v != null) _bellek[anahtar] = v;
      return v ?? _bellek[anahtar];
    } catch (_) {
      return _bellek[anahtar];
    }
  }

  static Future<void> yaz(String anahtar, String deger) async {
    _bellek[anahtar] = deger;
    try {
      await _depoKanali.invokeMethod<void>('yaz', {'k': anahtar, 'v': deger});
    } catch (_) {}
  }
}

enum EsaPlan { ucretsiz, orta, guclu, ileri }

/// Her özelliğin açılması için gereken en düşük katman.
/// Yeni özellik eklerken yalnızca bu listeye satır eklenir.
enum EsaOzellik {
  hesapGecmisi(EsaPlan.orta),
  favoriler(EsaPlan.orta),
  raporPdf(EsaPlan.orta),
  projeNotlari(EsaPlan.orta),
  kisaDevre(EsaPlan.guclu),
  cevrimEmpedansi(EsaPlan.guclu),
  harmonikNotr(EsaPlan.guclu),
  gesPro(EsaPlan.ileri),
  topluHesap(EsaPlan.ileri);

  final EsaPlan gerekenPlan;
  const EsaOzellik(this.gerekenPlan);
}

class EsaYetki {
  /// Satın alma bağlanana kadar false: hiçbir özellik kilitlenmez.
  static const bool kilitlerAktif = false;

  static final ValueNotifier<EsaPlan> plan = ValueNotifier(EsaPlan.ucretsiz);

  static Future<void> yukle() async {
    final kayit = await EsaDepo.oku('plan');
    for (final p in EsaPlan.values) {
      if (p.name == kayit) plan.value = p;
    }
  }

  static Future<void> planAyarla(EsaPlan p) async {
    plan.value = p;
    await EsaDepo.yaz('plan', p.name);
  }

  static bool acik(EsaOzellik o) =>
      !kilitlerAktif || plan.value.index >= o.gerekenPlan.index;
}
