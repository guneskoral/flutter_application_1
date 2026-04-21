import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/kayit_model.dart';
import 'package:flutter/foundation.dart';

class DBService {
  // Singleton yapısı tek bir isimde (_instance) sabitlendi
  static final DBService _instance = DBService._internal();
  static Database? _database;

  factory DBService() => _instance;
  DBService._internal();

  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'saglik_takip.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        //Tablo isimlerini 'sekerler' ve 'tansiyonlar' olarak sabitlendi..
        await db.execute('''
          CREATE TABLE sekerler(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            deger REAL,
            ogun TEXT,
            tip TEXT,
            tarih TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE tansiyonlar(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            buyuk INTEGER,
            kucuk INTEGER,
            nabiz INTEGER,
            tarih TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE ayarlar (
            id INTEGER PRIMARY KEY DEFAULT 0,
            kullaniciAd TEXT,
            hedefSekerUst REAL DEFAULT 140.0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.execute("ALTER TABLE sekerler ADD COLUMN ogun TEXT");
            await db.execute("ALTER TABLE sekerler ADD COLUMN tip TEXT");
          } catch (e) {
            debugPrint("Sütun hatası (Muhtemelen zaten var): $e");
          }
        }
      },
    );
  }

  // --- ŞEKER İŞLEMLERİ ---

  Future<int> sekerEkle(SekerKaydi kayit) async {
    final dbClient = await db;
    return await dbClient.insert('sekerler', kayit.toMap());
  }

  Future<List<SekerKaydi>> sekerleriGetir() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'sekerler',
      orderBy: "tarih DESC",
    );

    return List.generate(maps.length, (i) {
      return SekerKaydi(
        id: maps[i]['id'],
        deger: maps[i]['deger'],
        ogun: maps[i]['ogun'] ?? "Belirsiz",
        tip: maps[i]['tip'] ?? "Belirsiz",
        tarih: maps[i]['tarih'],
      );
    });
  }

  Future<void> sekerSil(int id) async {
    final dbClient = await db;
    await dbClient.delete('sekerler', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> sekerGuncelle(SekerKaydi kayit) async {
    final dbClient = await db;
    await dbClient.update(
      'sekerler',
      kayit.toMap(),
      where: 'id = ?',
      whereArgs: [kayit.id],
    );
  }

  // --- TANSİYON İŞLEMLERİ ---

  Future<int> tansiyonEkle(TansiyonKaydi kayit) async {
    final dbClient = await db;
    return await dbClient.insert('tansiyonlar', kayit.toMap());
  }

  Future<List<TansiyonKaydi>> tansiyonlariGetir() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'tansiyonlar',
      orderBy: "tarih DESC",
    );

    return List.generate(maps.length, (i) {
      return TansiyonKaydi(
        id: maps[i]['id'],
        buyuk: maps[i]['buyuk'],
        kucuk: maps[i]['kucuk'],
        nabiz: maps[i]['nabiz'],
        tarih: maps[i]['tarih'],
      );
    });
  }

  Future<void> tansiyonSil(int id) async {
    final dbClient = await db;
    await dbClient.delete('tansiyonlar', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> tansiyonGuncelle(TansiyonKaydi kayit) async {
    final dbClient = await db;
    await dbClient.update(
      'tansiyonlar',
      kayit.toMap(),
      where: 'id = ?',
      whereArgs: [kayit.id],
    );
  }
}
