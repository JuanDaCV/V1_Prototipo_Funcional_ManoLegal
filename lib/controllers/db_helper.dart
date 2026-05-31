/// ============================================================================
/// ARCHIVO: db_helper.dart
/// CAPA MVC: Controlador - Ayudante de Persistencia (Controller Helper)
/// 
/// DESCRIPCIÓN:
/// Este archivo implementa la capa de acceso a la base de datos SQLite.
/// Gestiona la inicialización, creación de esquema y migración de la base de
/// datos local. Utiliza el patrón Singleton para garantizar una única instancia
/// de conexión durante toda la ejecución de la aplicación. Proporciona acceso
/// centralizado a la base de datos a través de la propiedad [database].
/// ============================================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Gestor centralizado de la base de datos SQLite de la aplicación.
/// 
/// Esta clase implementa el patrón Singleton para asegurar que existe una única
/// instancia de conexión a la base de datos durante todo el ciclo de vida de
/// la aplicación. Inicializa el esquema de datos, crea las tablas necesarias,
/// y gestiona las migraciones de versiones de la base de datos.
/// 
/// El esquema incluye dos tablas principales: "clientes" para usuarios clientes
/// y "abogados" para profesionales legales registrados en la plataforma.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Propiedad que proporciona acceso lazy a la instancia de la base de datos.
  /// 
  /// Implementa un patrón de inicialización perezosa (lazy loading) para 
  /// garantizar que la base de datos solo se inicializa cuando sea realmente
  /// necesaria. Si la base de datos ya ha sido inicializada, retorna la 
  /// instancia existente.
  /// 
  /// Retorna:
  ///   - Una instancia de [Database] lista para consultas.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('manolegal.db');
    return _database!;
  }

  /// Inicializa la conexión a la base de datos.
  /// 
  /// Crea o abre la base de datos con el nombre especificado, creando las
  /// tablas necesarias en la primera ejecución. Maneja también las 
  /// migraciones de versiones anteriores de la base de datos.
  /// 
  /// Parámetros:
  ///   - [filePath]: Nombre del archivo de base de datos a utilizar.
  /// 
  /// Retorna:
  ///   - Una instancia de [Database] completamente inicializada.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Gestiona las migraciones entre versiones de la base de datos.
  /// 
  /// Este método se ejecuta cuando la versión instalada de la base de datos
  /// es inferior a la versión actual. Implementa los cambios necesarios para
  /// compatibilidad hacia adelante sin perder datos existentes.
  /// 
  /// Versiones soportadas:
  ///   - v1: Esquema inicial con tablas de clientes y abogados.
  ///   - v2: Agrega soporte para número telefónico de abogados.
  /// 
  /// Parámetros:
  ///   - [db]: Instancia de la base de datos a actualizar.
  ///   - [oldVersion]: Número de versión anterior.
  ///   - [newVersion]: Número de versión destino.
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migración de v1 a v2: agregar columna de número telefónico
      try {
        await db.execute('ALTER TABLE abogados ADD COLUMN numero_telefonico TEXT');
      } catch (e) {
        // La columna ya existe, no es necesario hacer nada
      }
    }
  }

  /// Crea el esquema inicial de la base de datos.
  /// 
  /// Define la estructura de las dos tablas principales del sistema:
  /// - "clientes": almacena datos de usuarios clientes.
  /// - "abogados": almacena datos de profesionales legales con información 
  ///   adicional sobre su experiencia y documentación.
  /// 
  /// Cada tabla incluye restricciones de integridad como claves primarias
  /// autoincremento y restricciones UNIQUE en el correo electrónico.
  /// 
  /// Parámetros:
  ///   - [db]: Instancia de la base de datos.
  ///   - [version]: Número de versión para referencia (se usa para control
  ///     de migraciones futuras).
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNullable = 'TEXT';
    const integerType = 'INTEGER';

    // Tabla de clientes: almacena usuarios clientes de la plataforma
    await db.execute('''
CREATE TABLE clientes (
  id $idType,
  nombres $textType,
  apellidos $textType,
  fecha_nacimiento $textType,
  correo $textType UNIQUE,
  contrasena $textType
  )
''');

    // Tabla de abogados: almacena profesionales legales con información profesional
    await db.execute('''
CREATE TABLE abogados (
  id $idType,
  nombres $textType,
  apellidos $textType,
  fecha_nacimiento $textType,
  correo $textType UNIQUE,
  contrasena $textType,
  foto_perfil $textNullable,
  numero_telefonico $textNullable,
  especialidad $textNullable,
  anos_experiencia $integerType,
  tarifa $textNullable,
  sobre_ti $textNullable,
  doc_cedula $textNullable,
  doc_tarjeta_profesional $textNullable,
  doc_sirna $textNullable,
  doc_diploma $textNullable,
  doc_antecedentes $textNullable,
  estado_verificado TEXT NOT NULL DEFAULT 'false'
  )
''');
  }

  /// Cierra la conexión a la base de datos.
  /// 
  /// Libera los recursos asociados a la conexión. Se recomienda llamar a este
  /// método cuando la aplicación se cierra o cuando ya no se necesita acceso
  /// a la base de datos.
  /// 
  /// Retorna:
  ///   - Una Future que se completa cuando la conexión se ha cerrado.
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
