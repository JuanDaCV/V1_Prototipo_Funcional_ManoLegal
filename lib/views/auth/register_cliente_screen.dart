/// ============================================================================
/// ARCHIVO: register_cliente_screen.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Formulario de registro para nuevos usuarios clientes. Recopila datos 
/// personales básicos (nombres, apellidos, fecha de nacimiento, correo y
/// contraseña) mediante un formulario validado. Incluye selector de fecha
/// personalizado y validación de confirmación de contraseña antes del registro.
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../../controllers/auth_controller.dart';
import '../../models/cliente_model.dart';
import '../theme/app_theme.dart';

/// Widget para el registro de nuevos usuarios clientes.
/// 
/// Proporciona una interfaz de formulario para que nuevos usuarios clientes
/// se registren en la plataforma. Incluye validación de campos, selector de
/// fecha de nacimiento, y verificación de que las contraseñas coincidan.
class RegisterClienteScreen extends StatefulWidget {
  const RegisterClienteScreen({super.key});

  @override
  State<RegisterClienteScreen> createState() => _RegisterClienteScreenState();
}

/// Estado del formulario de registro de cliente.
/// 
/// Gestiona el estado del formulario, incluyendo validación de campos,
/// selección de fecha, y comunicación con el controlador de autenticación
/// para completar el registro.
class _RegisterClienteScreenState extends State<RegisterClienteScreen> {
  /// Clave global del formulario para validación general.
  final _formKey = GlobalKey<FormState>();
  
  /// Controlador del campo de entrada de nombres.
  final _nombresCtrl = TextEditingController();
  
  /// Controlador del campo de entrada de apellidos.
  final _apellidosCtrl = TextEditingController();
  
  /// Controlador del campo de entrada de fecha de nacimiento.
  final _fechaCtrl = TextEditingController();
  
  /// Controlador del campo de entrada de correo electrónico.
  final _correoCtrl = TextEditingController();
  
  /// Controlador del campo de entrada de contraseña.
  final _passCtrl = TextEditingController();
  
  /// Controlador del campo de confirmación de contraseña.
  final _confirmPassCtrl = TextEditingController();

  /// Instancia del controlador de autenticación para procesar el registro.
  final _authController = AuthController();
  
  /// Indicador de estado de carga durante el proceso de registro.
  bool _isLoading = false;

  /// Muestra un selector de fecha para que el usuario elija su fecha de nacimiento.
  /// 
  /// Abre un diálogo de selector de fecha nativo del sistema operativo,
  /// permitiendo al usuario elegir su fecha de nacimiento dentro del rango
  /// permitido (entre 1900 y la fecha actual). La fecha seleccionada se
  /// formatea a YYYY-MM-DD y se asigna al controlador correspondiente.
  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: AppTheme.lightTheme,
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _fechaCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Procesa el registro de un nuevo cliente en el sistema.
  /// 
  /// Valida que el formulario sea correcto, verifica que las contraseñas coincidan,
  /// Luego construye un objeto Cliente con los datos ingresados, y
  /// solicita al controlador de autenticación que lo registre en la base de datos.
  /// 
  /// Si el registro es exitoso, muestra un mensaje de confirmación y retorna
  /// a la pantalla de login. Si falla (típicamente por correo duplicado),
  /// muestra un mensaje de error.
  void _registrar() async {
    // Validar que el formulario sea correcto según las reglas definidas
    if (!_formKey.currentState!.validate()) return;
    
    // Validar que ambas contraseñas sean idénticas
    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Las contraseñas no coinciden')));
      return;
    }
    
    // Iniciar el estado de carga
    setState(() => _isLoading = true);
    
    // Crear objeto Cliente con los datos del formulario
    final cliente = Cliente(
      nombres: _nombresCtrl.text.trim(),
      apellidos: _apellidosCtrl.text.trim(),
      fechaNacimiento: _fechaCtrl.text.trim(),
      correo: _correoCtrl.text.trim(),
      contrasena: _passCtrl.text,
    );

    // Enviar el registro al controlador de autenticación
    final success = await _authController.registerCliente(cliente);
    
    // Finalizar el estado de carga
    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registro exitoso')));
      // Regresar a la pantalla de login
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      if (!mounted) return;
      // Mostrar mensaje de error (generalmente correo duplicado)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: El correo ya podría estar registrado')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Cliente')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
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
              CustomTextField(hintText: 'Correo electrónico', controller: _correoCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              CustomTextField(hintText: 'Contraseña', controller: _passCtrl, isPassword: true),
              const SizedBox(height: 16),
              CustomTextField(hintText: 'Confirmar Contraseña', controller: _confirmPassCtrl, isPassword: true),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Registrarme',
                  isLoading: _isLoading,
                  onPressed: _registrar,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
