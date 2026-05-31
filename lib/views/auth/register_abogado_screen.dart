/// ============================================================================
/// ARCHIVO: register_abogado_screen.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Formulario de registro multi-paso para profesionales legales. Recopila datos
/// personales, información profesional, especialidad legal, experiencia y tarifa.
/// Incluye carga de documentos probatorios (cédula, tarjeta profesional, SIRNA,
/// diploma y antecedentes penales). Las cuentas de abogados creadas quedan 
/// pendientes de verificación por parte del administrador.
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../../controllers/auth_controller.dart';
import '../../models/abogado_model.dart';
import '../theme/app_theme.dart';

/// Widget para el registro de profesionales legales (abogados).
/// 
/// Proporciona un proceso de registro estructurado en tres pasos:
/// 1) Datos personales y de autenticación
/// 2) Información profesional (especialidad, experiencia, tarifa)
/// 3) Carga de documentos de verificación
class RegisterAbogadoScreen extends StatefulWidget {
  const RegisterAbogadoScreen({super.key});

  @override
  State<RegisterAbogadoScreen> createState() => _RegisterAbogadoScreenState();
}

/// Estado del formulario de registro de abogado con pasos múltiples.
/// 
/// Gestiona un flujo de registro de tres pasos con validación independiente
/// en cada paso, selección de especialidades, carga de imágenes y documentos PDF,
/// y validación de números telefónicos colombianos.
class _RegisterAbogadoScreenState extends State<RegisterAbogadoScreen> {
  /// Índice del paso actual en el formulario de pasos múltiples.
  int _currentStep = 0;
  
  /// Clave global del formulario del paso 1 (datos personales).
  final _formKey1 = GlobalKey<FormState>();
  
  /// Clave global del formulario del paso 2 (datos profesionales).
  final _formKey2 = GlobalKey<FormState>();

  // ==================== PASO 1: DATOS PERSONALES ====================
  /// Controlador del campo de nombres.
  final _nombresCtrl = TextEditingController();
  
  /// Controlador del campo de apellidos.
  final _apellidosCtrl = TextEditingController();
  
  /// Controlador del campo de fecha de nacimiento.
  final _fechaCtrl = TextEditingController();
  
  /// Controlador del campo de correo electrónico.
  final _correoCtrl = TextEditingController();
  
  /// Controlador del campo de contraseña.
  final _passCtrl = TextEditingController();
  
  /// Controlador del campo de confirmación de contraseña.
  final _confirmPassCtrl = TextEditingController();

  // ==================== PASO 2: INFORMACIÓN PROFESIONAL ====================
  /// Ruta del archivo de foto de perfil del abogado.
  String? _fotoPerfil;
  
  /// Especialidad legal seleccionada por el abogado.
  String? _especialidad;
  
  /// Lista de especialidades disponibles en la plataforma.
  final List<String> _especialidades = [
    'Derecho Civil',
    'Derecho Laboral',
    'Derecho Penal',
    'Derecho Comercial',
    'Derecho Administrativo',
    'Derecho de Familia'
  ];
  
  /// Controlador del campo de número telefónico.
  final _telefonoCtrl = TextEditingController();
  
  /// Controlador del campo de años de experiencia.
  final _aniosCtrl = TextEditingController();
  
  /// Controlador del campo de tarifa de consulta.
  final _tarifaCtrl = TextEditingController();
  
  /// Controlador del campo de biografía profesional.
  final _sobreTiCtrl = TextEditingController();

  // ==================== PASO 3: DOCUMENTOS ====================
  /// Ruta del documento de cédula de ciudadanía.
  String? _docCedula;
  
  /// Ruta del documento de tarjeta profesional.
  String? _docTarjeta;
  
  /// Ruta del documento de certificado SIRNA.
  String? _docSirna;
  
  /// Ruta del documento de diploma de pregrado.
  String? _docDiploma;
  
  /// Ruta del documento de certificado de antecedentes disciplinarios.
  String? _docAntecedentes;

  /// Instancia del controlador de autenticación.
  final _authController = AuthController();
  
  /// Indicador de estado de carga durante el proceso de registro.
  bool _isLoading = false;
  /// Paso 3: del Formulario.
  /// Primero se abre un diálogo de selector de fecha nativo, permitiendo elegir entre
  /// 1900 y la fecha actual. La fecha seleccionada se formatea a YYYY-MM-DD.
  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(data: AppTheme.lightTheme, child: child!),
    );
    if (picked != null) {
      setState(() => _fechaCtrl.text = DateFormat('yyyy-MM-dd').format(picked));
    }
  }
  /// Luego se abre el selector de galería para que el usuario elija una foto de perfil.
  /// Utiliza el paquete image_picker para acceder a la galería del dispositivo
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _fotoPerfil = image.path);
    }
  }
  /// Luego se abre el selector de archivos para que el usuario cargue documentos PDF.
  /// Se utiliza el paquete file_picker para permitir seleccionar archivos PDF.
  Future<void> _pickDocument(int docIndex) async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() {
        switch (docIndex) {
          case 1: _docCedula = result.files.single.path; break;
          case 2: _docTarjeta = result.files.single.path; break;
          case 3: _docSirna = result.files.single.path; break;
          case 4: _docDiploma = result.files.single.path; break;
          case 5: _docAntecedentes = result.files.single.path; break;
        }
      });
    }
  }
  /// Luego se valida que un número telefónico sea un celular colombiano válido.
  /// Verificando que:
  /// - El número contenga exactamente 10 dígitos después de remover caracteres especiales.
  /// - El número comience con el dígito 3 (indicativo de celular en Colombia).
  bool _isValidColombianoPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^\d]'), ''); // Se remueven los espacios, dejando solo dígitos
    return cleaned.length == 10 && cleaned.startsWith('3');
  }

  /// Procesa el registro final del abogado en el sistema.
  /// 
  /// Valida que todos los documentos obligatorios hayan sido cargados,
  /// construye un objeto Abogado con toda la información recopilada en los
  /// tres pasos, y solicita al controlador de autenticación que lo registre.
  /// 
  /// Los abogados registrados quedan en estado "No verificado" hasta que el
  /// administrador revise su documentación y apruebe la cuenta.
  /// 
  /// Si el registro es exitoso, muestra un diálogo informando que la cuenta
  /// está en revisión. Si falla, muestra un mensaje de error.
  void _registrar() async {
    // Validar que todos los documentos obligatorios estén presentes
    if (_docCedula == null || _docTarjeta == null || _docSirna == null || _docAntecedentes == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sube todos los documentos obligatorios')));
      return;
    }

    setState(() => _isLoading = true);

    // Crear objeto Abogado con todos los datos recopilados
    final abogado = Abogado(
      nombres: _nombresCtrl.text.trim(),
      apellidos: _apellidosCtrl.text.trim(),
      fechaNacimiento: _fechaCtrl.text.trim(),
      correo: _correoCtrl.text.trim(),
      contrasena: _passCtrl.text,
      fotoPerfil: _fotoPerfil,
      numeroTelefonico: _telefonoCtrl.text.trim(),
      especialidad: _especialidad,
      anosExperiencia: int.tryParse(_aniosCtrl.text) ?? 0,
      tarifa: _tarifaCtrl.text,
      sobreTi: _sobreTiCtrl.text,
      docCedula: _docCedula,
      docTarjetaProfesional: _docTarjeta,
      docSirna: _docSirna,
      docDiploma: _docDiploma,
      docAntecedentes: _docAntecedentes,
    );

    // Enviar el registro al controlador de autenticación
    final success = await _authController.registerAbogado(abogado);
    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      // Mostrar diálogo de éxito informando que está en revisión
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Registro exitoso'),
          content: const Text('Tu cuenta está en revisión. Te notificaremos cuando sea aprobada.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Aceptar'),
            )
          ],
        ),
      );
    } else {
      if (!mounted) return;
      // Mostrar mensaje de error (generalmente correo duplicado)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: El correo podría estar registrado')));
    }
  }

  /// Construye un elemento de lista para un documento cargable.
  /// 
  /// Muestra el título del documento, estado de carga, e icono de acción
  /// para permitir cargarlo. Si es requerido, añade un asterisco (*) al título.
  /// 
  /// Parámetros:
  ///   - [title]: Nombre descriptivo del documento.
  ///   - [path]: Ruta del documento (null si no está cargado).
  ///   - [onTap]: Función callback al presionar el botón de carga.
  ///   - [isRequired]: Indica si el documento es obligatorio (por defecto false).
  /// 
  /// Retorna:
  ///   - Widget ListTile con la información del documento.
  Widget _buildDocItem(String title, String? path, VoidCallback onTap, {bool isRequired = false}) {
    return ListTile(
      title: Text(title + (isRequired ? ' *' : '')),
      subtitle: Text(path != null ? 'Documento adjuntado' : 'Sin archivo', style: TextStyle(color: path != null ? Colors.green : Colors.grey)),
      trailing: IconButton(
        icon: const Icon(Icons.upload_file),
        onPressed: onTap,
      ),
    );
  }

  /// Construye la interfaz de usuario del formulario de registro.
  /// 
  /// Retorna un Scaffold con un widget Stepper que contiene tres pasos
  /// secuenciales para completar el registro del abogado.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Abogado')),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0) {
            if (_formKey1.currentState!.validate() && _passCtrl.text == _confirmPassCtrl.text) {
              setState(() => _currentStep += 1);
            } else if (_passCtrl.text != _confirmPassCtrl.text) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Las contraseñas no coinciden')));
            }
          } else if (_currentStep == 1) {
            if (_formKey2.currentState!.validate() && _especialidad != null && _telefonoCtrl.text.isNotEmpty) {
              if (!_isValidColombianoPhone(_telefonoCtrl.text)) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa un número celular colombiano válido (10 dígitos, comenzando con 3)')));
              } else {
                setState(() => _currentStep += 1);
              }
            } else if (_especialidad == null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona una especialidad')));
            } else if (_telefonoCtrl.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa tu número telefónico')));
            }
          } else {
            _registrar();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          } else {
            Navigator.pop(context);
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: _currentStep == 2 ? 'Finalizar' : 'Continuar',
                    isLoading: _isLoading,
                    onPressed: details.onStepContinue!,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Volver',
                    isOutlined: true,
                    onPressed: details.onStepCancel!,
                  ),
                )
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Datos Personales'),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKey1,
              child: Column(
                children: [
                  CustomTextField(hintText: 'Nombres', controller: _nombresCtrl),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Apellidos', controller: _apellidosCtrl),
                  const SizedBox(height: 16),
                  CustomTextField(
                    hintText: 'Fecha de Nacimiento',
                    controller: _fechaCtrl,
                    readOnly: true,
                    onTap: _selectDate,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Correo', controller: _correoCtrl, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Contraseña', controller: _passCtrl, isPassword: true),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Confirmar Contraseña', controller: _confirmPassCtrl, isPassword: true),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Información Profesional'),
            isActive: _currentStep >= 1,
            content: Form(
              key: _formKey2,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey.shade300,
                      child: _fotoPerfil == null ? const Icon(Icons.add_a_photo, size: 40) : const Icon(Icons.check, color: Colors.green, size: 40),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    hintText: 'Número telefónico *',
                    controller: _telefonoCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Especialidad'
                    ),
                    initialValue: _especialidad,
                    items: _especialidades.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) => setState(() => _especialidad = val),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Años de experiencia', controller: _aniosCtrl, keyboardType: TextInputType.number),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Tarifa (Ej: \$150.000 COP/h)', controller: _tarifaCtrl),
                  const SizedBox(height: 16),
                  CustomTextField(hintText: 'Sobre ti (Max 300 caract.)', controller: _sobreTiCtrl, maxLines: 4),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Documentación'),
            isActive: _currentStep >= 2,
            content: Column(
              children: [
                _buildDocItem('Cédula de ciudadanía', _docCedula, () => _pickDocument(1), isRequired: true),
                _buildDocItem('Tarjeta profesional', _docTarjeta, () => _pickDocument(2), isRequired: true),
                _buildDocItem('Certificado SIRNA', _docSirna, () => _pickDocument(3), isRequired: true),
                _buildDocItem('Diploma pregrado (recomendado)', _docDiploma, () => _pickDocument(4)),
                _buildDocItem('Antecedentes Disciplinarios', _docAntecedentes, () => _pickDocument(5), isRequired: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
