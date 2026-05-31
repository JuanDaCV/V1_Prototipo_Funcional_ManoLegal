/// ============================================================================
/// ARCHIVO: cliente_model.dart
/// CAPA MVC: Modelo (Model)
/// 
/// DESCRIPCIÓN:
/// Este archivo define el modelo de datos para usuarios clientes de la 
/// plataforma. Representa la estructura de información personal de los clientes
/// que buscan servicios legales. Implementa métodos para convertir entre 
/// representación en objetos Dart y su almacenamiento en la base de datos.
/// ============================================================================

/// Modelo que representa un usuario cliente de la plataforma ManoLegal.
/// 
/// Esta clase encapsula los datos personales de los usuarios que buscan 
/// servicios legales en la plataforma. Cada cliente se identifica de manera
/// única mediante su correo electrónico y cuenta con datos básicos de 
/// autenticación. El modelo proporciona métodos de serialización y 
/// deserialización para facilitar la comunicación con la base de datos SQLite.
class Cliente {
  /// Identificador único del cliente en la base de datos (asignado automáticamente).
  int? id;
  
  /// Nombre o nombres del cliente.
  String nombres;
  
  /// Apellido o apellidos del cliente.
  String apellidos;
  
  /// Fecha de nacimiento del cliente en formato YYYY-MM-DD.
  String fechaNacimiento;
  
  /// Dirección de correo electrónico única del cliente (utilizada para login).
  String correo;
  
  /// Contraseña de acceso del cliente (almacenada en la base de datos).
  String contrasena;

  /// Constructor de la clase Cliente.
  /// 
  /// Inicializa una nueva instancia de Cliente con los datos proporcionados.
  /// El identificador es opcional ya que es asignado automáticamente por la
  /// base de datos durante la inserción.
  /// 
  /// Parámetros:
  ///   - [id]: Identificador único (opcional, null si es nuevo registro).
  ///   - [nombres]: Nombre(s) del cliente (requerido).
  ///   - [apellidos]: Apellido(s) del cliente (requerido).
  ///   - [fechaNacimiento]: Fecha de nacimiento en formato YYYY-MM-DD (requerido).
  ///   - [correo]: Correo electrónico único del cliente (requerido).
  ///   - [contrasena]: Contraseña para acceso al sistema (requerido).
  Cliente({
    this.id,
    required this.nombres,
    required this.apellidos,
    required this.fechaNacimiento,
    required this.correo,
    required this.contrasena,
  });

  /// Convierte la instancia de Cliente a un mapa para almacenamiento en BD.
  /// 
  /// Transforma los atributos del Cliente en un diccionario con estructura
  /// compatible con SQLite. Los nombres de las claves coinciden con los nombres
  /// de columna en la tabla de base de datos.
  /// 
  /// Retorna:
  ///   - Un mapa [Map<String, dynamic>] con la información del cliente.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombres': nombres,
      'apellidos': apellidos,
      'fecha_nacimiento': fechaNacimiento,
      'correo': correo,
      'contrasena': contrasena,
    };
  }

  /// Crea una instancia de Cliente a partir de un mapa de datos.
  /// 
  /// Reconstruye un objeto Cliente desde los datos obtenidos de la base de
  /// datos. Este método factory es complementario a [toMap()] y permite la
  /// deserialización de registros de base de datos.
  /// 
  /// Parámetros:
  ///   - [map]: Mapa de datos que contiene la información del cliente desde BD.
  /// 
  /// Retorna:
  ///   - Una nueva instancia de [Cliente] con los datos del mapa.
  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'],
      nombres: map['nombres'],
      apellidos: map['apellidos'],
      fechaNacimiento: map['fecha_nacimiento'],
      correo: map['correo'],
      contrasena: map['contrasena'],
    );
  }
}
