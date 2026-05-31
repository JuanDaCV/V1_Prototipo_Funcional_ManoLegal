import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/abogado_model.dart';
import 'theme/app_theme.dart';

/// Vista detallada del perfil de un abogado con opciones de contacto.
/// 
/// [AbogadoDetalleView] es un widget que muestra información completa de un abogado
/// con capacidad para contactarlo a través de WhatsApp o correo electrónico.
/// 
/// Características principales:
/// - Interfaz elegante con portada personalizada
/// - Información detallada (correo, experiencia, tarifa, verificación)
/// - Integración con WhatsApp para contacto directo
/// - Integración con cliente de correo
/// - Biografía del abogado
/// - Botones de contacto flotantes en la parte inferior
class AbogadoDetalleView extends StatelessWidget {
  /// Modelo del abogado cuya información se va a mostrar
  final Abogado abogado;

  const AbogadoDetalleView({super.key, required this.abogado});

  /// Abre WhatsApp para iniciar una conversación con el abogado.
  /// 
  /// Realiza los siguientes pasos:
  /// 1. Valida que el abogado tenga número telefónico
  /// 2. Limpia el número (elimina espacios y caracteres especiales)
  /// 3. Agrega el código de país de Colombia (57) si no lo tiene
  /// 4. Intenta abrir la app nativa de WhatsApp
  /// 5. Si no está disponible, abre el link web de WhatsApp
  /// 6. Maneja error sin alerta si no se puede abrir WhatsApp.
  Future<void> _launchWhatsApp() async {
    // Validar que el abogado tenga número telefónico
    if (abogado.numeroTelefonico == null || abogado.numeroTelefonico!.isEmpty) {
      return; // Silenciosamente no hacer nada si no hay número
    }

    // Usar el número del abogado (sin espacios ni caracteres especiales)
    final cleanPhone = abogado.numeroTelefonico!.replaceAll(RegExp(r'[^\d]'), '');
    // Agregar código de país si no lo tiene
    final whatsappNumber = cleanPhone.startsWith('57') ? cleanPhone : '57$cleanPhone';
    const message = 'Hola, me interesa contactar contigo para una consulta legal.';
    final encodedMessage = Uri.encodeComponent(message);
    
    // Esquema nativo - abre WhatsApp directamente como app
    final nativeUrl = Uri.parse('whatsapp://send?phone=$whatsappNumber&text=$encodedMessage');
    // Fallback web por si acaso
    final webUrl = Uri.parse('https://wa.me/$whatsappNumber?text=$encodedMessage');
    
    try {
      if (await canLaunchUrl(nativeUrl)) {
        await launchUrl(nativeUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webUrl)) {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      } else {
        // No se pudo abrir WhatsApp
        return;
      }
    } catch (e) {
      // Error al abrir WhatsApp
      return;
    }
  }

  /// Abre el cliente de correo predeterminado para enviar un email al abogado.
  /// 
  /// Prepara un email con:
  /// - Destinatario: correo del abogado
  /// - Asunto: "Consulta Legal - ManoLegal"
  /// - Cuerpo: Mensaje personalizado con el nombre del abogado
  /// 
  /// Si el cliente de correo no está disponible, maneja el error silenciosamente.
  Future<void> _launchEmail() async {
    // Usar el correo del abogado
    final emailUrl = 'mailto:${abogado.correo}?subject=Consulta Legal - ManoLegal&body=Hola ${abogado.nombres}, me gustaría contactarte para una consulta legal.';
    
    try {
      if (await canLaunchUrl(Uri.parse(emailUrl))) {
        await launchUrl(Uri.parse(emailUrl));
      } else {
        throw 'No se pudo abrir el cliente de correo';
      }
    } catch (e) {
      // Error al abrir correo
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Abogado'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen de portada
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.primaryColor,
                    width: 2,
                  ),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.image,
                      size: 80,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'InsertaLaImagenDelAbogado.png',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Información del abogado
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre
                  Text(
                    '${abogado.nombres} ${abogado.apellidos}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Especialidad
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.primaryColor),
                    ),
                    child: Text(
                      abogado.especialidad ?? 'Especialidad no especificada',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Número telefónico
                  if (abogado.numeroTelefonico != null && abogado.numeroTelefonico!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.phone, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            abogado.numeroTelefonico!,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Información detallada
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            Icons.email,
                            'Correo',
                            abogado.correo,
                          ),
                          const Divider(height: 24),
                          _buildInfoRow(
                            Icons.work,
                            'Experiencia',
                            abogado.anosExperiencia != null
                                ? '${abogado.anosExperiencia} años'
                                : 'No especificada',
                          ),
                          if (abogado.tarifa != null) ...[
                            const Divider(height: 24),
                            _buildInfoRow(
                              Icons.attach_money,
                              'Tarifa',
                              abogado.tarifa!,
                            ),
                          ],
                          const Divider(height: 24),
                          _buildInfoRow(
                            Icons.verified,
                            'Verificación',
                            abogado.verificadoLabel,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Biografía si existe
                  if (abogado.sobreTi != null && abogado.sobreTi!.isNotEmpty) ...[
                    const Text(
                      'Sobre el Abogado',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        abogado.sobreTi!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 100), // Espacio para los botones flotantes
          ],
        ),
      ),

      // Botones flotantes en la parte inferior
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _launchWhatsApp,
                icon: const Icon(Icons.chat),
                label: const Text('WhatsApp'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _launchEmail,
                icon: const Icon(Icons.mail),
                label: const Text('Correo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye una fila de información con icono, etiqueta y valor.
  /// 
  /// Parámetros:
  /// - [icon]: Icono a mostrar a la izquierda
  /// - [label]: Etiqueta descriptiva (ej: 'Correo', 'Experiencia')
  /// - [value]: Valor a mostrar
  /// 
  /// Retorna un widget que dispone el icono, etiqueta y valor
  /// en una estructura vertical para mejor legibilidad.
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
