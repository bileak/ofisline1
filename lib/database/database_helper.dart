import 'dart:io';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'factory_management.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Kullanıcılar tablosu
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        fullName TEXT NOT NULL,
        email TEXT UNIQUE,
        department TEXT,
        role TEXT NOT NULL,
        employeeId TEXT UNIQUE,
        isActive INTEGER DEFAULT 1,
        lastLogin TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Makineler tablosu
    await db.execute('''
      CREATE TABLE machines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        machineCode TEXT UNIQUE NOT NULL,
        machineName TEXT NOT NULL,
        machineType TEXT,
        location TEXT,
        installationDate TEXT,
        manufacturer TEXT,
        model TEXT,
        serialNumber TEXT UNIQUE,
        status TEXT DEFAULT 'active',
        lastMaintenanceDate TEXT,
        nextMaintenanceDate TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Arıza talepleri tablosu
    await db.execute('''
      CREATE TABLE failure_requests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        requestNumber TEXT UNIQUE NOT NULL,
        machineId INTEGER NOT NULL,
        reportedBy INTEGER NOT NULL,
        assignedTo INTEGER,
        failureType TEXT NOT NULL,
        description TEXT NOT NULL,
        priority TEXT DEFAULT 'normal',
        status TEXT DEFAULT 'pending',
        reportedAt TEXT NOT NULL,
        startedAt TEXT,
        completedAt TEXT,
        downtime INTEGER,
        resolutionNotes TEXT,
        sparePartsUsed TEXT,
        costEstimate REAL,
        photos TEXT,
        FOREIGN KEY (machineId) REFERENCES machines (id) ON DELETE CASCADE,
        FOREIGN KEY (reportedBy) REFERENCES users (id),
        FOREIGN KEY (assignedTo) REFERENCES users (id)
      )
    ''');

    // Bakım talepleri tablosu
    await db.execute('''
      CREATE TABLE maintenance_requests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        requestNumber TEXT UNIQUE NOT NULL,
        machineId INTEGER NOT NULL,
        requestedBy INTEGER NOT NULL,
        maintenanceType TEXT NOT NULL,
        description TEXT NOT NULL,
        scheduledDate TEXT,
        completedDate TEXT,
        status TEXT DEFAULT 'pending',
        priority TEXT DEFAULT 'normal',
        assignedTo INTEGER,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (machineId) REFERENCES machines (id) ON DELETE CASCADE,
        FOREIGN KEY (requestedBy) REFERENCES users (id),
        FOREIGN KEY (assignedTo) REFERENCES users (id)
      )
    ''');

    // El aletleri tablosu
    await db.execute('''
      CREATE TABLE tools(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        toolCode TEXT UNIQUE NOT NULL,
        toolName TEXT NOT NULL,
        category TEXT,
        brand TEXT,
        model TEXT,
        serialNumber TEXT UNIQUE,
        purchaseDate TEXT,
        purchasePrice REAL,
        currentCondition TEXT DEFAULT 'good',
        location TEXT,
        lastInventoryDate TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Zimmet kayıtları tablosu
    await db.execute('''
      CREATE TABLE tool_assignments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        toolId INTEGER NOT NULL,
        assignedTo INTEGER NOT NULL,
        assignedBy INTEGER NOT NULL,
        assignmentDate TEXT NOT NULL,
        expectedReturnDate TEXT,
        actualReturnDate TEXT,
        assignmentNotes TEXT,
        returnNotes TEXT,
        status TEXT DEFAULT 'active',
        conditionAtAssignment TEXT,
        conditionAtReturn TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (toolId) REFERENCES tools (id) ON DELETE CASCADE,
        FOREIGN KEY (assignedTo) REFERENCES users (id),
        FOREIGN KEY (assignedBy) REFERENCES users (id)
      )
    ''');

    // Sensörler tablosu
    await db.execute('''
      CREATE TABLE sensors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sensorId TEXT UNIQUE NOT NULL,
        sensorName TEXT NOT NULL,
        sensorType TEXT NOT NULL,
        machineId INTEGER,
        location TEXT,
        unit TEXT,
        minRange REAL,
        maxRange REAL,
        warningThreshold REAL,
        criticalThreshold REAL,
        ipAddress TEXT,
        port INTEGER,
        isActive INTEGER DEFAULT 1,
        lastDataReceived TEXT,
        notes TEXT,
        createdBy INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (machineId) REFERENCES machines (id) ON DELETE SET NULL,
        FOREIGN KEY (createdBy) REFERENCES users (id)
      )
    ''');

    // Sensör verileri tablosu
    await db.execute('''
      CREATE TABLE sensor_data(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sensorId INTEGER NOT NULL,
        value REAL NOT NULL,
        unit TEXT,
        timestamp TEXT NOT NULL,
        isAlert INTEGER DEFAULT 0,
        alertMessage TEXT,
        FOREIGN KEY (sensorId) REFERENCES sensors (id) ON DELETE CASCADE
      )
    ''');

    // Bildirimler tablosu
    await db.execute('''
      CREATE TABLE notifications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        referenceId INTEGER,
        referenceType TEXT,
        isRead INTEGER DEFAULT 0,
        priority TEXT DEFAULT 'normal',
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Log kayıtları tablosu
    await db.execute('''
      CREATE TABLE activity_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        action TEXT NOT NULL,
        details TEXT,
        ipAddress TEXT,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Örnek verileri ekle
    await _insertSampleData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Gelecekteki versiyon güncellemeleri için
  }

  Future<void> _insertSampleData(Database db) async {
    // Varsayılan admin kullanıcısı
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'fullName': 'Sistem Yöneticisi',
      'email': 'admin@fabrika.local',
      'department': 'Yönetim',
      'role': 'yonetici',
      'employeeId': 'ADMIN001',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });

    // Bakım ekibi kullanıcısı
    await db.insert('users', {
      'username': 'bakim',
      'password': 'bakim123',
      'fullName': 'Bakım Ekibi Üyesi',
      'email': 'bakim@fabrika.local',
      'department': 'Bakım',
      'role': 'bakim',
      'employeeId': 'BAK001',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });

    // Standart kullanıcı (operatör)
    await db.insert('users', {
      'username': 'operator',
      'password': 'operator123',
      'fullName': 'Makine Operatörü',
      'email': 'operator@fabrika.local',
      'department': 'Üretim',
      'role': 'standart',
      'employeeId': 'OPR001',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Generic CRUD işlemleri
  Future<int> insert(String table, Map<String, dynamic> data) async {
    Database db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(String table,
      {bool? distinct,
        List<String>? columns,
        String? where,
        List<dynamic>? whereArgs,
        String? groupBy,
        String? having,
        String? orderBy,
        int? limit,
        int? offset}) async {
    Database db = await database;
    return await db.query(table,
        distinct: distinct,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        groupBy: groupBy,
        having: having,
        orderBy: orderBy,
        limit: limit,
        offset: offset);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where,
      List<dynamic> whereArgs) async {
    Database db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
    Database db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  // Özel sorgular
  Future<List<Map<String, dynamic>>> getFailureRequestsWithDetails() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT fr.*, 
             m.machineName, m.machineCode,
             u1.fullName as reportedByName,
             u2.fullName as assignedToName
      FROM failure_requests fr
      LEFT JOIN machines m ON fr.machineId = m.id
      LEFT JOIN users u1 ON fr.reportedBy = u1.id
      LEFT JOIN users u2 ON fr.assignedTo = u2.id
      ORDER BY fr.reportedAt DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getActiveToolAssignments() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT ta.*,
             t.toolName, t.toolCode,
             u1.fullName as assignedToName,
             u2.fullName as assignedByName
      FROM tool_assignments ta
      LEFT JOIN tools t ON ta.toolId = t.id
      LEFT JOIN users u1 ON ta.assignedTo = u1.id
      LEFT JOIN users u2 ON ta.assignedBy = u2.id
      WHERE ta.status = 'active'
      ORDER BY ta.assignmentDate DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getLatestSensorData() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT s.*, 
             sd.value as lastValue, 
             sd.timestamp as lastTimestamp,
             m.machineName
      FROM sensors s
      LEFT JOIN machines m ON s.machineId = m.id
      LEFT JOIN (
        SELECT sensorId, MAX(timestamp) as max_timestamp
        FROM sensor_data
        GROUP BY sensorId
      ) latest ON s.id = latest.sensorId
      LEFT JOIN sensor_data sd ON latest.sensorId = sd.sensorId 
        AND latest.max_timestamp = sd.timestamp
      WHERE s.isActive = 1
      ORDER BY s.sensorName
    ''');
  }

  // Kullanıcı doğrulama
  Future<Map<String, dynamic>?> authenticateUser(String username, String password) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query(
      'users',
      where: '(username = ? OR email = ?) AND password = ? AND isActive = 1',
      whereArgs: [username, username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Belirli bir kullanıcının bildirimlerini getir
  Future<List<Map<String, dynamic>>> getUserNotifications(int userId) async {
    Database db = await database;
    return await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
      limit: 50,
    );
  }

  // Okunmamış bildirim sayısı
  Future<int> getUnreadNotificationCount(int userId) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query(
      'notifications',
      columns: ['COUNT(*) as count'],
      where: 'userId = ? AND isRead = 0',
      whereArgs: [userId],
    );
    return result.first['count'] as int;
  }

  // Sensör verisi ekle
  Future<void> addSensorData(int sensorId, double value, String unit) async {
    Database db = await database;
    await db.insert('sensor_data', {
      'sensorId': sensorId,
      'value': value,
      'unit': unit,
      'timestamp': DateTime.now().toIso8601String(),
      'isAlert': 0,
    });

    // Sensörün son veri zamanını güncelle
    await db.update(
      'sensors',
      {'lastDataReceived': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [sensorId],
    );
  }
}