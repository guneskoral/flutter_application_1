import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/kayit_model.dart';

class TansiyonKayitSayfasi extends StatefulWidget {
  const TansiyonKayitSayfasi({super.key});

  @override
  State<TansiyonKayitSayfasi> createState() => _TansiyonKayitSayfasiState();
}

class _TansiyonKayitSayfasiState extends State<TansiyonKayitSayfasi> {
  final TextEditingController _buyukController = TextEditingController();
  final TextEditingController _kucukController = TextEditingController();
  final TextEditingController _nabizController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Yeni Tansiyon Kaydı")),
      //  SingleChildScrollView ekledik ki klavye açılınca ekran sıkışmasın
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _buyukController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Büyük Tansiyon (Sistolik)",
                border: OutlineInputBorder(), // Daha belirgin giriş alanı
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _kucukController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Küçük Tansiyon (Diastolik)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _nabizController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nabız",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      // Butonu SafeArea ve Padding içine alarak navigasyon tuşlarından kurtarıyoruz
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 60, // Yaşlılar için basması kolay büyük buton
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent, // Tansiyon için kırmızı tonu
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (_buyukController.text.isNotEmpty &&
                    _kucukController.text.isNotEmpty) {
                  final yeniKayit = TansiyonKaydi(
                    buyuk: int.parse(_buyukController.text),
                    kucuk: int.parse(_kucukController.text),
                    nabiz: int.parse(_nabizController.text),
                    tarih: DateTime.now().toIso8601String(),
                  );

                  await DBService().tansiyonEkle(yeniKayit);

                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text(
                "TANSİYONU KAYDET",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
