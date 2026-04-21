import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/db_service.dart';
import '../models/kayit_model.dart';

class SekerKayitSayfasi extends StatefulWidget {
  final SekerKaydi? guncellenecekKayit;
  //Dışardan tarih ve öğün gönderilirse bunları kabul eder.
  final DateTime? varsayilanTarih;
  final String? varsayilanOgun;

  const SekerKayitSayfasi({
    super.key,
    this.guncellenecekKayit,
    this.varsayilanTarih,
    this.varsayilanOgun,
  });

  @override
  State<SekerKayitSayfasi> createState() => _SekerKayitSayfasiState();
}

class _SekerKayitSayfasiState extends State<SekerKayitSayfasi> {
  final TextEditingController _controller = TextEditingController();

  String seciliOgun = "Kahvaltı";
  String seciliTip = "Açlık";
  DateTime seciliTarih = DateTime.now();

  @override
  void initState() {
    super.initState();
    //Eğer sayfa düzenleme için açıldıysa, eski verileri kutucuklara doldur.
    //Yada hızlı ekleme menüsünden (+ butonundan) geldiyse onun verisi
    //Hiçbiri yoksa ve yeni kayıtsa varsayılan olarak (Bugün/Kahvaltı) seçili olur.

    if (widget.guncellenecekKayit != null) {
      _controller.text = widget.guncellenecekKayit!.deger.toStringAsFixed(0);
      seciliOgun = widget.guncellenecekKayit!.ogun;
      seciliTip = widget.guncellenecekKayit!.tip;
      seciliTarih = DateTime.parse(widget.guncellenecekKayit!.tarih);
    } else {
      if (widget.varsayilanOgun != null) {
        seciliOgun = widget.varsayilanOgun!;
      }
      if (widget.varsayilanTarih != null) {
        seciliTarih = widget.varsayilanTarih!;
      }
    }
  }

  Future<void> _tarihSec(BuildContext context) async {
    //Eğer düzenle/ekle kısmından gelinmişse takvimi göstermez.
    if (widget.varsayilanTarih != null) return;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: seciliTarih,
      firstDate: DateTime(2026), //2026'dan öncesi için kayıt ekleyemez..
      lastDate: DateTime.now(), //Gelecek için kayıt girmesini engeller.
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null && picked != seciliTarih) {
      setState(() {
        seciliTarih = picked;
      });
    }
  }

  // Yardımcı buton widget'ı
  Widget _tipButon(String label) {
    bool secili = seciliTip == label;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: secili ? Colors.green : Colors.grey.shade200,
        foregroundColor: secili ? Colors.white : Colors.black,
        minimumSize: const Size(120, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () => setState(() => seciliTip = label),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String formatliTarih = DateFormat(
      'dd MMMM yyyy',
      'tr_TR',
    ).format(seciliTarih);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.guncellenecekKayit != null
              ? "Kaydı Düzenle"
              : "Şeker Kaydı Ekle",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // TARİH ALANI (Kilitli olup olmadığını görsel olarak belli ediyoruz)
            ListTile(
              leading: Icon(
                Icons.calendar_today,
                color: widget.varsayilanTarih != null
                    ? Colors.grey
                    : Colors.green,
              ),
              title: const Text("Ölçüm Tarihi"),
              subtitle: Text(
                formatliTarih,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              // ANALİZ: Eğer tarih kilitliyse (varsayilanTarih varsa) "Düzenle" ikonu yerine "Kilit" ikonu göster
              trailing: Icon(
                widget.varsayilanTarih != null
                    ? Icons.lock_outline
                    : Icons.edit,
                size: 18,
              ),
              onTap: () => _tarihSec(context),
            ),
            const Divider(),

            const SizedBox(height: 25),

            // Şeker Değeri Girişi
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true, //Sayfa açılınca klavye hemen açılsın
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: "Şeker Değeri",
                hintText: "mg/dL",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 25),

            // Öğün Seçimi (Yaşlılar için büyük butonlar)
            const Text(
              "Hangi Öğün?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            // Öğün Seçimi (Wrap kısmı)
            AbsorbPointer(
              absorbing:
                  widget.varsayilanOgun !=
                  null, // Eğer dışarıdan öğün gelmişse dokunmayı engelle
              child: Opacity(
                opacity: widget.varsayilanOgun != null
                    ? 0.6
                    : 1.0, // Kapalı olduğunu belli et
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: ["Kahvaltı", "Öğle", "Akşam", "Gece"].map((
                    String ogun,
                  ) {
                    return ChoiceChip(
                      label: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(ogun, style: const TextStyle(fontSize: 16)),
                      ),
                      selected: seciliOgun == ogun,
                      onSelected: (bool selected) {
                        setState(() {
                          seciliOgun = ogun;
                          // Gece seçilirse tipi otomatik 22:00 yap, değilse Açlık yap
                          seciliTip = (ogun == "Gece") ? "22:00" : "Açlık";
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Durum Seçimi (Aç/Tok veya 22:00/03:00)
            const Text(
              "Ölçüm Zamanı Detayı",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: seciliOgun == "Gece"
                  ? [
                      _tipButon("22:00"),
                      const SizedBox(width: 20),
                      _tipButon("03:00"),
                    ]
                  : [
                      _tipButon("Açlık"),
                      const SizedBox(width: 20),
                      _tipButon("Tokluk"),
                    ],
            ),
            const SizedBox(height: 40),

            // Kaydet Butonu
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () async {
                  //Değer boş mu?
                  if (_controller.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Lütfen şeker değerini giriniz!"),
                      ),
                    );
                    return; //fonksiyondan çıkar ama aşağı devam etmez
                  }

                  try {
                    //Kaydı oluştururken null güvenliği oluşturur.
                    final yeniKayit = SekerKaydi(
                      id: widget
                          .guncellenecekKayit
                          ?.id, //Varsa eski ID'yi korur.
                      deger: double.tryParse(_controller.text) ?? 0.0,
                      ogun: seciliOgun,
                      tip: seciliTip,
                      tarih: DateFormat('yyyy-MM-dd HH:mm').format(seciliTarih),
                    );
                    if (widget.guncellenecekKayit == null) {
                      await DBService().sekerEkle(yeniKayit); //Yeni ise ekle
                    } else {
                      await DBService().sekerGuncelle(
                        yeniKayit,
                      ); //Eski ise güncelle.
                    }
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    //Eğer hala hata olursa, bu mesaj ekranda hatayı açıkça söyler
                    debugPrint("KAYDETME HATASI: $e");
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Kaydedilemedi: $e")),
                    );
                  }

                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text(
                  "KAYDI TAMAMLA",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
