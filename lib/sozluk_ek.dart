part of 'main.dart';

// Sözlük genişletmesi. Satır biçimi: terim|açılım|tanım|sahada
const String _sozlukEkVeri = r'''
A|Amper|Akım birimi.|Sigorta ve kablo seçimi
V|Volt|Gerilim birimi.|Ölçüm ve etiket
W|Watt|Aktif güç birimi.|Yük hesabı
VA|Volt-amper|Görünür güç birimi.|Trafo, UPS
var|Reaktif volt-amper|Reaktif güç birimi.|Kompanzasyon
kWh|Kilovatsaat|Enerji birimi.|Sayaç ve fatura
Ω|Ohm|Direnç birimi.|Topraklama, süreklilik
Hz|Hertz|Frekans birimi.|Şebeke 50 Hz
In|Anma akımı|Cihazın tasarlandığı akım.|Etiket okuma
Ib|Tasarım akımı|Devrenin beklenen yük akımı.|Kablo ve koruma koordinasyonu
Iz|Taşıma kapasitesi|İletkenin sürekli taşıyabildiği akım.|Ib ≤ In ≤ Iz kontrolü
Icu|Azami kesme kapasitesi|Kesicinin kesebildiği en büyük akım.|Pano kısa devre uygunluğu
Ics|Servis kesme kapasitesi|Kesme sonrası hizmete devam edilebilen değer.|Kesici seçimi
Icw|Kısa süre dayanım akımı|Belirli sürede dayanılan akım.|Bara ve ana kesici
Ik|Kısa devre akımı|Arıza anındaki akım.|Kesme kapasitesi seçimi
Uk|Kısa devre gerilimi|Trafonun yüzde empedans değeri.|Kısa devre ve paralel çalışma
U0|Faz-toprak gerilimi|Faz ile toprak arasındaki anma gerilimi.|Çevrim empedansı
Un|Anma gerilimi|Cihaz veya şebekenin nominal gerilimi.|Etiket
THD|Toplam harmonik bozulma|Dalga bozulmasının yüzdesi.|Analizör ölçümü
PF|Güç faktörü|Aktif gücün görünür güce oranı.|Verimlilik
AG|Alçak gerilim|1000 V AC'ye kadar olan seviye.|Dağıtım ve tesisat
OG|Orta gerilim|1 kV üstü dağıtım seviyesi.|Trafo merkezi
YG|Yüksek gerilim|İletim seviyesindeki gerilimler.|Enerji nakil hattı
ADP|Ana dağıtım panosu|Tesisin giriş panosu.|Pano projesi
TDP|Tali dağıtım panosu|Alt yükleri besleyen pano.|Kat ve bölüm beslemesi
MCB|Minyatür devre kesici|Otomatik sigorta.|Son devreler
MCCB|Kompakt kesici|Kalıplanmış gövdeli şalter.|Pano girişi
ACB|Açık tip devre kesici|Büyük akımlı ana kesici.|Ana dağıtım
RCCB|Kaçak akım anahtarı|Aşırı akım koruması olmayan RCD.|MCB ile birlikte
RCBO|Aşırı akımlı RCD|Kaçak ve aşırı akımı birlikte korur.|Tek devre koruması
SPD|Parafudr|Darbe gerilimi koruyucu.|Pano girişi
AFDD|Ark hatası algılama cihazı|Tehlikeli arkı algılayıp keser.|Yangın riski yüksek devreler
TMŞ|Termik manyetik şalter|Termik ve manyetik açmalı şalter.|Pano koruması
NH|Bıçaklı güç sigortası|Yüksek kesme kapasiteli sigorta.|Dağıtım panosu
SF6|Kükürt hekzaflorür|Yalıtım ve ark söndürme gazı.|OG hücre
RMU|Halka tipi OG hücre|Kompakt ring dağıtım ünitesi.|Kentsel şebeke
CT|Akım trafosu|Akımı ölçü seviyesine indirir.|Sayaç ve röle
VT|Gerilim trafosu|Gerilimi ölçü seviyesine indirir.|OG ölçü
ONAN|Yağ doğal hava doğal|Trafo soğutma tipi.|Trafo etiketi
ONAF|Yağ doğal hava zorlamalı|Fanlı trafo soğutması.|Yük artırımı
Dyn11|Bağlantı grubu|Üçgen primer, nötrlü yıldız sekonder.|Dağıtım trafosu
DOL|Direkt yol verme|Motorun doğrudan şebekeye bağlanması.|Küçük motorlar
VFD|Frekans konvertörü|Frekansla hız kontrolü.|Pompa ve fan
IE|Verim sınıfı|Motor enerji verim derecesi.|Motor seçimi
IP|Giriş koruması|Toz ve su koruma derecesi.|Ekipman seçimi
IK|Darbe dayanımı|Mekanik darbe koruma derecesi.|Dış ortam panosu
PTC|Pozitif katsayılı termistör|Sıcaklıkla direnci artan algılayıcı.|Motor koruması
NO|Normalde açık|Enerjisizken açık kontak.|Kumanda devresi
NC|Normalde kapalı|Enerjisizken kapalı kontak.|Stop ve acil stop
ATS|Otomatik transfer anahtarı|Kaynaklar arası geçiş.|Jeneratör panosu
UPS|Kesintisiz güç kaynağı|Aküden kesintisiz besleme.|Hassas yükler
GES|Güneş enerjisi santrali|PV ile elektrik üretimi.|Çatı ve arazi
PV|Fotovoltaik|Işıktan elektrik üretimi.|Panel
Wp|Watt-peak|Panelin standart test gücü.|Panel etiketi
STC|Standart test koşulları|1000 W/m², 25 °C ölçüm koşulu.|Panel verisi
NOCT|Nominal çalışma hücre sıcaklığı|Gerçekçi çalışma koşulu göstergesi.|Üretim tahmini
BMS|Akü yönetim sistemi|Hücreleri izler ve korur.|Lityum akü
DoD|Deşarj derinliği|Kullanılan akü kapasitesi oranı.|Akü ömrü
SoC|Şarj durumu|Akünün doluluk yüzdesi.|Akü izleme
LFP|Lityum demir fosfat|Uzun ömürlü akü kimyası.|Depolama
XLPE|Çapraz bağlı polietilen|Kablo yalıtım malzemesi.|AG/OG kablo
LSZH|Az dumanlı halojensiz|Yangında güvenli kılıf.|Kamu yapıları
PEN|Birleşik koruma ve nötr|PE ile nötrün tek iletkeni.|TN-C şebeke
TN-S|Ayrı PE ve nötr|Koruma ve nötr ayrıdır.|Bina tesisatı
TT|Ayrı tesis topraklaması|Tesis gövdeleri bağımsız topraklanır.|AG dağıtım aboneleri
IT|Yalıtılmış nötr sistemi|Kaynak topraktan yalıtıktır.|Kesintisizlik gereken tesisler
KKD|Kişisel koruyucu donanım|Baret, eldiven, siperlik.|Her saha işi
LOTO|Kilitle-etiketle|Enerji verilmesini engelleme yöntemi.|Bakım
TEDAŞ|Türkiye Elektrik Dağıtım A.Ş.|Dağıtım şartname ve tip projeleriyle anılır.|Malzeme onayı
EPDK|Enerji Piyasası Düzenleme Kurumu|Piyasa mevzuatını düzenler.|Tarife ve bağlantı
OSOS|Otomatik sayaç okuma sistemi|Sayaç verisini uzaktan toplar.|Endeks takibi
SCADA|Uzaktan izleme ve kontrol|Şebekeyi merkezden izler.|Dağıtım işletmesi
kA|Kiloamper|Bin amper.|Kesme kapasitesi
kVA|Kilovolt-amper|Görünür güç birimi.|Trafo ve jeneratör
kVAr|Kilovar|Reaktif güç birimi.|Kondansatör etiketi
MVA|Megavolt-amper|Büyük görünür güç birimi.|Güç trafosu
cosφ|Güç katsayısı|Gerilim ile akım arasındaki açının kosinüsü.|Motor ve kompanzasyon
η|Verim|Çıkış gücünün giriş gücüne oranı.|Motor etiketi
Zs|Hata çevrim empedansı|Arıza yolunun toplam empedansı.|Koruma kontrolü
Ia|Açma akımı|Korumayı öngörülen sürede açtıran akım.|Topraklama hesabı
Ra|Topraklama direnci|Elektrot ve koruma iletkeni direnci.|TT sistem
IΔn|Anma kaçak akımı|RCD'nin anma açma değeri.|30 mA ve 300 mA seçimi
Voc|Açık devre gerilimi|Yüksüz panel gerilimi.|String tasarımı
Isc|Kısa devre akımı (panel)|Panelin kısa devre akımı.|DC koruma seçimi
Vmp|Azami güç gerilimi|En yüksek güçteki panel gerilimi.|MPPT aralığı
Imp|Azami güç akımı|En yüksek güçteki panel akımı.|String akımı
NYM|Kılıflı tesisat kablosu|PVC yalıtımlı sabit tesisat kablosu.|Bina içi tesisat
NYA|Tek damarlı PVC iletken|Boru içinde kullanılan iletken.|İç tesisat
NYY|PVC yalıtımlı bakır güç kablosu|Yeraltı ve kanalda kullanılan çok damarlı kablo.|AG besleme hattı
NAYY|PVC yalıtımlı alüminyum güç kablosu|Bakıra göre hafif ve ekonomik kablo.|AG dağıtım hattı
MPPT|Azami güç noktası izleyici|İnverterin paneli en verimli noktada çalıştırması.|GES inverteri
AVR|Otomatik gerilim regülatörü|Jeneratör çıkış gerilimini sabit tutar.|Jeneratör
SPD Tip 2|Pano seviyesi parafudr|Dağıtım panosunda kullanılan darbe koruyucu.|Pano girişi
Megger|Yalıtım direnci ölçer|Yüksek DC gerilimle yalıtımı test eden alet.|Kablo ve motor testi
THDi|Akım harmonik bozulması|Akım dalgasındaki harmonik yüzdesi.|Analizör ölçümü
PE barası|Koruma iletkeni barası|Pano içi tüm PE iletkenlerinin toplandığı bara.|Pano topraklaması
Nötr barası|Nötr iletkenlerin toplandığı bara|PE barasından ayrı ve yalıtımlı tutulur.|Pano düzeni
Kademe|Trafo sargı ayarı|Çıkış gerilimini ayarlamak için seçilen sargı konumu.|OG trafo
''';

final List<EsaTeknikSozlukMaddesi> esaSozlukTumu = () {
  final liste = <EsaTeknikSozlukMaddesi>[...esaTeknikSozluk];
  final var_ = {for (final m in esaTeknikSozluk) m.terim.toLowerCase()};
  for (final satir in _sozlukEkVeri.trim().split('\n')) {
    final p = satir.split('|');
    if (p.length != 4 || !var_.add(p[0].toLowerCase())) continue;
    liste.add(EsaTeknikSozlukMaddesi(
        terim: p[0], acilim: p[1], tanim: p[2], saha: p[3], ilgili: 'Saha başvurusu'));
  }
  return liste;
}();
