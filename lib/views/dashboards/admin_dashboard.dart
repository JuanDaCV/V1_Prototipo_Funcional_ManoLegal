/// ============================================================================
/// ARCHIVO: admin_dashboard.dart
/// CAPA MVC: Vista (View)
/// 
/// DESCRIPCIÓN:
/// Panel de administración de la plataforma. Proporciona una vista tabular
/// de todos los clientes y abogados registrados, permitiendo gestionar la
/// verificación de profesionales legales. El administrador puede revisar
/// documentación y aprobar o rechazar solicitudes de registro de abogados.
/// ============================================================================

import 'package:flutter/material.dart';
import '../../controllers/auth_controller.dart';
import '../../models/abogado_model.dart';
import '../../models/cliente_model.dart';
import '../theme/app_theme.dart';

/// Widget principal del panel de administración.
/// 
/// Presenta una interfaz para que el administrador visualice y gestione
/// toda la información de usuarios (clientes y abogados) en el sistema.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

/// Estado del panel de administración.
/// 
/// Gestiona la carga de datos de clientes y abogados, y proporciona
/// funcionalidad para cambiar el estado de verificación de profesionales.
class _AdminDashboardState extends State<AdminDashboard> {
  /// Instancia del controlador de autenticación para acceder a datos de usuarios.
  final _authController = AuthController();
  
  /// Future que carga todos los datos iniciales (clientes y abogados).
  late Future<void> _loadFuture;
  
  /// Lista de clientes registrados en el sistema.
  List<Cliente> _clientes = [];
  
  /// Lista de abogados registrados en el sistema.
  List<Abogado> _abogados = [];
  
  /// Indicador de estado de carga durante operaciones de actualización.
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadData();
  }

  /// Carga todos los clientes y abogados del sistema.
  /// 
  /// Consulta el controlador de autenticación para obtener las listas
  /// completas de clientes y abogados, y las almacena en el estado local.
  Future<void> _loadData() async {
    final clientes = await _authController.getAllClientes();
    final abogados = await _authController.getAllAbogados();
    setState(() {
      _clientes = clientes;
      _abogados = abogados;
    });
  }

  /// Alterna el estado de verificación de un abogado.
  /// 
  /// Cambia el estado de verificación del abogado en la base de datos.
  /// Si estaba no verificado, lo verifica, y viceversa. Esta función es
  /// esencial para la aprobación de nuevos abogados en la plataforma.
  /// 
  /// Parámetros:
  ///   - [abogado]: Objeto del abogado cuyo estado se desea cambiar.
  Future<void> _toggleVerification(Abogado abogado) async {
    setState(() => _isLoading = true);
    
    // Llamar al controlador para actualizar el estado de verificación
    final success = await _authController.updateAbogadoVerification(
      abogado.id!,
      !abogado.verificado,
    );
    
    if (success) {
      // Actualizar el estado local del abogado
      setState(() {
        abogado.estadoVerificado = (!abogado.verificado).toString();
      });
    }
    
    setState(() => _isLoading = false);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar la verificación')),
      );
    }
  }

  /// Se Construye una tabla con el listado de clientes registrados.
  /// 
  /// Muestra información básica de cada cliente en formato tabular:
  /// ID, nombre completo, correo electrónico, y fecha de nacimiento.
  /// 
  /// Retorna:
  ///   - Widget SingleChildScrollView con DataTable si hay clientes.
  ///   - Text indicando que no hay clientes si la lista está vacía.
  Widget _buildClientesTable() {
    if (_clientes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No hay clientes registrados aún.'),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Nombre')),
          DataColumn(label: Text('Correo')),
          DataColumn(label: Text('Nacimiento')),
        ],
        rows: _clientes.map((cliente) {
          return DataRow(
            cells: [
              DataCell(Text(cliente.id?.toString() ?? '-')),
              DataCell(Text('${cliente.nombres} ${cliente.apellidos}')),
              DataCell(Text(cliente.correo)),
              DataCell(Text(cliente.fechaNacimiento)),
            ],
          );
        }).toList(),
      ),
    );
  }

  /// Se Construye una tabla con el listado de abogados y control de verificación.
  /// Muestra información detallada de cada abogado: ID, nombre completo,
  /// correo, especialidad, estado de verificación, documentos cargados, y
  /// botón de acción para cambiar el estado de verificación.
  /// 
  /// Retorna:
  ///   - Widget SingleChildScrollView con DataTable si hay abogados.
  ///   - Text indicando que no hay abogados si la lista está vacía.
  Widget _buildAbogadosTable() {
    if (_abogados.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No hay abogados registrados aún.'),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Nombre')),
          DataColumn(label: Text('Correo')),
          DataColumn(label: Text('Especialidad')),
          DataColumn(label: Text('Verificado')),
          DataColumn(label: Text('Documentos')),
          DataColumn(label: Text('Acción')),
        ],
        rows: _abogados.map((abogado) {
          return DataRow(
            cells: [
              DataCell(Text(abogado.id?.toString() ?? '-')),
              DataCell(Text('${abogado.nombres} ${abogado.apellidos}')),
              DataCell(Text(abogado.correo)),
              DataCell(Text(abogado.especialidad ?? '-')),
              DataCell(Text(abogado.verificadoLabel)),
              DataCell(Text(abogado.documentosResumen)),
              // Aqui esta elBotón de acción para cambiar estado de verificación
              DataCell(
                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () => _toggleVerification(abogado),
                  child: Text(
                    abogado.verificado ? 'Quitar verificación' : 'Verificar',
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel de Administrador')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: AppTheme.primaryColor),
              child: Text(
                'Administrador',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            // Opción de cierre de sesión
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Cerrar sesión'),
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false);
              },
            ),
          ],
        ),
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                // Sección de clientes registrados
                const Text(
                  'Clientes registrados',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildClientesTable(),
                const SizedBox(height: 24),
                
                // Sección de abogados registrados
                const Text(
                  'Abogados registrados',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildAbogadosTable(),
                
                // Indicador de carga durante actualización
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
