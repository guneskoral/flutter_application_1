import 'package:flutter/material.dart';

class AyarlarSayfasi extends StatefulWidget {
  const AyarlarSayfasi({super.key});

  @override
  State<AyarlarSayfasi> createState() => _AyarlarSayfasiState();
}

class _AyarlarSayfasiState extends State<AyarlarSayfasi> {
  final TextEditingController _adController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil ve Ayarlar")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Kullanıcı Bilgileri",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _adController,
            decoration: const InputDecoration(
              labelText: "Adınız Soyadınız",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () async {
              debugPrint("Kaydedilecek isim: ${_adController.text}");

              //Klavyeyi kapatır
              FocusScope.of(context).unfocus();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Ayarlar Kaydedildi!")),
              );
            },
            child: const Text("AYARLARI KAYDET"),
          ),
          const Divider(height: 50),
          TextButton(
            onPressed: () => _tumVerileriSil(context),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("TÜM VERİLERİ SIFIRLA"),
          ),
        ],
      ),
    );
  }

  void _tumVerileriSil(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tüm Veriler Silinsin mi?"),
        content: const Text(
          "Bu işlem geri alınamaz. Tüm şeker ve tansiyon kayıtlarınız kalıcı olarak silinecektir.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("VAZGEÇ"),
          ),
          ElevatedButton(
            onPressed: () async {
              // await DBService().tumVerileriTemizle();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Tüm veriler temizlendi.")),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("EVET, HER ŞEYİ SİL"),
          ),
        ],
      ),
    );
  }
}
