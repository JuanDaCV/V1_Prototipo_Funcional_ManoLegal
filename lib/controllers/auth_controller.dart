/// ============================================================================
/// ARCHIVO: auth_controller.dart
/// CAPA MVC: Controlador (Controller)
/// 
/// DESCRIPCIÓN:
/// Este archivo implementa la capa de control de autenticación del sistema.
/// Gestiona la lógica de registro, inicio de sesión y administración de 
/// accesos para los tres tipos de usuarios: clientes, abogados y administrador.
/// Interactúa directamente con la base de datos a través del DatabaseHelper
/// y articula la comunicación entre las vistas y el modelo de datos.
/// ============================================================================

import 'package:sqflite/sqflite.dart';
import '../models/admin_model.dart';
import '../models/cliente_model.dart';
import '../models/abogado_model.dart';
import 'db_helper.dart';

/// Controlador de autenticación responsable de gestionar el registro e inicio
/// de sesión de usuarios.
/// 
/// Esta clase centraliza toda la lógica relacionada con la autenticación del 
/// sistema. Proporciona métodos para registrar nuevos clientes y abogados, 
/// validar credenciales de inicio de sesión, y consultar la información de 
/// usuarios registrados. También permite la administración del estado de 
/// verificación de abogados desde el panel administrativo.
/// 
/// El controlador implementa un patrón de singleton mediante la instancia
/// única de DatabaseHelper para garantizar consistencia en los accesos a datos.
class AuthController {
  final _dbHelper = DatabaseHelper.instance;

  /// Registra un nuevo cliente en la base de datos.
  /// 
  /// Recibe un objeto [Cliente] con los datos personales del usuario y lo 
  /// almacena en la tabla correspondiente. El método valida restricciones de 
  /// integridad de la base de datos (como correos únicos).
  /// 
  /// Parámetros:
  ///   - [cliente]: Objeto Cliente que contiene nombres, apellidos, fecha de 
  ///     nacimiento, correo y contraseña del usuario.
  /// 
  /// Retorna:
  ///   - `true` si el registro fue exitoso.
  ///   - `false` si el registro falló, típicamente por violación de 
  ///     restricción UNIQUE en el campo correo.
  Future<bool> registerCliente(Cliente cliente) async {
    final db = await _dbHelper.database;
    try {
      await db.insert(
        'clientes',
        cliente.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
      return true;
    } catch (e) {
      // El error típicamente indica que el correo ya está registrado
      return false;
    }
  }

  /// Registra un nuevo abogado en la base de datos.
  /// 
  /// Inserta un nuevo registro de abogado con su información profesional
  /// completa, incluyendo especialidad, documentación y estado de verificación
  /// inicial (sin verificar). Este método es el primer paso del flujo de 
  /// registro de profesionales legales.
  /// 
  /// Parámetros:
  ///   - [abogado]: Objeto Abogado que contiene todos los datos personales 
  ///     y profesionales del profesional legal.
  /// 
  /// Retorna:
  ///   - `true` si el registro fue exitoso.
  ///   - `false` si el registro falló, principalmente por violación de 
  ///     restricción UNIQUE en el campo correo.
  Future<bool> registerAbogado(Abogado abogado) async {
    final db = await _dbHelper.database;
    try {
      await db.insert(
        'abogados',
        abogado.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Valida las credenciales de inicio de sesión de un usuario.
  /// 
  /// Comprueba las credenciales proporcionadas (correo y contraseña) contra
  /// la información almacenada en el sistema. Verifica en el siguiente orden:
  /// 1. Las credenciales del administrador predeterminado.
  /// 2. La tabla de clientes.
  /// 3. La tabla de abogados.
  /// 
  /// El método retorna información sobre el tipo de usuario y sus datos
  /// asociados para ser utilizado en la navegación posterior.
  /// 
  /// Parámetros:
  ///   - [correo]: Dirección de correo electrónico del usuario.
  ///   - [contrasena]: Contraseña del usuario en texto plano.
  /// 
  /// Retorna:
  ///   - Un mapa con estructura `{'tipo': 'cliente'|'abogado'|'admin', 'datos': userData}`
  ///     si las credenciales son válidas.
  ///   - `null` si las credenciales no coinciden con ningún usuario en el sistema.
  Future<Map<String, dynamic>?> login(String correo, String contrasena) async {
    final db = await _dbHelper.database;

    // Verificar credenciales del administrador predeterminado
    if (correo == Admin.defaultAdmin.correo &&
        contrasena == Admin.defaultAdmin.contrasena) {
      return {'tipo': 'admin', 'datos': Admin.defaultAdmin};
    }

    // Buscar en tabla de clientes
    final List<Map<String, dynamic>> resClientes = await db.query(
      'clientes',
      where: 'correo = ? AND contrasena = ?',
      whereArgs: [correo, contrasena],
    );

    if (resClientes.isNotEmpty) {
      return {'tipo': 'cliente', 'datos': Cliente.fromMap(resClientes.first)};
    }

    // Buscar en tabla de abogados
    final List<Map<String, dynamic>> resAbogados = await db.query(
      'abogados',
      where: 'correo = ? AND contrasena = ?',
      whereArgs: [correo, contrasena],
    );

    if (resAbogados.isNotEmpty) {
      return {'tipo': 'abogado', 'datos': Abogado.fromMap(resAbogados.first)};
    }

    // No se encontraron credenciales válidas
    return null;
  }

  /// Recupera la lista completa de clientes registrados en el sistema.
  /// 
  /// Consulta la tabla de clientes y transforma cada registro en una instancia
  /// de la clase Cliente para su manipulación programática.
  /// 
  /// Retorna:
  ///   - Una lista de objetos [Cliente] con todos los clientes registrados.
  ///   - Una lista vacía si no hay clientes en la base de datos.
  Future<List<Cliente>> getAllClientes() async {
    final db = await _dbHelper.database;
    final res = await db.query('clientes');
    return res.map((row) => Cliente.fromMap(row)).toList();
  }

  /// Recupera la lista completa de abogados registrados en el sistema.
  /// 
  /// Consulta la tabla de abogados y convierte cada registro a una instancia
  /// de la clase Abogado. Esta información se utiliza principalmente en el 
  /// dashboard del administrador y en la búsqueda de abogados por parte 
  /// de clientes.
  /// 
  /// Retorna:
  ///   - Una lista de objetos [Abogado] con todos los abogados registrados.
  ///   - Una lista vacía si no hay abogados en la base de datos.
  Future<List<Abogado>> getAllAbogados() async {
    final db = await _dbHelper.database;
    final res = await db.query('abogados');
    return res.map((row) => Abogado.fromMap(row)).toList();
  }

  /// Actualiza el estado de verificación de un abogado.
  /// 
  /// Cambia el estado de verificación de un profesional legal, determinando
  /// así si su perfil es visible para los clientes. Esta funcionalidad es
  /// exclusiva del panel de administración y es esencial para controlar
  /// la calidad y legitimidad de los profesionales en la plataforma.
  /// 
  /// Parámetros:
  ///   - [id]: Identificador único del abogado en la base de datos.
  ///   - [verified]: Booleano que indica el nuevo estado de verificación 
  ///     (true para verificado, false para no verificado).
  /// 
  /// Retorna:
  ///   - `true` si la actualización fue exitosa.
  ///   - `false` si no se encontró el abogado con el ID especificado.
  Future<bool> updateAbogadoVerification(int id, bool verified) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      'abogados',
      {'estado_verificado': verified ? 'true' : 'false'},
      where: 'id = ?',
      whereArgs: [id],
    );
    return count > 0;
  }
}
