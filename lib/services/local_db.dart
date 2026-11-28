import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../core.dart';

/// Base de datos local (SQLite): guarda las últimas obras vistas
/// para poder verlas sin internet.
class LocalDb {
  static Database? _db;

  /// Últimas obras vistas; el Perfil se redibuja solo cuando cambia.
  static final vistos = ValueNotifier<List<Artwork>>([]);

  static Future<Database> _get() async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'facartes.db'),
      version: 1,
      onCreate: (db, v) => db.execute(
          'CREATE TABLE vistas(obra_id TEXT PRIMARY KEY, datos TEXT, vista_en TEXT)'),
    );
    return _db!;
  }

  static Future<void> cargar() async {
    final filas = await (await _get()).query('vistas', orderBy: 'vista_en DESC');
    vistos.value = [
      for (final f in filas) Artwork.fromCache(jsonDecode(f['datos'] as String)),
    ];
  }

  static Future<void> guardarVista(Artwork a) async {
    final db = await _get();
    await db.insert(
      'vistas',
      {
        'obra_id': a.id,
        'datos': jsonEncode(a.toCache()),
        'vista_en': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.execute('DELETE FROM vistas WHERE obra_id NOT IN '
        '(SELECT obra_id FROM vistas ORDER BY vista_en DESC LIMIT 20)');
    await cargar();
  }
}