/// ============================================================================
/// ARCHIVO: pre_register_screen.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Pantalla de selección de perfil durante el proceso de registro. Permite que
/// nuevos usuarios elijan si desean registrarse como cliente o como profesional
/// legal (abogado). Presenta una interfaz visual clara con dos opciones de 
/// registro, cada una con su respectiva navegación.
/// ============================================================================

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'register_cliente_screen.dart';
import 'register_abogado_screen.dart';

/// Pantalla de pre-registro que permite seleccionar el tipo de perfil.
/// 
/// Este widget es un paso preliminar del proceso de registro que permite a los
/// usuarios nuevos elegir qué tipo de cuenta desean crear: cliente o abogado.
/// Cada opción conduce a un formulario de registro específico adaptado a los
/// requisitos de cada tipo de usuario.
class PreRegisterScreen extends StatelessWidget {
  const PreRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Image.asset('assets/images/Rol_Cliente-Abogado.png'),
                Positioned(
                  top: 20, left: 10,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Elige tu perfil',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const Text(
              'Según tu perfil, te solicitaremos la información necesaria para crear y verificar tu cuenta.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botón para registrarse como cliente
                SizedBox(
                  width: 150,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.black, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterClienteScreen()));
                    },
                    child: const Text('Cliente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 20),
                // Botón para registrarse como abogado
                SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterAbogadoScreen()));
                    },
                    child: const Text('Abogado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Ya tengo una cuenta. '),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Iniciar Sesión',
                    style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
