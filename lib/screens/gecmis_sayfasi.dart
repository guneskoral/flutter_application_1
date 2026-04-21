import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/seker_kayit_sayfasi.dart';
import 'package:intl/intl.dart';
import '../models/kayit_model.dart';
import '../services/db_service.dart';

class GecmisSayfasi extends StatefulWidget {
  const GecmisSayfasi({super.key});

  @override
  State<GecmisSayfasi> createState() => _GecmisSayfasiState();
}

class _GecmisSayfasiState extends State<GecmisSayfasi> {
  @override
  Widget build(BuildContext context) {
    // DefaultTabController: Sekmeli yapıyı yöneten ana widget
    return DefaultTabController(
      length: 2, // 2 Sekme olacak
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Sağlık Geçmişi"),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.bloodtype), text: "Şeker"),
              Tab(icon: Icon(Icons.favorite), text: "Tansiyon"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _sekerListesiBolumu(), // 1. Sekme İçeriği
            _tansiyonListesiBolumu(), // 2. Sekme İçeriği
          ],
        ),
      ),
    );
  }

  void _silmeOnayi(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kaydı Sil?"),
        content: const Text("Bu ölçümü silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İPTAL"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DBService().sekerSil(id);
              if (context.mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("SİL", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _tansiyonSilmeOnayi(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kaydı Sil?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İPTAL"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DBService().tansiyonSil(id);
              if (context.mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("SİL"),
          ),
        ],
      ),
    );
  }

  Widget _sekerListesiBolumu() {
    return FutureBuilder<List<SekerKaydi>>(
      future: DBService().sekerleriGetir(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Henüz hiç kayıt bulunamadı."));
        }

        Map<String, List<SekerKaydi>> gruplanmisVeriler = {};
        for (var kayit in snapshot.data!) {
          String gun = kayit.tarih.split(' ')[0];
          if (gruplanmisVeriler[gun] == null) {
            gruplanmisVeriler[gun] = [];
          }
          gruplanmisVeriler[gun]!.add(kayit);
        }

        var tarihler = gruplanmisVeriler.keys.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: tarihler.length,
          itemBuilder: (context, index) {
            String tarih = tarihler[index];
            List<SekerKaydi> oGununKayitlari = gruplanmisVeriler[tarih]!;
            return _gunlukCizelgeKarti(tarih, oGununKayitlari);
          },
        );
      },
    );
  }

  Widget _gunlukCizelgeKarti(String tarih, List<SekerKaydi> kayitlar) {
    DateTime dt = DateTime.parse(tarih);
    String formatliTarih = DateFormat('d MMMM EEEE', 'tr_TR').format(dt);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                formatliTarih,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2), // Öğün ismi için biraz daha geniş
                1: FlexColumnWidth(3), // Değerler için
                2: FlexColumnWidth(1), // Düzenle/Sil butonları için
              },
              border: TableBorder.symmetric(
                inside: BorderSide(color: Colors.grey.shade200),
              ),
              children: [
                const TableRow(
                  children: [
                    _TabloBaslik("Öğün"),
                    _TabloBaslik("Açlık / Tokluk"),
                    _TabloBaslik("İşlem"),
                  ],
                ),
                _buildTableRow("Kahvaltı", kayitlar, tarih),
                _buildTableRow("Öğle", kayitlar, tarih),
                _buildTableRow("Akşam", kayitlar, tarih),
                _buildTableRow("Gece", kayitlar, tarih),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- TANSİYON BÖLÜMÜ (Yeni eklediğimiz liste) ---
  Widget _tansiyonListesiBolumu() {
    return FutureBuilder<List<TansiyonKaydi>>(
      future: DBService().tansiyonlariGetir(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Tansiyon kaydı bulunamadı."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final t = snapshot.data![index];
            return Card(
              elevation: 2,
              child: ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(
                  "${t.buyuk.toInt()} / ${t.kucuk.toInt()} mmHg",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: Text("Nabız: ${t.nabiz.toInt()} | ${t.tarih}"),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _tansiyonSilmeOnayi(t.id!),
                ),
              ),
            );
          },
        );
      },
    );
  }

  TableRow _buildTableRow(String ogun, List<SekerKaydi> veriler, String tarih) {
    //Bu öğüne ait olan tüm kayıtları buluyoruz (Açlık ve Tokluk ayrı olabilir)
    SekerKaydi? solKayit;
    SekerKaydi? sagKayit;

    for (var k in veriler) {
      if (k.ogun == ogun) {
        if (ogun == "Gece") {
          if (k.tip == "22:00") solKayit = k;
          if (k.tip == "03:00") sagKayit = k;
        } else {
          if (k.tip == "Açlık") solKayit = k;
          if (k.tip == "Tokluk") sagKayit = k;
        }
      }
    }

    return TableRow(
      children: [
        // 1. Hücre: Öğün Adı
        TableCell(
          verticalAlignment:
              TableCellVerticalAlignment.middle, // Hizalamayı buraya aldık
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              ogun,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ),

        // 2. Hücre: Değerler (Açlık / Tokluk)
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.middle,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _hucreVerisi(solKayit?.deger.toStringAsFixed(0) ?? "--", 140),
              const Text(" / "),
              _hucreVerisi(sagKayit?.deger.toStringAsFixed(0) ?? "--", 180),
            ],
          ),
        ),

        // 3. Hücre: İşlem Menüsü
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.middle,
          child: (solKayit != null || sagKayit != null)
              ? PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) async {
                    // Burada son girilen veya mevcut olan kaydı seçiyoruz.
                    final secili = sagKayit ?? solKayit;
                    if (value == 'duzenle') {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SekerKayitSayfasi(guncellenecekKayit: secili),
                        ),
                      );
                      if (mounted) setState(() {});
                    } else if (value == 'sil') {
                      _silmeOnayi(secili!.id!);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'duzenle',
                      child: Text("Düzenle"),
                    ),
                    const PopupMenuItem(
                      value: 'sil',
                      child: Text("Sil", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                )
              //Kayıt yoksa ekle butonu koyar.
              : IconButton(
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.green,
                    size: 25,
                  ),
                  onPressed: () async {
                    //Tıkladığında kayıt sayfasına gider ama bu sefer Yeni Kayıt olarak
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SekerKayitSayfasi(
                          //Bulunan satırın tarihini ve öğün adını gönderiyoruz
                          varsayilanTarih: DateTime.parse(tarih),
                          varsayilanOgun: ogun,
                        ),
                      ),
                    );
                    if (mounted) setState(() {}); //Geri gelince tabloyu yenile
                  },
                ),
        ),
      ],
    );
  }

  Widget _hucreVerisi(String deger, double limit) {
    bool yuksek = deger != "--" && double.parse(deger) > limit;
    return Text(
      deger,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: yuksek ? Colors.red : Colors.black87,
      ),
    );
  }
}

class _TabloBaslik extends StatelessWidget {
  final String metin;
  const _TabloBaslik(this.metin);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        metin,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
    );
  }
}
