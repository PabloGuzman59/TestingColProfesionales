import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../services/api_service.dart';
import '../../../models/postulacion_model.dart';

class MisDefensasTab extends StatefulWidget {
  final int profesionalId;

  const MisDefensasTab({
    super.key,
    required this.profesionalId,
  });

  @override
  State<MisDefensasTab> createState() => _MisDefensasTabState();
}

class _MisDefensasTabState extends State<MisDefensasTab> {
  List<Postulacion> _postulaciones = [];
  bool _isLoading = true;
  String? _errorMessage;
  final Map<int, bool> _uploadingMap = {}; // Track upload status per postulacion

  @override
  void initState() {
    super.initState();
    _loadPostulaciones();
  }

  Future<void> _loadPostulaciones() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getMisDefensas(widget.profesionalId);
      
      if (!mounted) return;
      
      if (response['success']) {
        final postulacionesList = (response['postulaciones'] as List)
            .map((p) => Postulacion.fromJson(p))
            .where((p) => p.defensa != null)
            // ONLY SHOW ACTIVE DEFENSES (NOT FINALIZED)
            .where((p) {
              final defensaEstado = (p.defensa?.estado ?? '').toLowerCase();
              final isFinalized = defensaEstado == 'finalizado' || defensaEstado == 'finalizada';
              return !isFinalized;
            })
            .toList();
            
        // Ordenar por estado: aceptadas primero, pendientes, luego rechazadas
        postulacionesList.sort((a, b) {
          final aEstado = _getEstadoPeso(a.estado);
          final bEstado = _getEstadoPeso(b.estado);
          return aEstado.compareTo(bEstado);
        });
        
        setState(() {
          _postulaciones = postulacionesList;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Error al cargar las defensas';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error de conexión: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  int _getEstadoPeso(String estado) {
    final estadoLower = estado.toLowerCase();
    if (estadoLower == 'aceptado' || estadoLower == 'aceptada') return 0;
    if (estadoLower == 'pendiente') return 1;
    if (estadoLower == 'rechazado' || estadoLower == 'rechazada') return 2;
    return 3;
  }

  Future<void> _abrirDocumento(String filename) async {
    try {
      if (filename == null || filename.isEmpty) {
        _mostrarError('El documento no está disponible');
        return;
      }

      // Construir la URL del servidor (descarga el archivo del servidor)
      final url = 'https://backen-colegio-profesionales.onrender.com/uploads/documentos/$filename';
      
      // Verificar si la URL puede ser abierta (usando url_launcher)
      if (await canLaunch(url)) {
        await launch(url, forceSafariVC: false, forceWebView: false);
      } else {
        _mostrarError('No se puede abrir el archivo. Intenta descargar manualmente desde la URL:\n$url');
      }
    } catch (e) {
      _mostrarError('Error al abrir el documento: $e');
    }
  }

  String _getMimeType(String ruta) {
    final extension = ruta.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/octet-stream';
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadPostulaciones,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_postulaciones.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadPostulaciones,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 50),
            Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No hay defensas en las que hayas participado',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF999999)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPostulaciones,
      child: ListView.builder(
        padding: const EdgeInsets.all(18),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _postulaciones.length,
        itemBuilder: (context, index) {
          final postulacion = _postulaciones[index];
          return _buildPostulacionCard(postulacion);
        },
      ),
    );
  }

  Widget _buildPostulacionCard(Postulacion postulacion) {
    try {
      final defensa = postulacion.defensa!;
      final estadoLower = postulacion.estado.toLowerCase();
      final bool esAceptado = estadoLower == 'aceptado' || estadoLower == 'aceptada';
      final bool esRechazado = estadoLower == 'rechazado' || estadoLower == 'rechazada';
      
      final dateFormat = DateFormat('dd/MM/yyyy');
      final Color statusColor = _getStatusColor(postulacion.estado);
      final String statusLabel = _getStatusLabel(postulacion.estado);

      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con nombre y estado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      defensa.nombreEstudiante ?? defensa.estudiante ?? 'Sin nombre',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Información básica
              _buildInfoRow(
                Icons.assignment,
                'Tipo',
                defensa.tipoDocumento.isNotEmpty ? defensa.tipoDocumento : 'Tesis',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.calendar_today,
                'Fecha',
                dateFormat.format(defensa.fecha),
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.access_time,
                'Hora',
                defensa.hora.isNotEmpty ? defensa.hora : '--:--',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.location_on,
                'Lugar',
                defensa.lugar.isNotEmpty ? defensa.lugar : 'No especificado',
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.school,
                'Universidad',
                defensa.universidadNombre.isNotEmpty ? defensa.universidadNombre : defensa.universidad,
              ),
              
              // Mostrar motivo de rechazo SOLO si está rechazado
              if (esRechazado && postulacion.motivoRechazo != null && postulacion.motivoRechazo!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildRechazoRow(postulacion.motivoRechazo!),
              ],
              
              // Mostrar documento académico SOLO si está aceptado
              if (esAceptado && defensa.documentoAcademico != null && defensa.documentoAcademico!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildDocumentoRow(defensa.documentoAcademico!),
              ],

              // Mostrar constancia de asistencia SOLO si está aceptado
              if (esAceptado) ...[
                const SizedBox(height: 16),
                _buildConstanciaSection(postulacion),
              ],

              // Mostrar comprobante de pago SOLO si está aceptado
              if (esAceptado && postulacion.comprobantePago != null && postulacion.comprobantePago!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildComprobanteRow(postulacion.comprobantePago!),
              ],
            ],
          ),
        ),
      );
    } catch (e) {
      return Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text('Error al cargar defensa: $e'),
      );
    }
  }

  Widget _buildDocumentoRow(String documento) {
    final String nombreArchivo = documento.split('/').last;
    final bool esPDF = nombreArchivo.toLowerCase().endsWith('.pdf');
    final bool esWord = nombreArchivo.toLowerCase().endsWith('.doc') || 
                        nombreArchivo.toLowerCase().endsWith('.docx');
    
    IconData icono;
    Color color;
    String tipo;
    
    if (esPDF) {
      icono = Icons.picture_as_pdf;
      color = Colors.red;
      tipo = 'PDF';
    } else if (esWord) {
      icono = Icons.description;
      color = Colors.blue;
      tipo = 'Word';
    } else {
      icono = Icons.insert_drive_file;
      color = const Color(0xFF041A54);
      tipo = 'Documento';
    }

    return GestureDetector(
      onTap: () => _abrirDocumento(documento),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          children: [
            Icon(icono, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Documento Académico ($tipo)',
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    nombreArchivo,
                    style: TextStyle(
                      fontSize: 11,
                      color: color.withValues(alpha: 0.8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'ABRIR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRechazoRow(String motivo) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF0AD4E), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info, color: Color(0xFFF0AD4E), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Motivo del Rechazo',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF856404),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  motivo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF856404),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF041A54)),
        const SizedBox(width: 12),
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7F8C8D),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF2C3E50),
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildConstanciaSection(Postulacion postulacion) {
    final postulacionId = postulacion.id ?? 0;
    final isUploading = _uploadingMap[postulacionId] == true;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Constancia de Asistencia',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        if (postulacion.constanciaAsistencia != null && postulacion.constanciaAsistencia!.isNotEmpty)
          _buildDocumentoRow(postulacion.constanciaAsistencia!)
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Row(
              children: [
                isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file, color: Color(0xFF041A54), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUploading ? 'Subiendo constancia...' : 'Sube tu constancia de asistencia',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'PDF, JPG o PNG (máx 10MB)',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7F8C8D),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: isUploading ? null : () => _uploadConstancia(postulacionId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF041A54),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: Text(
                    isUploading ? 'Subiendo...' : 'Subir',
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildComprobanteRow(String comprobante) {
    final String nombreArchivo = comprobante.split('/').last;
    final bool esPDF = nombreArchivo.toLowerCase().endsWith('.pdf');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comprobante de Pago (Subido por Admin)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _abrirDocumento(comprobante),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2FC66F).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF2FC66F), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  esPDF ? Icons.picture_as_pdf : Icons.insert_drive_file,
                  color: esPDF ? Colors.red : Colors.blue,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreArchivo,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2FC66F),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Toca para ver',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7F8C8D),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: Color(0xFF2FC66F), size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _uploadConstancia(int postulacionId) async {
    if (postulacionId <= 0) {
      _mostrarError('No se pudo identificar la postulación');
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
          _mostrarError('El archivo no debe exceder los 10MB');
        }
        return;
      }

      // Validar formato
      const validExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
      if (!validExtensions.contains(fileExtension)) {
        if (mounted) {
          _mostrarError('Formato no válido. Use PDF, JPG o PNG');
        }
        return;
      }

      // Confirmar antes de subir
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Subir Constancia'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Archivo: ${result.files.single.name}'),
              const SizedBox(height: 8),
              Text('Tamaño: ${(fileSize / 1024).toStringAsFixed(2)} KB'),
              const SizedBox(height: 16),
              const Text(
                '¿Deseas subir esta constancia de asistencia?',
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
              child: const Text('Subir', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // Mostrar estado de carga
      setState(() {
        _uploadingMap[postulacionId] = true;
      });

      // Subir archivo al servidor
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
          _loadPostulaciones(); // Recargar para mostrar la constancia
        } else {
          _mostrarError(response['message'] ?? 'Error al subir constancia');
        }
      }
    } catch (e) {
      print('[v0] Error subiendo constancia: $e');
      if (mounted) {
        setState(() {
          _uploadingMap[postulacionId] = false;
        });
        _mostrarError('Error: $e');
      }
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aceptado':
      case 'aceptada':
        return const Color(0xFF2FC66F);
      case 'rechazado':
      case 'rechazada':
        return const Color(0xFFFF6B6B);
      case 'pendiente':
        return const Color(0xFFFFA500);
      default:
        return const Color(0xFF999999);
    }
  }

  String _getStatusLabel(String estado) {
    final estadoLower = estado.toLowerCase();
    switch (estadoLower) {
      case 'aceptado':
      case 'aceptada':
        return 'ACEPTADO';
      case 'rechazado':
      case 'rechazada':
        return 'RECHAZADO';
      case 'pendiente':
        return 'PENDIENTE';
      default:
        return 'EN REVISIÓN';
    }
  }
}
