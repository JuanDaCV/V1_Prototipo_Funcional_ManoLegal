/// ============================================================================
/// ARCHIVO: login_screen.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Pantalla de autenticación principal de la aplicación. Permite a usuarios
/// registrados iniciar sesión con sus credenciales (correo y contraseña).
/// Valida las credenciales contra el controlador de autenticación y, si son
/// válidas, navega al dashboard correspondiente según el tipo de usuario
/// (cliente, abogado o administrador).
/// ============================================================================

import 'package:flutter/material.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../../controllers/auth_controller.dart';
import 'pre_register_screen.dart';
import '../dashboards/cliente_dashboard.dart';
import '../dashboards/abogado_dashboard.dart';
import '../dashboards/admin_dashboard.dart';

/// Widget para la pantalla de inicio de sesión de la aplicación.
/// 
/// Este widget es la puerta de entrada principal al sistema y proporciona
/// una interfaz para que usuarios autenticados accedan a sus cuentas.
/// Incluye campos de entrada para correo y contraseña, así como un enlace
/// para navegar al flujo de registro de nuevos usuarios.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Estado de la pantalla de inicio de sesión.
class _LoginScreenState extends State<LoginScreen> {
  /// Controlador para el campo de entrada de correo electrónico.
  final _correoCtrl = TextEditingController();
  
  /// Controlador para el campo de entrada de contraseña.
  final _passCtrl = TextEditingController();
  
  /// Instancia del controlador de autenticación para validar credenciales.
  final _authController = AuthController();
  
  /// Indicador de estado de carga durante el proceso de validación.
  bool _isLoading = false;

  /// Procesa el intento de inicio de sesión del usuario.
  /// 
  /// Valida que los campos de correo y contraseña no estén vacíos, luego
  /// solicita al controlador de autenticación que verifique las credenciales.
  /// Si son válidas, navega al dashboard correspondiente al tipo de usuario
  /// (cliente, abogado o administrador). Si las credenciales son inválidas,
  /// muestra un mensaje de error.
  /// 
  /// Utiliza setState para actualizar el indicador de carga durante el
  /// proceso asincrónico, y valida que el widget siga siendo válido antes
  /// de realizar la navegación (usando el atributo 'mounted').
  void _login() async {
    // Validar que ambos campos tengan contenido
    if (_correoCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Llena todos los campos')));
      return;
    }
    
    // Indicar que se inició el proceso de validación
    setState(() => _isLoading = true);

    // Realizar la consulta de autenticación con las credenciales ingresadas
    final result = await _authController.login(
      _correoCtrl.text.trim(),
      _passCtrl.text,
    );

    // Finalizar el estado de carga
    setState(() => _isLoading = false);

    if (result != null) {
      // Verificar que el widget siga siendo válido antes de usar
      if (!mounted) return;
      
      // Navegar al dashboard correspondiente según el tipo de usuario
      if (result['tipo'] == 'cliente') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ClienteDashboard(cliente: result['datos']),
          ),
        );
      } else if (result['tipo'] == 'abogado') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AbogadoDashboard(abogado: result['datos']),
          ),
        );
      } else {
        // Tipo 'admin'
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboard()),
        );
      }
    } else {
      // Mostrar mensaje de error si las credenciales son inválidas
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Credenciales incorrectas')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Bienvenido!!',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'Encuentra la asesoría legal que necesitas de forma fácil y segura.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 40),
            Image.asset(
              'assets/images/STARTUP 9.png',
              width: 250,
              height: 250,
            ),
            const SizedBox(height: 40),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Inicia sesión',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              hintText: 'ingresa tu correo electrónico',
              controller: _correoCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              hintText: 'ingresa tu contraseña',
              controller: _passCtrl,
              isPassword: true,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 170,
              child: CustomButton(
                text: 'Iniciar sesión',
                isLoading: _isLoading,
                onPressed: _login,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('¿No tienes una cuenta? '),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PreRegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Regístrate',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
