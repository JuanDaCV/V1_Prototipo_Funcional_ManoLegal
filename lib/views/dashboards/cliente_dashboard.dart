/// ============================================================================
/// ARCHIVO: cliente_dashboard.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Dashboard principal para usuarios clientes. Muestra un banner de bienvenida,
/// un listado de abogados verificados disponibles para consulta, y proporciona
/// navegación a detalles de cada abogado. Incluye menú lateral (drawer) con
/// opciones de navegación y cierre de sesión.
/// ============================================================================

import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../models/abogado_model.dart';
import '../../models/cliente_model.dart';
import '../abogado_detalle_view.dart';
import '../theme/app_theme.dart';

/// Widget principal del dashboard de clientes.
/// 
/// Presenta la interfaz principal que ve un cliente después de iniciar sesión.
/// Muestra un listado dinámico de abogados disponibles y permite acceder a
/// los detalles de cada profesional legal.
class ClienteDashboard extends StatefulWidget {
  /// Datos del cliente autenticado.
  final Cliente cliente;
  
  const ClienteDashboard({super.key, required this.cliente});

  @override
  State<ClienteDashboard> createState() => _ClienteDashboardState();
}

/// Estado del dashboard de cliente.
/// 
/// Gestiona la carga de la lista de abogados disponibles verificados y
/// proporciona la interfaz para consultar sus detalles.
class _ClienteDashboardState extends State<ClienteDashboard> {
  /// Instancia del controlador de autenticación para acceder a datos de abogados.
  final _authController = AuthController();
  
  /// Future que carga la lista de abogados disponibles.
  /// Se ejecuta una sola vez durante initState para optimizar el rendimiento.
  late Future<List<Abogado>> _abogadosFuture;

  @override
  void initState() {
    super.initState();
    // Primero se Carga la lista de abogados al inicializar el widget
    _abogadosFuture = _authController.getAllAbogados();
  }
  /// Se Navega a la pantalla de detalles de un abogado específico.
  /// Y se abre una nueva ruta que muestra la información completa y perfil
  /// del abogado seleccionado.
  /// Parámetros:
  ///   - [abogado]: Es una instancia tipo {Objeto} del abogado cuyo detalle se desea ver.
  void _navigateToDetalle(Abogado abogado) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AbogadoDetalleView(abogado: abogado),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Cliente')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Encabezado del drawer con información del cliente
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.primaryColor),
              accountName: Text(
                '${widget.cliente.nombres} ${widget.cliente.apellidos}',
              ),
              accountEmail: Text(widget.cliente.correo),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppTheme.accentColor,
                child: Icon(Icons.person, color: Colors.white, size: 30),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Buscar Abogados'),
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
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false);
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner de bienvenida
            Container(
              height: MediaQuery.of(context).size.height * 0.4,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryColor.withValues(alpha: 0.7),
                  ],
                ),
              ),
              child: ClipRRect(
                child: Image.asset(
                  'assets/images/ImgBienvenidaCliente2.png',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.image,
                            size: 100,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'InsertaLaimagen.png',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            // Mensaje de bienvenida
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bienvenido a ManoLegal',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explora nuestros abogados disponibles y encuentra el mejor profesional para ti',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Título de sección de abogados disponibles
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: const Text(
                'Abogados Disponibles',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            // Lista de abogados con manejo de estados de carga
            FutureBuilder<List<Abogado>>(
              future: _abogadosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  // Mostrar indicador de carga mientras se obtienen los datos
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                  // Mostrar mensaje si no hay abogados disponibles
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No hay abogados disponibles en este momento',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }

                final abogados = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: abogados.map((abogado) {
                      return _buildAbogadoCard(abogado);
                    }).toList(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Construye una tarjeta visual para mostrar información resumida de un abogado.
  /// 
  /// Presenta un resumen visual del perfil del abogado con su nombre, especialidad,
  /// años de experiencia, e icono de navegación. Al presionar la tarjeta, navega
  /// a la pantalla de detalles del abogado.
  /// 
  /// Parámetros:
  ///   - [abogado]: Objeto del abogado a mostrar.
  /// 
  /// Retorna:
  ///   - Widget Card con la información del abogado.
  Widget _buildAbogadoCard(Abogado abogado) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _navigateToDetalle(abogado),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icono de perfil (placeholder)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person,
                  size: 40,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),

              // Información del abogado
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nombre completo
                    Text(
                      '${abogado.nombres} ${abogado.apellidos}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Especialidad en etiqueta distintiva
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        abogado.especialidad ?? 'Especialidad no especificada',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Años de experiencia si está disponible
                    if (abogado.anosExperiencia != null)
                      Text(
                        '${abogado.anosExperiencia} años de experiencia',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Icono de navegación hacia la derecha
              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: AppTheme.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
