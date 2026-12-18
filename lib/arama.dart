part of 'main.dart';

// ============================================================
// ARAÇ ARAMA + RAPOR BİLGİSİ
// ============================================================

class _AramaSonucu {
  final String ad, aciklama, ust;
  final Widget sayfa;
  const _AramaSonucu(this.ad, this.aciklama, this.ust, this.sayfa);
  String get metin => '$ad $aciklama $ust'.toLowerCase();
}

class AracAraEkrani extends StatefulWidget {
  const AracAraEkrani({super.key});
  @override
  State<AracAraEkrani> createState() => _AracAraEkraniState();
}

class _AracAraEkraniState extends State<AracAraEkrani> {
  final _ctrl = TextEditingController();
  final List<_AramaSonucu> _hepsi = [];
  final _gizliAnahtar = GlobalKey();
  bool _hazir = false;

  @override
  void initState() {
    super.initState();
    // Alt menülerin içeriği build içinde üretildiği için görünmez biçimde kurulup okunur.
    WidgetsBinding.instance.addPostFrameCallback((_) => _topla());
  }

  void _topla() {
    final kok = _gizliAnahtar.currentContext;
    if (kok == null) return;
    final menuler = <SubMenu>[];
    void gez(Element e) {
      if (e.widget is SubMenu) {
        menuler.add(e.widget as SubMenu);
        return;
      }
      e.visitChildElements(gez);
    }

    (kok as Element).visitChildElements(gez);
    for (final m in menuler) {
      for (final o in m.items) {
        _hepsi.add(_AramaSonucu(o.title, o.desc, m.title, o.page));
      }
    }
    for (final a in _AnaMenuState.araclar) {
      if (!_menuMu(a.page)) {
        _hepsi.add(_AramaSonucu(a.title, '', 'Ana menü', a.page));
      }
    }
    if (mounted) setState(() => _hazir = true);
  }

  static bool _menuMu(Widget w) =>
      w is HatSebekeMenu ||
      w is PanoMenu ||
      w is KompMenu ||
      w is MotorMenu ||
      w is GesMenu ||
      w is SantiyeMenu;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _ctrl.text.trim().toLowerCase();
    final sonuc = q.isEmpty
        ? _hepsi
        : _hepsi.where((s) => s.metin.contains(q)).toList();
    return AppScaffold(
      title: 'Araç Ara',
      body: Stack(children: [
        Offstage(
          child: Column(
            key: _gizliAnahtar,
            children: [
              for (final a in _AnaMenuState.araclar)
                if (_menuMu(a.page)) SizedBox(height: 1, child: a.page),
            ],
          ),
        ),
        Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Örn. motor, kablo, topraklama, trafo',
              ),
            ),
          ),
          Expanded(
            child: ListView(children: [
              if (!_hazir) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              if (_hazir && sonuc.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Text('Sonuç bulunamadı.', textAlign: TextAlign.center)),
              for (final s in sonuc)
                ListTile(
                  title: Text(s.ad),
                  subtitle: Text([s.ust, if (s.aciklama.isNotEmpty) s.aciklama].join(' · '),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => s.sayfa)),
                ),
            ]),
          ),
        ]),
      ]),
    );
  }
}
