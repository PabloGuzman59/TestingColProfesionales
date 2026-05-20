import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/api_service.dart';
import '../../../models/defensa_model.dart'; // Para parsear defensas desde historial
import '../../../config/api_config.dart';

class HistorialTab extends StatefulWidget {
  final int profesionalId;

  const HistorialTab({
    super.key,
    required this.profesionalId,
  });

  @override
  State<HistorialTab> createState() => _HistorialTabState();
}

class _HistorialTabState extends State<HistorialTab> {
  List<Map<String, dynamic>> _historial = [];
  bool _isLoading = true;
  final Map<int, bool> _uploadingMap = {};

  @override
  void initState() {
    super.initState();
    _loadHistorial();
  }

  Future<void> _loadHistorial() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Usamos el mismo endpoint que el administrador
      final response = await ApiService.getDefensasHistorial(widget.profesionalId);

      if (!mounted) return;

      if (response['success']) {
        setState(() {
          _historial = List<Map<String, dynamic>>.from(response['historial'] ?? []);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error cargando historial: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _subirConstancia(Map<String, dynamic> defensaHistorial) async {
    // Obtener postulacion_id (si está disponible en el historial)
    final postulacionId = defensaHistorial['postulacion_id'] as int?;
    if (postulacionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar la postulación'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Seleccionar archivo
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result == null) return;

      final file = File(result.files.single.path!);
      final fileExtension = result.files.single.extension?.toLowerCase() ?? '';

      // Validar tamaño (máximo 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('El archivo no debe exceder los 10MB'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Validar formato
      const validExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
      if (!validExtensions.contains(fileExtension)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Formato no válido. Use PDF, JPG o PNG'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Confirmar
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Subir Constancia'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Defensa: ${defensaHistorial['estudiante'] ?? 'N/A'}'),
              const SizedBox(height: 8),
              Text('Archivo: ${result.files.single.name}'),
              const SizedBox(height: 8),
              Text('Tamaño: ${(fileSize / 1024).toStringAsFixed(2)} KB'),
              const SizedBox(height: 16),
              const Text(
                '¿Deseas subir esta constancia?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF041A54),
              ),
              child: const Text('Subir'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() {
        _uploadingMap[postulacionId] = true;
      });

      final response = await ApiService.subirConstancia(postulacionId, file);

      if (mounted) {
        setState(() {
          _uploadingMap[postulacionId] = false;
        });

        if (response['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Constancia subida exitosamente'),
              backgroundColor: Color(0xFF2FC66F),
            ),
          );
          _loadHistorial(); // Recargar para mostrar la constancia
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Error al subir constancia'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error subiendo constancia: $e');
      if (mounted) {
        setState(() {
          _uploadingMap[postulacionId] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _verConstancia(String constanciaUrl) async {
    if (constanciaUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay constancia disponible')),
      );
      return;
    }
    _showFilePreview(context, constanciaUrl);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_historial.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 64, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'No hay defensas completadas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Las defensas aparecerán aquí cuando sean finalizadas',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadHistorial,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _historial.length,
        itemBuilder: (context, index) {
          final defensa = _historial[index];
          return _buildDefensaCard(defensa);
        },
      ),
    );
  }

  Widget _buildDefensaCard(Map<String, dynamic> defensa) {
    final estudiante = defensa['estudiante'] ?? 'N/A';
    final fechaStr = defensa['fecha'] ?? '';
    final hora = defensa['hora'] ?? '';
    final lugar = defensa['lugar'] ?? 'N/A';
    final universidadNombre = defensa['universidad_nombre'] ?? 'N/A';
    final monto = (defensa['monto'] as num?)?.toDouble() ?? 0;
    final estadoPago = defensa['estado_pago'] as String? ?? 'Pendiente';
    final constancia = defensa['constancia_asistencia'] as String?;
    final comprobante = defensa['comprobante'] as String?;
    final postulacionId = defensa['postulacion_id'] as int?;

    final tieneConstancia = constancia != null && constancia.isNotEmpty;
    final tieneComprobante = comprobante != null && comprobante.isNotEmpty;
    final isPagado = estadoPago.toLowerCase() == 'pagado';
    final isUploading = postulacionId != null && (_uploadingMap[postulacionId] == true);

    DateTime? fecha;
    try {
      fecha = DateTime.parse(fechaStr);
    } catch (e) {
      fecha = null;
    }
    final fechaFormateada = fecha != null ? DateFormat('dd/MM/yyyy').format(fecha) : fechaStr;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estudiante,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        defensa['tipo_documento'] ?? 'N/A',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2FC66F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'COMPLETADA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2FC66F),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.calendar_today_outlined, fechaFormateada, hora),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.location_on_outlined, lugar, universidadNombre),
            const SizedBox(height: 16),

            // Sección de pago
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Estado de Pago',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPagado
                              ? const Color(0xFF2FC66F).withOpacity(0.15)
                              : const Color(0xFFFFA500).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isPagado ? 'PAGADO' : 'PENDIENTE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isPagado ? const Color(0xFF2FC66F) : const Color(0xFFFFA500),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (monto > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.attach_money, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text(
                          'Bs. ${monto.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2FC66F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Sección de constancia
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tieneConstancia
                    ? const Color(0xFF2FC66F).withOpacity(0.1)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: tieneConstancia
                      ? const Color(0xFF2FC66F).withOpacity(0.3)
                      : Colors.grey[300]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            tieneConstancia ? Icons.check_circle : Icons.upload_file,
                            size: 18,
                            color: tieneConstancia ? const Color(0xFF2FC66F) : Colors.grey[600],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tieneConstancia ? 'Constancia Subida' : 'Subir Constancia',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: tieneConstancia ? const Color(0xFF2FC66F) : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      if (!tieneConstancia && postulacionId != null)
                        SizedBox(
                          width: 100,
                          child: ElevatedButton(
                            onPressed: isUploading ? null : () => _subirConstancia(defensa),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF041A54),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              isUploading ? 'Subiendo...' : 'Subir',
                              style: const TextStyle(fontSize: 11, color: Colors.white),
                            ),
                          ),
                        )
                      else if (tieneConstancia)
                        GestureDetector(
                          onTap: () => _verConstancia(constancia!),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2FC66F).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF2FC66F)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.visibility, size: 14, color: Color(0xFF2FC66F)),
                                const SizedBox(width: 4),
                                Text(
                                  'Ver',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: const Color(0xFF2FC66F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  // Comprobante de pago (si existe)
                  if (tieneComprobante && isPagado) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () => _showFilePreview(context, comprobante!),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF041A54).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF041A54)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.receipt, color: Color(0xFF041A54), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Ver Comprobante de Pago',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF041A54),
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.visibility, color: Color(0xFF041A54), size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String value1, String value2) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$value1 • $value2',
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  void _showFilePreview(BuildContext context, String filePath) {
    if (filePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay archivo disponible')),
      );
      return;
    }

    final baseUrl = ApiConfig.API_BASE_URL.replaceAll('/api', '');
    final fileUrl = filePath.startsWith('http')
        ? filePath
        : (filePath.startsWith('/uploads/')
            ? '$baseUrl$filePath'
            : '$baseUrl/uploads/$filePath');

    print('[v0] Abriendo archivo: $fileUrl');

    final esImagen = filePath.toLowerCase().endsWith('.png') ||
        filePath.toLowerCase().endsWith('.jpg') ||
        filePath.toLowerCase().endsWith('.jpeg');
    final esPdf = filePath.toLowerCase().endsWith('.pdf');

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: double.maxFinite,
          height: 500,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF041A54).withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFF041A54), width: 2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      esImagen ? Icons.image : Icons.picture_as_pdf,
                      color: const Color(0xFF041A54),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        esImagen ? 'Vista previa de imagen' : 'Archivo PDF',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF041A54),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: Container(
                  color: Colors.grey[50],
                  child: esImagen
                      ? Image.network(
                          fileUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            print('[v0] Error cargando imagen: $error');
                            return Container(
                              color: Colors.grey[100],
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.error_outline,
                                        size: 48, color: Colors.red),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No se pudo cargar la imagen',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16),
                                      child: Text(
                                        'El archivo no existe en el servidor o hubo un problema de conexion.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      filePath.split('/').last,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        fontFamily: 'monospace',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : (esPdf
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.picture_as_pdf,
                                    size: 64,
                                    color: Colors.red[400],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Archivo PDF',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    filePath.split('/').last,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      try {
                                        final uri = Uri.parse(fileUrl);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(
                                            uri,
                                            mode: LaunchMode.externalApplication,
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                                content: Text('No se pudo abrir el PDF')),
                                          );
                                        }
                                      } catch (e) {
                                        print('[v0] Error abriendo PDF: $e');
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: $e')),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.open_in_new),
                                    label: const Text('Abrir PDF'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF041A54),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.insert_drive_file,
                                    size: 64,
                                    color: Colors.blue[400],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Archivo',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    filePath.split('/').last,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            )),
                ),
              ),
              // Footer
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        filePath.split('/').last,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
