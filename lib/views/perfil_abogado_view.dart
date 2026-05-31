import 'package:flutter/material.dart';
import '../models/abogado_model.dart';
import 'theme/app_theme.dart';

/// Vista del perfil del abogado que permite visualizar y editar información personal.
/// 
/// [PerfilAbogadoView] es un widget que muestra la información completa del perfil
/// de un abogado, incluyendo:
/// - Foto y portada de perfil
/// - Información básica (nombre, especialidad, experiencia)
/// - Estado de verificación
/// - Sección editable de biografía (máximo 500 caracteres)
/// 
/// Características principales:
/// - Edición de biografía en tiempo real
/// - Validación de caracteres
/// - Interfaz intuitiva con tema personalizado
/// - Manejo de errores en carga de imágenes
class PerfilAbogadoView extends StatefulWidget {
  /// Modelo del abogado cuyo perfil se va a mostrar
  final Abogado abogado;

  const PerfilAbogadoView({super.key, required this.abogado});

  @override
  State<PerfilAbogadoView> createState() => _PerfilAbogadoViewState();
}

/// Estado de [PerfilAbogadoView] que maneja la lógica de edición y persistencia
/// de la biografía del abogado.
class _PerfilAbogadoViewState extends State<PerfilAbogadoView> {
  /// Instancia del modelo del abogado que se está editando
  late Abogado _abogado;
  
  /// Controlador del campo de texto para la biografía
  late TextEditingController _bioController;
  
  /// Indica si la sección de biografía está en modo edición
  bool _isEditingBio = false;
  
  /// Indica si se está guardando la biografía (para mostrar indicador de progreso)
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _abogado = widget.abogado;
    _bioController = TextEditingController(text: _abogado.sobreTi ?? '');
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  /// Guarda la biografía del abogado después de validarla.
  /// Realiza el siguiente flujo:
  /// - Verifica que el texto no esté vacío
  /// - Verifica que no exceda 500 caracteres
  /// - Muestra mensajes de error si no cumple validaciones
  /// Después del guardado exitoso, oculta la interfaz de edición
  /// y muestra un mensaje de confirmación al usuario.
  Future<void> _saveBio() async {
    if (_bioController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La biografía no puede estar vacía')),
      );
      return;
    }

    if (_bioController.text.length > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La biografía no puede exceder 500 caracteres')),
      );
      return;
    }

    setState(() => _isSaving = true);

    //Esto actualiza el modelo localmente
    _abogado.sobreTi = _bioController.text;

    // Aquí se llama para actualizar en la base de datos
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isEditingBio = false;
      _isSaving = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biografía actualizada exitosamente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Imagen de portada
            Container(
              height: 200,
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
              child: Center(
                child: Icon(
                  Icons.gavel,
                  size: 80,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ),

            // Foto de perfil superpuesta
            Transform.translate(
              offset: const Offset(0, -50),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: AppTheme.accentColor,
                child: _abogado.fotoPerfil != null && _abogado.fotoPerfil!.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          _abogado.fotoPerfil!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.white,
                      ),
              ),
            ),

            // Información básica
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // Nombre completo
                  Text(
                    '${_abogado.nombres} ${_abogado.apellidos}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Estado de verificación
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _abogado.verificado
                          ? Colors.green.shade100
                          : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _abogado.verificado
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _abogado.verificado
                              ? Icons.check_circle
                              : Icons.info,
                          size: 16,
                          color: _abogado.verificado
                              ? Colors.green
                              : Colors.orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _abogado.verificadoLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _abogado.verificado
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta de información
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildInfoRow('Correo', _abogado.correo),
                          const Divider(),
                          _buildInfoRow(
                            'Especialidad',
                            _abogado.especialidad ?? 'No especificada',
                          ),
                          const Divider(),
                          _buildInfoRow(
                            'Experiencia',
                            _abogado.anosExperiencia != null
                                ? '${_abogado.anosExperiencia} años'
                                : 'No especificada',
                          ),
                          if (_abogado.tarifa != null) ...[
                            const Divider(),
                            _buildInfoRow('Tarifa', _abogado.tarifa!),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sección de biografía
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Biografía',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (!_isEditingBio)
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _isEditingBio = true);
                            },
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Editar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Campo de biografía
                  if (_isEditingBio)
                    Column(
                      children: [
                        TextField(
                          controller: _bioController,
                          maxLines: 5,
                          maxLength: 500,
                          decoration: InputDecoration(
                            hintText: 'Cuéntanos sobre ti, tu experiencia y especialidades...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryColor,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: _isSaving
                                  ? null
                                  : () {
                                      _bioController.text =
                                          _abogado.sobreTi ?? '';
                                      setState(() => _isEditingBio = false);
                                    },
                              child: const Text('Cancelar'),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _isSaving ? null : _saveBio,
                              icon: _isSaving
                                  ? const SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save, size: 16),
                              label: const Text('Guardar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _abogado.sobreTi ?? 'Sin biografía aún. ¡Cuéntanos sobre ti!',
                        style: TextStyle(
                          fontSize: 14,
                          color: _abogado.sobreTi != null
                              ? Colors.black87
                              : Colors.grey,
                          height: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Construye una fila de información con etiqueta y valor.
  /// 
  /// Parámetros:
  /// - [label]: Etiqueta descriptiva (ej: 'Correo', 'Especialidad')
  /// - [value]: Valor a mostrar
  /// 
  /// Retorna un widget que dispone el label en 2/5 del ancho
  /// y el valor en 3/5 del ancho.
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
