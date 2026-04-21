import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/kayit_model.dart';
import 'package:flutter_application_1/services/db_service.dart';
import 'package:intl/intl.dart';

import 'gecmis_sayfasi.dart';
import 'seker_kayit_sayfasi.dart';
import 'tansiyon_kayit_sayfasi.dart';
import 'ayarlar_sayfasi.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  //Veritabanından gelecek verileri burada
  List<SekerKaydi> _sekerListesi = [];
  List<TansiyonKaydi> _tansiyonListesi = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriGetir(); //Sayfa açılır açılmaz verileri oku.
  }

  Future<void> _verileriGetir() async {
    final sekerler = await DBService().sekerleriGetir();
    final tansiyonlar = await DBService().tansiyonlariGetir();

    setState(() {
      _sekerListesi = sekerler;
      _tansiyonListesi = tansiyonlar;
      _yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    String sonTansiyon = _tansiyonListesi.isNotEmpty
        ? "${_tansiyonListesi.first.buyuk}/${_tansiyonListesi.first.kucuk}"
        : "--/--";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hasta Takip Sistemi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Ayarlar sayfasına git
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AyarlarSayfasi()),
              );
            },
          ),
        ],
      ),

      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          //Veri gelene kadar dönen çark.
          : SingleChildScrollView(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                children: [
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    color: Colors.blueGrey[50],
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const GecmisSayfasi(),
                          ),
                        );
                        _verileriGetir(); // Geri gelince ana sayfadaki rakamları tazele
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              color: Colors.blueGrey,
                              size: 25,
                            ),
                            SizedBox(width: 15),
                            Text(
                              "TÜM GEÇMİŞİ GÖRÜNTÜLE",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Şeker Özet Kartı
                  _buildSekerTabloKarti(),
                  const SizedBox(height: 10),

                  _buildCard(
                    "Tansiyon (Son Ölçüm)",
                    sonTansiyon,
                    Colors.blue.shade100,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation
          .centerFloat, // Butonu alt ortaya sabitler
      floatingActionButton: SizedBox(
        width:
            MediaQuery.of(context).size.width *
            0.8, // Ekranın %80'ini kaplayan dev bir alan
        height: 70, // Yaşlılar için basması çok kolay, kalın bir buton
        child: FloatingActionButton.extended(
          backgroundColor: Colors.teal,
          onPressed: () => _yeniKayitMenuAc(context),
          icon: const Icon(
            Icons.add_circle_outline,
            size: 30,
            color: Colors.white,
          ),
          label: const Text(
            "YENİ KAYIT EKLE",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // --- DOKTORUN İSTEDİĞİ YENİ ŞEKER KARTI FONKSİYONU ---
  Widget _buildSekerTabloKarti() {
    final bugun = DateFormat('yyyy-MM-dd').format(DateTime.now());
    // Sadece bugünün verilerini filtrele
    final bugunVerileri = _sekerListesi
        .where((k) => k.tarih.startsWith(bugun))
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Bugünkü Şeker Takibi",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Table(
            // DataTable yerine daha hafif olan Table kullandık
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade200),
            ),
            children: [
              const TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      "Öğün",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      "Aç",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      "Tok",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              _buildTableRow("Kahvaltı", bugunVerileri),
              _buildTableRow("Öğle", bugunVerileri),
              _buildTableRow("Akşam", bugunVerileri),
              _buildTableRow("Gece", bugunVerileri),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _buildTableRow(String ogun, List<SekerKaydi> veriler) {
    // Listeden o öğüne ait Açlık ve Tokluk değerlerini buluyoruz
    String solHucre = "--"; // Açlık veya 22:00
    String sagHucre = "--"; // Tokluk veya 03:00

    for (var k in veriler) {
      if (k.ogun == ogun) {
        if (ogun == "Gece") {
          if (k.tip == "22:00") solHucre = k.deger.toStringAsFixed(0);
          if (k.tip == "03:00") sagHucre = k.deger.toStringAsFixed(0);
        } else {
          if (k.tip == "Açlık") solHucre = k.deger.toStringAsFixed(0);
          if (k.tip == "Tokluk") sagHucre = k.deger.toStringAsFixed(0);
        }
      }
    }

    return TableRow(
      children: [
        // Öğün Adı (Daha büyük ve belirgin)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            ogun,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
        // Sol Değer (Açlık / 22:00)
        _hucreTasarimi(solHucre, 140),
        // Sağ Değer (Tokluk / 03:00)
        _hucreTasarimi(sagHucre, 180),
      ],
    );
  }

  // Yaşlılar için okumayı kolaylaştıran hücre tasarımı
  Widget _hucreTasarimi(String deger, double limit) {
    bool yuksek = deger != "--" && double.parse(deger) > limit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        deger,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18, // Daha büyük rakamlar
          fontWeight: FontWeight.bold,
          color: yuksek ? Colors.red : Colors.black87,
        ),
      ),
    );
  }

  // "+" Butonuna basınca açılan menü (GÜNCELLENMİŞ HALİ)
  void _yeniKayitMenuAc(BuildContext context) {
    showModalBottomSheet(
      context: context,
      // SafeArea içine alarak alt tuşların altında kalmasını engelliyoruz
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.water_drop, color: Colors.green),
                title: const Text('Şeker Ölçümü Ekle'),
                onTap: () async {
                  Navigator.pop(context); //Menüyü kapat.
                  // 1. sayfaya git ve kapanmasını bekle (await)
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SekerKayitSayfasi(),
                    ),
                  );
                  //2. sayfa kapandıktan sonra verileri tekrar çek!
                  _verileriGetir();
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: const Text('Tansiyon Ölçümü Ekle'),
                onTap: () async {
                  Navigator.pop(context); // Menüyü kapat
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TansiyonKayitSayfasi(),
                    ),
                  );
                  _verileriGetir(); //Geri dönükdüğünde veritabanından güncel verileri çek.
                },
              ),
              // En alta küçük bir boşluk ekleyerek iyice garantiye alıyoruz
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(String title, String value, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24), //Daha yumuşak köşeler.
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10), //Hafif aşağı doğru gölge.
          ),
        ],
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              Icon(Icons.trending_up, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }
}
