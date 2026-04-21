class SekerKaydi {
  final int? id; // Veritabanı için gerekli
  final double deger;
  final String tarih; // SQLite için String veya ISO8601 formatı iyidir
  final String ogun; //kahvaltı, öğle, akşam, gece
  final String tip; //Açlık, tokluk, yatma, 03:00

  SekerKaydi({
    this.id,
    required this.deger,
    required this.tarih,
    required this.ogun,
    required this.tip,
  });

  // Veritabanına kaydederken Map'e çeviririz
  Map<String, dynamic> toMap() {
    return {'id': id, 'deger': deger, 'tarih': tarih, 'ogun': ogun, 'tip': tip};
  }
}

class TansiyonKaydi {
  final int? id;
  final int buyuk;
  final int kucuk;
  final int nabiz;
  final String tarih;

  TansiyonKaydi({
    this.id,
    required this.buyuk,
    required this.kucuk,
    required this.nabiz,
    required this.tarih,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'buyuk': buyuk,
      'kucuk': kucuk,
      'nabiz': nabiz,
      'tarih': tarih,
    };
  }
}
