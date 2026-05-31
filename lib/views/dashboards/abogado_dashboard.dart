/// ============================================================================
/// ARCHIVO: abogado_dashboard.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Dashboard principal para abogados. Muestra mensaje de bienvenida, estado de
/// verificación de la cuenta, acceso al perfil profesional y opciones de 
/// navegación a funcionalidades futuras (solicitudes de casos, agenda). 
/// Incluye menú lateral con opciones de navegación y cierre de sesión.
/// ============================================================================

import 'package:flutter/material.dart';
import '../../models/abogado_model.dart';
import '../perfil_abogado_view.dart';
import '../theme/app_theme.dart';

/// Widget principal del dashboard de abogados.
/// 
/// Proporciona la interfaz principal que ve un profesional legal después de
/// iniciar sesión. Muestra su estado de verificación, acceso a edición de perfil,
/// y accesos rápidos a funcionalidades planificadas.
class AbogadoDashboard extends StatelessWidget {
  /// Datos del abogado autenticado.
  final Abogado abogado;
  
  const AbogadoDashboard({super.key, required this.abogado});

  /// Navega a la pantalla de perfil del abogado.
  /// 
  /// Abre una nueva ruta que permite al abogado ver y editar su información
  /// profesional, biografía, especialidad, tarifa y otros datos públicos.
  /// 
  /// Parámetros:
  ///   - [context]: Contexto de build para realizar la navegación.
  void _navigateToPerfil(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PerfilAbogadoView(abogado: abogado),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Abogado'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Encabezado del drawer con información del abogado
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.primaryColor),
              accountName: Text('${abogado.nombres} ${abogado.apellidos}'),
              accountEmail: Text(abogado.correo),
              currentAccountPicture: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _navigateToPerfil(context);
                },
                child: const CircleAvatar(
                  backgroundColor: AppTheme.accentColor,
                  child: Icon(Icons.gavel, color: Colors.white, size: 30),
                ),
              ),
            ),
            // Opción de inicio
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            // Opción de perfil profesional
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Mi Perfil'),
              onTap: () {
                Navigator.pop(context);
                _navigateToPerfil(context);
              },
            ),
            // Opción de solicitudes de casos (funcionalidad futura)
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Solicitudes de Casos'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const Divider(),
            // Opción de cierre de sesión
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Cerrar Sesión'),
              onTap: () {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saludo personalizado
            Text(
              '¡Bienvenido, ${abogado.nombres}!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            // Indicador visual del estado de verificación
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                // Color diferente según estado: verde si verificado, naranja si no
                color: abogado.verificado
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    abogado.verificado
                        ? Icons.check_circle
                        : Icons.info,
                    size: 18,
                    color: abogado.verificado
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Estado: ${abogado.verificadoLabel}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: abogado.verificado
                          ? Colors.green.shade800
                          : Colors.orange.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Tarjeta de acceso rápido al perfil profesional
            Card(
              elevation: 4,
              child: InkWell(
                onTap: () => _navigateToPerfil(context),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      // Icono decorativo
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          size: 32,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Información y descripción
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ver Mi Perfil',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Edita tu biografía y revisa tu información',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Icono de navegación
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Sección de funcionalidades próximas
            const Text(
              'Próximamente',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildMenuCard(
                    icon: Icons.message_outlined,
                    title: 'Solicitudes',
                    color: Colors.blue,
                  ),
                  _buildMenuCard(
                    icon: Icons.calendar_today_outlined,
                    title: 'Agenda',
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una tarjeta de menú para funcionalidades futuras.
  /// 
  /// Muestra un ícono y título de una característica que se encuentra en 
  /// desarrollo. Las tarjetas se utilizan en un grid para organizar opciones
  /// de manera visual.
  /// 
  /// Parámetros:
  ///   - [icon]: Ícono que representa la funcionalidad.
  ///   - [title]: Nombre descriptivo de la funcionalidad.
  ///   - [color]: Color del ícono.
  /// 
  /// Retorna:
  ///   - Widget Card con la tarjeta de menú.
  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
