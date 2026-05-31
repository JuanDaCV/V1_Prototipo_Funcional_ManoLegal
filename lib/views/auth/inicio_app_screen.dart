/// ============================================================================
/// ARCHIVO: inicio_app_screen.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Pantalla de bienvenida inicial de la aplicación. Presenta la identidad visual
/// de la plataforma ManoLegal con una imagen de fondo, descripción del propósito
/// de la aplicación, y un botón de acceso que conduce a la pantalla de login
/// o registro. Esta es la primera pantalla que ve el usuario al abrir la app.
/// ============================================================================

import 'package:flutter/material.dart';
import '../../views/theme/app_theme.dart';
import 'login_screen.dart';

/// Pantalla de inicio y bienvenida de la aplicación ManoLegal.
/// 
/// Este widget presenta la pantalla inicial que los usuarios ven al abrir
/// la aplicación. Incluye la identidad visual de la marca, un mensaje de
/// bienvenida, y un botón para acceder al sistema de autenticación.
/// La pantalla utiliza una imagen de fondo para mejorar el atractivo visual.
class InicioAppScreen extends StatelessWidget {
  const InicioAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Imagen de fondo que cubre toda la pantalla
          Image(
            image: const AssetImage('assets/images/fondoInicio.png'),
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 70),
              child: Column(
                children: [
                  const SizedBox(height: 50),

                  // Nombre de la aplicación
                  const Text(
                    'ManoLegal',
                    style: TextStyle(
                      fontSize: 40,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'ReadexPro',
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Descripción del propósito de la aplicación
                  const Text(
                    'La forma más fácil de contactar abogados, encuentra el tuyo ya!!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'ReadexPro',
                    ),
                  ),

                  // Espaciador flexible que empuja el botón hacia la parte inferior
                  const Spacer(),

                  // Botón de acceso a la aplicación
                  SizedBox(
                    width: 200,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Navegar a la pantalla de login reemplazando esta pantalla
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(
                        'Accede',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'ReadexPro',
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Aviso legal de términos y condiciones
                  const Text(
                    'Al continuar, aceptas los términos y condiciones y la política de privacidad.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
