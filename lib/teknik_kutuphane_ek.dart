part of 'main.dart';

// Teknik kütüphane genişletmesi. Satır biçimi:
// başlık|özet|nedir|nasıl|sahada|dikkat
// id 'x-<grup>-<sıra>' biçimindedir; grup, ekrandaki kategori kartını belirler.

const String _ekKaynak =
    'Genel mühendislik bilgisi — güncel standart, mevzuat ve üretici verisiyle doğrulayın';

List<EsaTeknikKonu> _ek(String grup, String kategori, String araclar, String veri) {
  var n = 0;
  return [
    for (final satir in veri.trim().split('\n'))
      if (satir.split('|').length == 6)
        () {
          final p = satir.split('|');
          return EsaTeknikKonu(
            id: 'x-$grup-${n++}', kategori: kategori, baslik: p[0], ozet: p[1],
            nedir: p[2], nasil: p[3], saha: p[4], dikkat: p[5],
            ilgiliAraclar: araclar, kaynak: _ekKaynak,
          );
        }(),
  ];
}

final List<EsaTeknikKonu> esaEkBilgiler = [
  ..._ek('elektrik_temelleri', 'Elektrik Temelleri', 'Hat Analizi, Sigorta', r'''
Ohm yasası|Gerilim, akım ve direnç ilişkisi.|Doğrusal bir elemanda U = I × R bağıntısıdır.|İki büyüklük biliniyorsa üçüncüsü hesaplanır.|Isıtıcı direncinden çektiği akımı kontrol etmek.|AC devrede bobin ve kapasite varsa R yerine empedans kullanılır.
Kirchhoff yasaları|Düğüm akımları ve çevre gerilimleri.|Bir düğüme giren akımların toplamı çıkanlara, çevredeki gerilimlerin toplamı sıfıra eşittir.|Kollara yön verilip denklemler yazılır.|Nötr akımını faz akımlarının vektör toplamından yorumlamak.|AC'de toplam aritmetik değil vektöreldir.
Aktif güç (P)|İşe dönüşen güç, birimi kW.|Yükte ısı, hareket ve ışığa dönüşen güçtür.|Trifazede P = √3 × U × I × cosφ.|Sayaçtan ve etiketten yük tayini.|kW ile kVA karıştırılmamalıdır.
Reaktif güç (Q)|Manyetik ve elektrik alan için gidip gelen güç, kVAr.|İş yapmaz fakat hat ve trafoyu yükler.|Q = P × tanφ.|Kompanzasyon ihtiyacının belirlenmesi.|Endüktif ve kapasitif yönler ayrı değerlendirilir.
Görünür güç (S)|Kaynağın taşıdığı toplam güç, kVA.|P ve Q'nun vektörel toplamıdır.|S = √(P² + Q²).|Trafo ve jeneratör boyutlandırma.|Trafo gücü kW olarak değil kVA olarak verilir.
Güç faktörü kavramı|Aktif gücün görünür güce oranı.|Sinüsoidal devrede cosφ'ye eşittir.|PF = P / S.|Düşük değerde aynı iş için akım artar.|Harmonikli yükte güç faktörü cosφ'den düşüktür.
Frekans|Saniyedeki periyot sayısı, Hz.|Türkiye şebekesi 50 Hz'dir.|Periyot T = 1 / f.|Motor devri ve reaktans frekansa bağlıdır.|60 Hz ekipmanı 50 Hz'de doğrudan varsaymayın.
Empedans|AC akımına toplam karşı koyma.|Direnç ve reaktansın vektörel toplamıdır.|Z = √(R² + X²).|Kısa devre akımı ve çevrim empedansı hesabı.|Kablo reaktansı büyük kesitlerde ihmal edilmemelidir.
Yıldız ve üçgen bağlantı|Üç fazlı sargı düzenleri.|Yıldızda Uhat = √3 × Ufaz, üçgende Ihat = √3 × Ifaz.|Sargı gerilimine göre bağlantı seçilir.|Motor klemens köprüleri.|Yanlış bağlantı sargıyı yakabilir.
Faz sırası|Fazların zamanda izlediği sıra.|Üç fazlı motorun dönüş yönünü belirler.|Faz sırası ölçerle kontrol edilir.|Pompa ve kompresör devreye alma.|Yön değiştirmek için iki faz yer değiştirilir; enerji kesilmelidir.
Faz dengesizliği|Faz akım veya gerilimlerinin eşit olmaması.|Nötr akımı ve motor ısınmasını artırır.|Fazlar ayrı ölçülüp ortalamadan sapma izlenir.|Tek fazlı yüklerin fazlara dağıtılması.|Küçük gerilim dengesizliği motorda büyük akım dengesizliği yapar.
'''),
  ..._ek('ag_og', 'AG / OG Sistemleri', 'Hat Analizi, Pano', r'''
Radyal şebeke|Tek yönden beslenen dağıtım.|Kaynaktan yüke tek yol vardır.|Arıza noktasından sonrası enerjisiz kalır.|Köy ve kırsal fider düzeni.|Yedeklilik yoktur.
Ring (halka) şebeke|İki yönden beslenebilen düzen.|Halka normalde bir noktadan açık işletilir.|Arızalı kesim ayrılıp diğer yönden beslenir.|Kentsel OG dağıtım.|Manevrada paralel ve geri besleme kontrol edilir.
Fider|Merkezden çıkan besleme kolu.|Kesici veya sigorta ile korunan çıkıştır.|Her fider yükü ve koruması ayrı izlenir.|Arıza yerinin daraltılması.|Etiket ve tek hat şeması güncel olmalıdır.
Tek hat şeması|Tesisin sadeleştirilmiş elektrik şeması.|Kaynak, trafo, kesici, bara ve çıkışları gösterir.|Yukarıdan aşağı enerji akışı izlenir.|Manevra ve bakım planlama.|Sahadaki değişiklik şemaya işlenmelidir.
Dağıtım trafosu merkezi|OG'yi AG'ye dönüştüren tesis.|OG teçhizat, trafo ve AG panodan oluşur.|Direk tipi veya bina/köşk tipi kurulur.|Periyodik bakım ve yük ölçümü.|Yaklaşma mesafeleri ve topraklamalar kontrol edilir.
Manevra|Şebekede açma kapama işlemleri dizisi.|Yük altında ve yüksüz cihazların doğru sırayla işletilmesidir.|Yazılı sıra, teyit ve kayıtla yapılır.|Arıza giderme ve bakım hazırlığı.|Ayırıcı yük altında açılmaz.
Havai hat|Direk üzerinde taşınan iletkenli hat.|Açık iletken veya ALPEK kullanılır.|Açıklık, sehim ve izolatör birlikte tasarlanır.|Ağaç teması ve gevşek irtibat kontrolü.|Kopuk iletkene yaklaşılmaz.
Yeraltı hattı|Toprak içinde veya kanalda kablolu hat.|Mekanik koruma ve ikaz bandı ile döşenir.|Derinlik, yatak ve gruplama proje şartına göre uygulanır.|Kazı öncesi güzergâh tespiti.|Plan dışı kablo olasılığı her zaman düşünülür.
ALPEK kablo|Havai askılı yalıtımlı alüminyum demet.|Faz iletkenleri ve askı teli birlikte bükülüdür.|Gergi ve askı takımlarıyla monte edilir.|Kırsal ve dar sokak AG hatları.|Yalıtımlı olması gerilimsiz sayılacağı anlamına gelmez.
Kayıp ve kaçak|Teknik kayıp ile ölçülmeyen tüketim.|İletken ve trafo kayıpları teknik kayıptır.|Enerji dengesi ile izlenir.|Yük ölçümü ve abone karşılaştırması.|Şüpheli durumda yetkili prosedür izlenir.
'''),
  ..._ek('kablo', 'Kablolar ve İletkenler', 'Kablo Taşıma Kapasitesi, Gerilim Düşümü', r'''
XLPE yalıtım|Çapraz bağlı polietilen.|PVC'ye göre daha yüksek işletme sıcaklığına dayanır.|Kapasite tablosu XLPE sütunundan okunur.|OG ve yüksek yüklü AG kabloları.|Başlık ve ek malzemesi yalıtıma uygun olmalıdır.
PVC yalıtım|Yaygın termoplastik yalıtım.|Tipik iletken işletme sınırı 70 °C'dir.|Ortam sıcaklığı yükselince kapasite düşürülür.|NYY, NYM ve H07 serileri.|Soğukta döşeme çatlama riski taşır.
Bakır ve alüminyum iletken|İletken malzemesi seçimi.|Alüminyumun iletkenliği bakırın yaklaşık yüzde 60'ıdır.|Aynı akım için alüminyumda daha büyük kesit seçilir.|Ana kolon ve dağıtım hatları.|Geçişlerde bimetal pabuç kullanılır.
Zırhlı kablo|Mekanik darbeye karşı korumalı kablo.|Çelik tel veya şerit zırh içerir.|Zırh uygun rakorla topraklanır.|Gömülü ve darbe riskli güzergâhlar.|Tek damarlı AC kabloda manyetik çelik zırh kullanılmaz.
Halojensiz (LSZH) kablo|Yangında az duman ve halojensiz gaz.|İnsan yoğun yapılarda tercih edilir.|Proje ve yangın şartına göre seçilir.|Hastane, AVM, okul.|Halojensiz olmak yangına dayanıklı olmak demek değildir.
Yangına dayanıklı kablo|Yangında belirli süre devreyi sürdürür.|Acil sistem beslemelerinde kullanılır.|Kablo ile taşıyıcı sistem birlikte değerlendirilir.|Duman tahliye ve yangın pompası.|Sıradan askı sistemi dayanımı bozabilir.
Bükülme yarıçapı|Kabloya verilebilecek en küçük kıvrım.|Dış çapın katı olarak üretici belirler.|Güzergâh dönüşleri buna göre planlanır.|Pano girişi ve rögar dönüşleri.|Fazla bükme yalıtımı zedeler.
Kablo pabucu ve sıkma|İletkenin güvenli sonlandırılması.|Kesit ve malzemeye uygun pabuç ezilerek bağlanır.|Doğru matris ve tork kullanılır.|Gevşek bağlantı ısınmasının önlenmesi.|Termal kamera ile yük altında kontrol edilir.
Kablo eki ve başlığı|Kablo devamı ve uç sonlandırması.|Isı veya soğuk büzüşmeli setlerle yapılır.|Üretici soyma ölçüleri izlenir.|OG kablo arızalarında onarım.|Nem ve kirlilik ek arızasının başlıca nedenidir.
Yalıtım direnci testi|Yalıtımın sağlamlık ölçümü.|DC test gerilimiyle iletkenler arası ve toprağa ölçülür.|Devre enerjisiz ve elektronik ayrılmışken uygulanır.|Yeni tesis kabulü ve arıza arama.|Test sonrası kablo deşarj edilir.
Nötr kesiti seçimi|Nötr iletkeninin boyutlandırılması.|Dengeli yükte akım küçüktür, harmonikte büyüyebilir.|3 ve katı harmonikler değerlendirilir.|LED ve bilgisayar yoğun tesisler.|Küçültülmüş nötr aşırı ısınabilir.
'''),
  ..._ek('koruma', 'Koruma ve Anahtarlama', 'Sigorta, Pano', r'''
Aşırı yük|Uzun süreli anma üstü akım.|Isınma etkisiyle yalıtımı yaşlandırır.|Termik eleman ters zamanlı açar.|Kablo ve motor koruması.|Koruma ayarı kablo kapasitesini aşmamalıdır.
Kısa devre|Çok düşük empedanslı arıza.|Akım anmanın katlarca üstüne çıkar.|Manyetik eleman veya sigorta hızlı açar.|Kesme kapasitesi seçimi.|Cihazın kesme kapasitesi noktadaki akımdan büyük olmalıdır.
B, C, D açma eğrileri|MCB ani açma aralıkları.|B 3–5 In, C 5–10 In, D 10–20 In aralığındadır.|Yükün kalkış akımına göre seçilir.|Aydınlatmada B/C, motorlu yükte C/D.|Yüksek eğri arıza çevrim koşulunu zorlaştırır.
Kesme kapasitesi (Icu/Icn)|Cihazın güvenle kesebileceği en büyük akım.|kA olarak belirtilir.|Hesaplanan kısa devre akımıyla karşılaştırılır.|Trafoya yakın pano seçimi.|Ics değeri tekrar hizmet verme yeteneğini gösterir.
NH bıçaklı sigorta|Yüksek kesme kapasiteli güç sigortası.|Boyut ve sınıfına göre altlığa takılır.|gG genel amaç, aM motor kısa devre korumasıdır.|AG dağıtım panoları.|Özel pense ile ve yüksüz değiştirilir.
Termik manyetik şalter|Termik ve manyetik açmalı koruma.|Aşırı yük ve kısa devreyi birlikte korur.|Ir ve Im ayarları yüke göre yapılır.|Pano girişleri.|Ayarsız bırakılan cihaz koruma sağlamayabilir.
Elektronik açma ünitesi|Ayarlanabilir mikroişlemcili koruma.|Uzun, kısa, ani ve toprak arıza kademeleri sunar.|Selektiviteye göre akım ve süre ayarlanır.|Büyük güçlü ana şalterler.|Ayarlar kayıt altına alınır.
Kaçak akım tipleri AC A F B|RCD'nin algıladığı akım dalga şekli.|AC sinüs, A darbeli DC, B düz DC bileşenini de algılar.|Yükün elektronik yapısına göre seçilir.|VFD, şarj istasyonu, inverter devreleri.|Yanlış tip kaçağı görmeyebilir.
Toroid ve kaçak akım rölesi|Büyük akımlarda ayrı algılamalı koruma.|Toroid iletkenlerin toplam akımını ölçer, röle açtırır.|Tüm faz ve nötr toroidden geçirilir, PE geçirilmez.|Pano girişi yangın koruması.|Açtırma bobini ve test butonu denenir.
Parafudr (SPD)|Aşırı gerilim darbesini toprağa akıtır.|Tip 1, 2, 3 kademeleri vardır.|Pano girişine kısa bağlantıyla monte edilir.|Yıldırım riski ve elektronik yük.|Uzun bağlantı koruma seviyesini bozar.
Aşırı ve düşük gerilim rölesi|Gerilim sınır dışına çıkınca açtırır.|Nötr kopmasına karşı da koruma sağlar.|Alt üst sınır ve gecikme ayarlanır.|Hassas cihazlı tesisler.|Ayar, şebeke toleransına uygun olmalıdır.
Sekonder koruma rölesi|OG fiderde CT bilgisiyle açtırma.|Aşırı akım ve toprak arıza fonksiyonları içerir.|Koordinasyon hesabına göre ayarlanır.|Hücre koruması.|Açtırma devresi beslemesi düzenli test edilir.
'''),
  ..._ek('motor', 'Motorlar', 'Motor Koruma & Yol Verme', r'''
Asenkron motor|Sanayide en yaygın motor.|Stator döner alanı rotoru endükleyerek döndürür.|Etikete göre besleme ve koruma seçilir.|Pompa, fan, konveyör.|Boşta akım da yüksek olabilir.
Kayma|Döner alan ile rotor devri farkı.|s = (ns − n) / ns.|Senkron devir ns = 120 × f / kutup sayısı.|Etiket devrinden kutup sayısı tayini.|Aşırı kayma aşırı yük belirtisidir.
Motor etiketi okuma|kW, gerilim, akım, devir, cosφ, verim.|Bağlantı ve koruma seçiminin ana verisidir.|Δ/Y gerilimleri şebekeyle karşılaştırılır.|Termik ayarı etiket akımına göre yapılır.|Katalog tahmini etiketin yerini tutmaz.
Verim sınıfları IE|Motorun enerji verim sınıfı.|IE1'den IE4 ve üzerine verim artar.|Yıllık çalışma saatine göre tasarruf hesaplanır.|Eski motor yenileme.|Yüksek verimli motorda kalkış akımı yüksek olabilir.
Koruma derecesi IP|Toz ve suya karşı gövde koruması.|İlk rakam katı cisim, ikinci rakam sudur.|Ortama göre seçilir.|Dış ortam ve yıkamalı alanlar.|Rakor ve kapak contası bozulursa IP düşer.
Yalıtım sınıfı|Sargının sıcaklık dayanımı.|B 130, F 155, H 180 °C sınıflarıdır.|Ortam ve yüke göre yeterliliği değerlendirilir.|Sarım yenileme.|Her 10 °C fazla sıcaklık ömrü belirgin kısaltır.
Termik röle ayarı|Aşırı yük korumasının ayarı.|Rölenin bulunduğu koldan geçen akıma göre yapılır.|Üçgen kolundaysa In × 0,58 alınır.|Yıldız-üçgen panoları.|Açma sonrası nedeni bulmadan reset yapılmaz.
Faz kaybı|Bir fazın kopmasıyla iki faz çalışma.|Akım artar, motor ısınır.|Faz koruma rölesi ile algılanır.|Sigorta atığı ve gevşek klemens.|Motor dönüyor olması sağlam olduğunu göstermez.
PTC termistör koruması|Sargı içi sıcaklık algılama.|Sıcaklık yükselince direnç artar, röle açar.|Motor klemensinden özel röleye bağlanır.|Sık kalkışlı ve VFD'li motorlar.|PTC uçlarına yüksek test gerilimi uygulanmaz.
Motor yalıtım kontrolü|Sargı–gövde yalıtım ölçümü.|Megger ile enerjisiz ölçülür.|Sonuç sıcaklık ve nem ile birlikte yorumlanır.|Uzun süre beklemiş motor devreye alma.|VFD ve elektronik ayrılmalıdır.
'''),
  ..._ek('trafo', 'Trafolar', 'OG Trafo Standart Pano', r'''
Trafo çalışma prensibi|Manyetik indüksiyonla gerilim dönüştürme.|Sargı oranı gerilim oranını belirler.|U1/U2 ≈ N1/N2.|Dağıtım ve izolasyon trafoları.|DC ile çalışmaz.
Bağlantı grubu Dyn11|OG üçgen, AG yıldız ve nötrlü.|11 rakamı 330 derece faz farkını gösterir.|Paralel çalışacak trafolarda grup uyumu aranır.|Dağıtım trafosu seçimi.|Uyumsuz grup paralelde büyük akım doğurur.
Trafo paralel çalışma|Yükü iki trafonun paylaşması.|Oran, grup, empedans ve güç uyumu gerekir.|Faz sırası ve gerilim farkı doğrulanır.|Yük artışı ve yedeklilik.|Kısa devre akımı yükselir.
Kademe değiştirici|Sargı oranını ayarlayan düzen.|Genelde OG tarafındadır.|AG gerilimi düşük veya yüksekse kademe değiştirilir.|Hat sonu gerilim şikâyetleri.|Boşta tip yalnızca enerjisizken değiştirilir.
Boşta ve yükte kayıplar|Demir ve bakır kayıpları.|Demir kaybı sürekli, bakır kaybı akımın karesiyle değişir.|Verim ve işletme maliyetine yansır.|Trafo seçimi.|Gereğinden büyük trafo boşta kaybı artırır.
Bucholz rölesi|Yağlı trafoda gaz ve yağ akışı koruması.|Depo ile genleşme kabı arasındadır.|Alarm ve açtırma kademeleri vardır.|Büyük yağlı trafolar.|Açma sonrası gaz incelenmeden enerji verilmez.
Silikajel|Trafoya giren havanın nemini tutar.|Renk değişimi doygunluğu gösterir.|Doyan jel değiştirilir veya kurutulur.|Periyodik bakım.|Tıkalı nefeslik basınç sorunu yaratır.
Trafo yağı testi|Yağın delinme dayanımı ve nem kontrolü.|Numune alınıp laboratuvarda ölçülür.|Sonuç eğilimi izlenir.|Bakım planlama.|Numune kirlenmesi sonucu yanıltır.
Kuru tip trafo|Reçine yalıtımlı, yağsız trafo.|Bina içinde yangın riski daha düşüktür.|Havalandırma ve sıcaklık sensörleri izlenir.|Hastane, AVM, yüksek yapı.|Toz birikimi soğutmayı azaltır.
'''),
  ..._ek('akim_trafolari', 'Akım Trafoları', 'Ölçü Trafo Hesaplama', r'''
CT oranı seçimi|Primer anma akımının belirlenmesi.|Beklenen yük akımına yakın üst standart seçilir.|Örneğin 190 A için 200/5.|Sayaç ve analizör panoları.|Çok büyük oran düşük yükte hata artırır.
CT sekonderi açık devre tehlikesi|Primer akım varken sekonder açılmaz.|Açık uçta tehlikeli yüksek gerilim oluşur.|Cihaz sökmeden önce sekonder kısa devre edilir.|Ampermetre ve sayaç değişimi.|Sekondere sigorta konmaz.
CT çarpanı|Sayaç değerinin gerçek tüketime çevrilmesi.|Akım oranı, varsa gerilim oranıyla çarpılır.|200/5 için çarpan 40'tır.|Fatura kontrolü.|Yanlış çarpan büyük fatura hatası yapar.
Ölçü ve koruma sargısı|Farklı doğruluk amaçlı çekirdekler.|Ölçü sargısı erken doyar, koruma sargısı yüksek akımda doğrudur.|Cihaz amacına göre sargı seçilir.|OG hücre röle ve sayaç devreleri.|Sargılar karıştırılmamalıdır.
CT yön (P1–P2, S1–S2)|Polarite doğruluğu.|Ters bağlantı ölçüm ve röle hatası yapar.|P1 kaynak tarafına, S uçları eşleştirilerek bağlanır.|Negatif güç gösteren analizör.|Düzeltme yapılırken sekonder açık bırakılmaz.
Sekonder kablo yükü|Uzun ikincil devrenin VA tüketimi.|Kayıp yaklaşık I² × R ile artar.|Cihaz ve kablo VA toplamı CT gücüyle karşılaştırılır.|Uzak pano ölçümü.|Uzun mesafede 1 A sekonder avantajlıdır.
'''),
  ..._ek('gerilim_trafolari', 'Gerilim Trafoları', 'Ölçü Trafo Hesaplama', r'''
Gerilim trafosu oranı|OG gerilimini ölçü seviyesine indirir.|Sekonder genelde 100 V veya 100/√3 V'tur.|Bağlantı şekline göre oran seçilir.|OG ölçü hücresi.|Sekonder kısa devre edilmez.
Faz–toprak gerilim trafosu|Tek kutuplu ölçü trafosu.|Üç adet kullanılarak faz-toprak gerilimleri ölçülür.|Açık üçgen sargı toprak arızasını gösterir.|İzole nötr şebekelerde izleme.|Ferrorezonans riski değerlendirilir.
VT sigorta koruması|Ölçü devresinin kısa devre koruması.|Primer ve sekonder tarafta uygun sigorta kullanılır.|Atık sigorta nedeni araştırılır.|Eksik faz gösteren sayaç.|Sigorta yerine tel kullanılmaz.
VT doğruluk sınıfı ve gücü|Ölçüm hatası ve yüklenebilirlik.|0,2 ve 0,5 ölçü, 3P ve 6P koruma sınıflarıdır.|Bağlı yük anma VA aralığında tutulur.|Faturalama ölçümü.|Aşırı yük hata sınıfını bozar.
'''),
  ..._ek('kompanzasyon', 'Kompanzasyon', 'Kompanzasyon Merkezi', r'''
Sabit kompanzasyon|Sürekli devrede kondansatör.|Trafo boşta reaktifi gibi sabit yükü karşılar.|Ayrı şalter ve deşarj direnciyle bağlanır.|Trafo AG çıkışı.|Aşırı seçim kapasitif duruma sokar.
Reaktif güç kontrol rölesi|Kademeleri otomatik yöneten cihaz.|Akım ve gerilimden cosφ hesaplar.|CT oranı, faz ve hedef ayarlanır.|Kompanzasyon panosu.|CT yanlış fazdaysa röle ters çalışır.
Kontaktörlü kademe|Kondansatör anahtarlama.|Ön dirençli özel kontaktör darbe akımını sınırlar.|Deşarj süresi beklenerek tekrar alınır.|Klasik panolar.|Normal kontaktör kontakları çabuk yıpranır.
SVC ve sürücülü reaktör|Hızlı reaktif dengeleme.|Tristörle reaktör akımı ayarlanır.|Kapasitif fazlalığı dengelemek için kullanılır.|Asansör, kaynak, kapasitif tesisler.|Harmonik etkisi incelenir.
Harmonik filtre reaktörü|Kondansatörü rezonanstan korur.|Seri reaktörle ayar frekansı düşürülür.|Yüzde değeri harmonik ölçümüne göre seçilir.|VFD yoğun tesisler.|Kondansatör gerilimi reaktör yüzünden yükselir.
Rezonans|Kapasite ile şebeke endüktansının uyumlanması.|Belirli harmonikte akım ve gerilim büyür.|Ölçüm ve hesapla rezonans noktası bulunur.|Sürekli patlayan kondansatör.|Filtresiz kademe eklemek durumu kötüleştirebilir.
Kondansatör arızaları|Şişme, kapasite kaybı, ısınma.|Aşırı gerilim, harmonik ve sıcaklıktan doğar.|Kademe akımı ölçülüp anma ile karşılaştırılır.|Periyodik bakım.|Ölçmeden önce deşarj edilir.
'''),
  ..._ek('olcum', 'Ölçüm ve Faturalama', 'Fatura Tahminleme', r'''
Multimetre kategorisi CAT|Ölçü aletinin aşırı gerilim dayanım sınıfı.|CAT II priz, CAT III pano, CAT IV besleme noktasıdır.|Ölçüm noktasına uygun alet ve prob seçilir.|Pano ölçümleri.|Yanlış kademe ark patlamasına yol açabilir.
Pens ampermetre|Devreyi kesmeden akım ölçer.|Tek iletkenin manyetik alanını okur.|Yalnızca bir damar çeneye alınır.|Faz yük ölçümü.|Faz ve nötr birlikte alınırsa sıfıra yakın okunur.
Enerji analizörü|Güç, enerji ve harmonik ölçümü.|Gerilim ve CT bağlantılarıyla çalışır.|Belirli süre kayıt alınır.|Kompanzasyon etüdü.|CT yönü ve oranı doğrulanır.
Termal kamera kontrolü|Sıcak noktaların görüntülenmesi.|Gevşek bağlantı ve aşırı yükü gösterir.|Yük altında ve benzer noktalar kıyaslanarak bakılır.|Pano bakımı.|Parlak yüzeyler yanıltıcı okuma verir.
Endeks ve çarpan|Sayaç okumasından tüketim.|İki endeks farkı çarpanla çarpılır.|Aktif ve reaktif ayrı izlenir.|Abone fatura kontrolü.|Haneler ve virgül doğru okunmalıdır.
Reaktif oran takibi|Reaktif/aktif enerji oranı.|Sınırı aşınca ek bedel doğabilir.|Aylık endeks veya günlük okuma ile izlenir.|Ticari ve sanayi aboneleri.|Güncel sınır oranı mevzuattan kontrol edilir.
Demant|Belirli periyottaki ortalama en yüksek güç.|Genelde 15 dakikalık ortalama izlenir.|Yük kaydırma ile tepe azaltılır.|Çift terimli tarife.|Güç aşımı bedeli sözleşmeye bağlıdır.
'''),
  ..._ek('topraklama', 'Topraklama', 'Topraklama', r'''
Koruma topraklaması|Gövdenin toprağa bağlanması.|Arızada dokunma gerilimini sınırlar ve korumayı çalıştırır.|PE iletkeni ile süreklilik sağlanır.|Pano, motor, gövdeler.|Boya ve gevşek bağlantı sürekliliği bozar.
İşletme topraklaması|Şebeke noktasının topraklanması.|Genelde trafo AG yıldız noktasıdır.|Ayrı ölçülür ve izlenir.|Dağıtım trafosu.|Kopması gerilim dengesizliğine yol açar.
Topraklama direnci ölçümü|Elektrodun toprağa geçiş direnci.|Üç uçlu veya kazıksız yöntemler kullanılır.|Yardımcı kazıklar yeterli uzaklığa çakılır.|Tesis kabulü ve periyodik kontrol.|Mevsim ve nem sonucu değiştirir.
Temel topraklama|Bina temeline gömülü elektrot.|Geniş temas yüzeyiyle düşük direnç sağlar.|Temel donatısına bağlanıp bağlantı filizi çıkarılır.|Yeni yapılar.|Beton dökülmeden önce kontrol edilir.
Dokunma ve adım gerilimi|Arızada insanın maruz kalabileceği gerilim.|El–ayak ve iki ayak arası potansiyel farkıdır.|Eşpotansiyel ve ağ topraklama ile azaltılır.|Trafo merkezi çevresi.|Kopuk iletken çevresinde küçük adımlarla uzaklaşılır.
Hata çevrim empedansı|Arıza akımının yolunun toplam empedansı.|Korumanın yeterli sürede açmasını belirler.|Ia × Zs ≤ U0 koşulu kontrol edilir.|TN sistem devreleri.|Uzun hatlarda koşul bozulabilir.
Paratoner topraklaması|Yıldırım akımının toprağa iletimi.|İndirme iletkeni ve elektrot sisteminden oluşur.|Kısa ve keskin dönüşsüz güzergâh seçilir.|Yüksek yapılar.|Diğer topraklamalarla eşpotansiyel düzeni projeye göre kurulur.
'''),
  ..._ek('ges', 'GES / Solar', 'GES araçları', r'''
Monokristal panel|Tek kristal silisyum hücreli panel.|Yaygın ve yüksek verimli teknolojidir.|Güç, Voc ve Isc etiketten alınır.|Çatı ve arazi sistemleri.|Cam kırığı ve mikro çatlak verimi düşürür.
Bypass diyotu|Gölgeli hücre grubunu atlatır.|Panel bağlantı kutusundadır.|Arızalı diyot güç kaybı ve ısınma yapar.|Kısmi gölge sorunları.|Diyot gölge kaybını tamamen önlemez.
Sıcaklık katsayısı|Panel değerlerinin sıcaklıkla değişimi.|Soğukta Voc yükselir, sıcakta güç düşer.|En düşük sıcaklıkta string gerilimi hesaplanır.|String tasarımı.|İnverter azami DC gerilimi aşılmamalıdır.
MC4 konnektör|PV DC bağlantı elemanı.|Kilitli ve dış ortama uygundur.|Aynı üreticinin eşi ve uygun pense kullanılır.|String kablolaması.|Yük altında ayrılmaz; DC ark sönmez.
DC ayırıcı|PV tarafını güvenle ayırır.|DC kesmeye uygun anahtardır.|İnverter girişine yakın konur.|Bakım ve acil durum.|AC anahtar DC'de kullanılmaz.
On-grid sistem|Şebekeye paralel çalışan GES.|Üretim tesiste tüketilir, fazlası şebekeye verilir.|Bağlantı izni ve çift yönlü ölçüm gerekir.|Çatı GES.|Şebeke kesilince inverter durmalıdır.
Off-grid sistem|Şebekeden bağımsız akülü sistem.|Panel, şarj kontrolü, akü ve inverterden oluşur.|Günlük tüketim ve özerklik günü hesaplanır.|Bağ evi, sulama, karavan.|Akü deşarj derinliği ömrü belirler.
MPPT ve PWM şarj kontrol|Akü şarj yöntemleri.|MPPT en yüksek güç noktasını izler, PWM daha basittir.|Panel gerilimi ve akü gerilimine göre seçilir.|Küçük off-grid sistemler.|Giriş gerilim sınırı aşılmamalıdır.
Performans oranı|Gerçek üretimin teorik üretime oranı.|Kayıpların toplu göstergesidir.|Işınım verisiyle aylık izlenir.|İşletme takibi.|Tek gün verisiyle yargıya varılmaz.
'''),
  ..._ek('pano', 'Pano ve Şalt', 'AG Pano Malzeme', r'''
Pano IP ve IK derecesi|Su-toz ve darbe dayanımı.|IP ortam korumasını, IK darbe dayanımını gösterir.|Montaj yerine göre seçilir.|Dış ortam dağıtım kutuları.|Sonradan açılan delikler dereceyi düşürür.
Pano iç ısısı|Cihaz kayıplarının yarattığı sıcaklık.|Yüksek sıcaklık cihaz kapasitesini düşürür.|Havalandırma, fan veya boşluk bırakılır.|Sürücülü panolar.|Filtre temizliği unutulmamalıdır.
Form ayrımı|Pano içinde bölmelendirme düzeni.|Bara, cihaz ve klemensler ayrılır.|Proje şartına göre form seçilir.|Ana dağıtım panoları.|Bölme kaldırılırsa güvenlik seviyesi düşer.
Klemens ve numaralama|Düzenli ve izlenebilir bağlantı.|Her iletken şemayla aynı numarayı taşır.|Güç ve kumanda ayrı düzenlenir.|Arıza arama süresini kısaltır.|Bir klemense uygunsuz çift iletken sıkılmaz.
Kumanda devresi|Kontaktör ve röleleri yöneten düşük güç devresi.|Start, stop, mühürleme ve kilitlemeden oluşur.|Ayrı koruma ve uygun gerilimle beslenir.|Motor panoları.|Acil stop mühürlemeyi mutlaka kesmelidir.
Elektriksel kilitleme|İki cihazın aynı anda kapanmasını önler.|Yardımcı kontaklarla karşılıklı engellenir.|Mekanik kilitle birlikte uygulanır.|Yıldız-üçgen ve ileri-geri.|Kontak yapışması test edilmelidir.
ATS transfer panosu|Şebeke ve jeneratör arasında geçiş.|Gerilim izlenip otomatik transfer yapılır.|Kilitleme ve gecikmeler ayarlanır.|Yedek güç.|İki kaynağın çakışması engellenmelidir.
'''),
  ..._ek('santiye', 'Şantiye ve İSG', 'Şantiye Araçları', r'''
Beş güvenlik kuralı|Gerilimsiz çalışmanın temel sırası.|Kes, tekrar verilmesini önle, gerilimsizliği doğrula, toprakla-kısa devre et, komşu gerilimli kısımları koru.|Sıra atlanmadan uygulanır.|Her bakım işinde.|Ölçmeden gerilimsiz kabul edilmez.
Kilitleme etiketleme (LOTO)|Enerjinin yanlışlıkla verilmesini önleme.|Kilit ve uyarı etiketi takılır.|Her çalışan kendi kilidini kullanır.|Pano ve makine bakımı.|Başkasının kilidi sökülmez.
Ark patlaması|Kısa devrede oluşan yoğun ısı ve basınç.|Ciddi yanık ve yaralanma riski taşır.|Enerjisiz çalışma ve uygun KKD ile azaltılır.|Ana pano müdahaleleri.|Açık pano önünde metal eşya ile çalışılmaz.
Yaklaşma mesafesi|Gerilimli kısma en az uzaklık.|Gerilim seviyesine göre mevzuatla belirlenir.|İş makinesi ve merdiven dahil hesaplanır.|Havai hat altında çalışma.|Gerilim bilinmiyorsa yaklaşılmaz.
Yalıtkan ekipman kontrolü|Eldiven, halı, ıstaka güvenliği.|Gerilim sınıfı ve test tarihi aranır.|Her kullanım öncesi gözle kontrol edilir.|OG manevra.|Delik veya çatlak ekipman kullanılmaz.
Elektrik çarpmasında ilk yardım|Önce kendi güvenliğin.|Kazazedeye dokunmadan enerji kesilir veya yalıtkanla ayrılır.|112 aranır, bilinç ve solunum değerlendirilir.|Tüm sahalar.|Belirtisiz görünse de sağlık kontrolü gerekir.
Yüksekte çalışma|Direk ve platformda düşme koruması.|Tam vücut kemeri ve uygun bağlantı noktası kullanılır.|Eğitim ve ekipman kontrolü şarttır.|Direk tırmanışı.|Çürük veya hasarlı direğe çıkılmaz.
Geçici şantiye panosu|İnşaat süresince güvenli besleme.|Kaçak akım korumalı, kilitli ve topraklı olmalıdır.|Kablolar ezilmeye karşı korunur.|İnşaat sahaları.|Test butonu düzenli denenir.
'''),
  ..._ek('aydinlatma', 'Aydınlatma', 'Aydınlatma Hesabı', r'''
Lümen ve lüks|Işık akısı ve aydınlık düzeyi.|Lüks, metrekareye düşen lümendir.|E = toplam lümen × verim katsayıları / alan.|Armatür sayısı tayini.|Watt ışık miktarını göstermez.
Etkinlik faktörü|Watt başına üretilen ışık, lm/W.|Armatür verimliliğini gösterir.|Eşit ışık için güç karşılaştırılır.|LED dönüşümü.|Armatür değeri ile çip değeri farklıdır.
Renk sıcaklığı|Işığın sıcak veya soğuk görünümü, K.|Yaklaşık 3000 K sıcak, 6500 K soğuk beyazdır.|Mekân kullanımına göre seçilir.|Ofis, konut, depo.|Aynı alanda karışık değer göz yorar.
Renksel geriverim (Ra)|Renklerin doğal görünme derecesi.|100'e yaklaştıkça doğruluk artar.|İş türüne göre alt sınır aranır.|Atölye, mağaza.|Kablo rengi ayırt edilen işlerde önemlidir.
Acil aydınlatma|Enerji kesilince kaçışı gösterir.|Akülü veya merkezi beslemelidir.|Kaçış yolu ve kapılara yerleştirilir.|Kamu ve iş yerleri.|Akü süresi periyodik test edilir.
LED sürücü ve darbe akımı|Sürücülerin ilk anda çektiği akım.|Çok armatürde sigortayı attırabilir.|Devre başına armatür sayısı üretici verisine göre sınırlanır.|Toplu açmada atan sigorta.|Büyük sigorta takmak çözüm değildir.
'''),
  ..._ek('jenerator', 'Jeneratör ve UPS', 'Jeneratör Seçimi', r'''
Jeneratör güç tanımları|Standby, prime ve sürekli güç.|Aynı makinenin kullanım rejimine göre farklı değerleridir.|Çalışma süresine göre doğru değer esas alınır.|Satın alma ve kiralama.|Standby güç sürekli yük için kullanılmaz.
Motor kalkışında jeneratör|Kalkış akımının gerilim çökmesine etkisi.|En büyük motor boyutlandırmayı belirleyebilir.|Yol verme yöntemiyle birlikte hesaplanır.|Pompa beslemeleri.|Yalnız kW toplamı yeterli değildir.
Jeneratör topraklaması|Alternatör yıldız noktası ve gövde düzeni.|Transfer şekline göre nötr düzeni belirlenir.|3 veya 4 kutuplu transfer projeye göre seçilir.|ATS tasarımı.|Çift nötr-toprak köprüsü kaçak akım korumasını bozar.
Geri besleme tehlikesi|Jeneratörün şebekeye enerji vermesi.|Hatta çalışan personel için ölümcül risktir.|Kilitli transfer şalteri kullanılır.|Evsel jeneratör bağlantısı.|Prize ters fişle besleme yapılmaz.
UPS tipleri|Kesintisiz güç kaynağı yapıları.|Offline, line-interactive ve online tipleri vardır.|Yük hassasiyetine göre seçilir.|Sunucu, tıbbi cihaz.|VA ile W değeri ayrı kontrol edilir.
Akü özerklik süresi|Yükü besleme süresi.|Akü enerjisi, verim ve deşarj sınırına bağlıdır.|Wh × verim / yük gücü ile yaklaşık bulunur.|UPS ve off-grid.|Yaşlanan akü süreyi ciddi kısaltır.
'''),
];
