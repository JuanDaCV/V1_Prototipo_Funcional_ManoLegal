/// ============================================================================
/// ARCHIVO: abogado_model.dart
/// CAPA MVC: Modelo (Model)
/// 
/// DESCRIPCIÓN:
/// Este archivo define el modelo de datos para profesionales legales (abogados)
/// en la plataforma ManoLegal. Representa de manera completa la información
/// personal, profesional y de verificación de los abogados. Incluye métodos
/// para gestionar su estado de verificación y documentación, así como 
/// serialización para persistencia en base de datos.
/// ============================================================================

/// Modelo que representa un profesional legal registrado en la plataforma.
/// 
/// Esta clase encapsula toda la información de un abogado, incluyendo datos
/// personales, información profesional (especialidad, experiencia, tarifa),
/// referencias de documentos probatorios y estado de verificación. Implementa
/// propiedades calculadas para derivar información basada en el estado de 
/// verificación y documentos subidos. Proporciona métodos de serialización
/// para trabajar con la base de datos SQLite.
class Abogado {
  /// Identificador único del abogado en la base de datos (asignado automáticamente).
  int? id;
  
  /// Nombre o nombres del profesional legal.
  String nombres;
  
  /// Apellido o apellidos del profesional legal.
  String apellidos;
  
  /// Fecha de nacimiento del abogado en formato YYYY-MM-DD.
  String fechaNacimiento;
  
  /// Dirección de correo electrónico única (utilizada para autenticación).
  String correo;
  
  /// Contraseña de acceso al sistema del abogado.
  String contrasena;
  
  /// Ruta al archivo de imagen de perfil del abogado.
  String? fotoPerfil;
  
  /// Número telefónico celular del abogado (preferiblemente colombiano).
  String? numeroTelefonico;
  
  /// Área de especialidad legal (ej: Derecho Civil, Derecho Laboral).
  String? especialidad;
  
  /// Número de años de experiencia profesional como abogado.
  int? anosExperiencia;
  
  /// Tarifa horaria o de consulta del abogado (formato de moneda).
  String? tarifa;
  
  /// Descripción autobiográfica del abogado para su perfil público.
  String? sobreTi;
  
  /// Ruta del documento de cédula/documento de identidad.
  String? docCedula;
  
  /// Ruta del documento de tarjeta profesional del abogado.
  String? docTarjetaProfesional;
  
  /// Ruta del documento de registro SIRNA (información sobre antecedentes disciplinarios).
  String? docSirna;
  
  /// Ruta del documento de diploma o certificado de pregrado.
  String? docDiploma;
  
  /// Ruta del documento de certificado de antecedentes penales.
  String? docAntecedentes;
  
  /// Estado de verificación del abogado como cadena ('true' o 'false').
  String estadoVerificado;

  /// Constructor de la clase Abogado.
  /// 
  /// Inicializa una nueva instancia de Abogado con los datos personales y
  /// profesionales proporcionados. El estado de verificación se inicializa
  /// por defecto como no verificado ('false').
  /// 
  /// Parámetros:
  ///   - [id]: Identificador único (opcional, null si es nuevo registro).
  ///   - [nombres]: Nombre(s) del abogado (requerido).
  ///   - [apellidos]: Apellido(s) del abogado (requerido).
  ///   - [fechaNacimiento]: Fecha de nacimiento YYYY-MM-DD (requerido).
  ///   - [correo]: Correo electrónico único (requerido).
  ///   - [contrasena]: Contraseña para autenticación (requerido).
  ///   - [fotoPerfil]: Ruta de imagen de perfil (opcional).
  ///   - [numeroTelefonico]: Teléfono de contacto (opcional).
  ///   - [especialidad]: Especialidad legal (opcional).
  ///   - [anosExperiencia]: Años de experiencia (opcional).
  ///   - [tarifa]: Tarifa de consulta (opcional).
  ///   - [sobreTi]: Biografía profesional (opcional).
  ///   - [docCedula]: Ruta documento de identidad (opcional).
  ///   - [docTarjetaProfesional]: Ruta tarjeta profesional (opcional).
  ///   - [docSirna]: Ruta documento SIRNA (opcional).
  ///   - [docDiploma]: Ruta diploma (opcional).
  ///   - [docAntecedentes]: Ruta antecedentes penales (opcional).
  ///   - [estadoVerificado]: Estado de verificación (por defecto 'false').
  Abogado({
    this.id,
    required this.nombres,
    required this.apellidos,
    required this.fechaNacimiento,
    required this.correo,
    required this.contrasena,
    this.fotoPerfil,
    this.numeroTelefonico,
    this.especialidad,
    this.anosExperiencia,
    this.tarifa,
    this.sobreTi,
    this.docCedula,
    this.docTarjetaProfesional,
    this.docSirna,
    this.docDiploma,
    this.docAntecedentes,
    this.estadoVerificado = 'false',
  });

  /// Obtiene el estado booleano de verificación del abogado.
  /// 
  /// Retorna:
  ///   - `true` si el abogado ha sido verificado por administración.
  ///   - `false` si aún está en proceso de verificación o no verificado.
  bool get verificado => estadoVerificado.toLowerCase() == 'true';
  
  /// Establece el estado de verificación del abogado desde un booleano.
  /// 
  /// Convierte el valor booleano a la representación en cadena utilizada
  /// internamente por el modelo.
  /// 
  /// Parámetros:
  ///   - [value]: `true` para verificado, `false` para no verificado.
  set verificado(bool value) => estadoVerificado = value ? 'true' : 'false';
  
  /// Etiqueta descriptiva del estado de verificación.
  /// 
  /// Retorna:
  ///   - "Verificado" si el abogado ha sido aprobado.
  ///   - "No verificado" si está pendiente de verificación o rechazado.
  String get verificadoLabel => verificado ? 'Verificado' : 'No verificado';

  /// Lista de nombres de documentos que han sido cargados.
  /// 
  /// Itera sobre todos los campos de documento y recopila los nombres de aquellos
  /// que no son nulos, indicando que han sido subidos.
  /// 
  /// Retorna:
  ///   - Lista de cadenas con nombres de documentos subidos.
  List<String> get documentosSubidos {
    final docs = <String>[];
    if (docCedula != null) docs.add('Cédula');
    if (docTarjetaProfesional != null) docs.add('Tarjeta');
    if (docSirna != null) docs.add('Sirna');
    if (docDiploma != null) docs.add('Diploma');
    if (docAntecedentes != null) docs.add('Antecedentes');
    return docs;
  }

  /// Genera una cadena descriptiva resumida de los documentos subidos.
  /// 
  /// Útil para mostrar en tablas de administración el estado de documentación
  /// del abogado de manera compacta.
  /// 
  /// Retorna:
  ///   - "Sin documentos" si no hay documentos subidos.
  ///   - Lista separada por comas de los documentos disponibles en caso contrario.
  String get documentosResumen => documentosSubidos.isEmpty
      ? 'Sin documentos'
      : documentosSubidos.join(', ');

  /// Convierte la instancia de Abogado a un mapa para almacenamiento en BD.
  /// 
  /// Transforma todos los atributos del Abogado en un diccionario con estructura
  /// compatible con SQLite. Los nombres de las claves coinciden exactamente con
  /// los nombres de columna en la tabla de base de datos.
  /// 
  /// Retorna:
  ///   - Un mapa [Map<String, dynamic>] con la información completa del abogado.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombres': nombres,
      'apellidos': apellidos,
      'fecha_nacimiento': fechaNacimiento,
      'correo': correo,
      'contrasena': contrasena,
      'foto_perfil': fotoPerfil,
      'numero_telefonico': numeroTelefonico,
      'especialidad': especialidad,
      'anos_experiencia': anosExperiencia,
      'tarifa': tarifa,
      'sobre_ti': sobreTi,
      'doc_cedula': docCedula,
      'doc_tarjeta_profesional': docTarjetaProfesional,
      'doc_sirna': docSirna,
      'doc_diploma': docDiploma,
      'doc_antecedentes': docAntecedentes,
      'estado_verificado': estadoVerificado,
    };
  }

  /// Crea una instancia de Abogado a partir de un mapa de datos.
  /// 
  /// Reconstruye un objeto Abogado desde los datos obtenidos de la base de
  /// datos. Es el complemento de [toMap()] y permite la deserialización
  /// completa de registros de abogados desde SQLite.
  /// 
  /// Parámetros:
  ///   - [map]: Mapa de datos que contiene la información del abogado desde BD.
  /// 
  /// Retorna:
  ///   - Una nueva instancia de [Abogado] con todos los datos del mapa.
  factory Abogado.fromMap(Map<String, dynamic> map) {
    return Abogado(
      id: map['id'],
      nombres: map['nombres'],
      apellidos: map['apellidos'],
      fechaNacimiento: map['fecha_nacimiento'],
      correo: map['correo'],
      contrasena: map['contrasena'],
      fotoPerfil: map['foto_perfil'],
      numeroTelefonico: map['numero_telefonico'],
      especialidad: map['especialidad'],
      anosExperiencia: map['anos_experiencia'],
      tarifa: map['tarifa'],
      sobreTi: map['sobre_ti'],
      docCedula: map['doc_cedula'],
      docTarjetaProfesional: map['doc_tarjeta_profesional'],
      docSirna: map['doc_sirna'],
      docDiploma: map['doc_diploma'],
      docAntecedentes: map['doc_antecedentes'],
      estadoVerificado: map['estado_verificado'] ?? 'false',
    );
  }
}
