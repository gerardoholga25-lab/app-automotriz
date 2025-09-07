import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_automotriz.db');

    // Incrementar la versión para forzar onUpgrade si es necesario
    return await openDatabase(
      path,
      version: 2, // <- cambiar a 2 para actualizar la tabla
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS vehiculos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT,
        correo TEXT,
        telefono TEXT,
        cedula TEXT,
        placa TEXT,
        modelo TEXT,
        chasis TEXT,
        motor TEXT,
        kilometraje TEXT,
        ano TEXT,
        color TEXT,
        fechaRegistro TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ordenes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT,
        cedula TEXT,
        correo TEXT,
        telefono TEXT,
        placa TEXT,
        modelo TEXT,
        total REAL,
        fechaRegistro TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS trabajos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ordenId INTEGER,
        descripcion TEXT,
        cantidad REAL,
        precio REAL,
        descuento REAL,
        total REAL,
        FOREIGN KEY (ordenId) REFERENCES ordenes(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Se puede agregar código aquí para actualizar tablas sin borrar datos
      // Por ejemplo: ALTER TABLE vehiculos ADD COLUMN nuevoCampo TEXT;
    }
  }

  // -------------------- VEHICULOS --------------------
  Future<int> insertarVehiculo(Map<String, dynamic> v) async {
    final db = await database;
    return await db.insert('vehiculos', v);
  }

  Future<int> actualizarVehiculo(Map<String, dynamic> v) async {
    final db = await database;
    return await db.update('vehiculos', v, where: 'id = ?', whereArgs: [v['id']]);
  }

  Future<int> eliminarVehiculo(int id) async {
    final db = await database;
    return await db.delete('vehiculos', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> obtenerVehiculos() async {
    final db = await database;
    return await db.query('vehiculos', orderBy: 'id DESC');
  }

  // -------------------- ORDENES --------------------
  Future<int> insertarOrden(Map<String, dynamic> o) async {
    final db = await database;
    return await db.insert('ordenes', o);
  }

  Future<int> actualizarOrden(Map<String, dynamic> o) async {
    final db = await database;
    return await db.update('ordenes', o, where: 'id = ?', whereArgs: [o['id']]);
  }

  Future<int> eliminarOrden(int id) async {
    final db = await database;
    await eliminarTrabajosPorOrden(id);
    return await db.delete('ordenes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> obtenerOrdenes() async {
    final db = await database;
    return await db.query('ordenes', orderBy: 'id DESC');
  }

  // -------------------- TRABAJOS --------------------
  Future<int> insertarTrabajo(Map<String, dynamic> t) async {
    final db = await database;
    return await db.insert('trabajos', t);
  }

  Future<int> eliminarTrabajosPorOrden(int ordenId) async {
    final db = await database;
    return await db.delete('trabajos', where: 'ordenId = ?', whereArgs: [ordenId]);
  }

  Future<List<Map<String, dynamic>>> obtenerTrabajos(int ordenId) async {
    final db = await database;
    return await db.query('trabajos', where: 'ordenId = ?', whereArgs: [ordenId]);
  }
}
