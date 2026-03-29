import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../services/api_service.dart';
import '../../../models/postulacion_model.dart';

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
  List<Postulacion> _defensasCompletadas = [];
  bool _isLoading = true;
  final Map<int, bool> _uploadingMap = {};

  @override
  void initState() {
    super.initState();
    _loadDefensasCompletadas();
  }

  Future<void> _loadDefensasCompletadas() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.getMisDefensas(widget.profesionalId);

      if (!mounted) return;

      if (response['success']) {
        final List<dynamic> postulacionesJson = response['postulaciones'] as List;
        List<Postulacion> todasPostulaciones = [];

        for (var json in postulacionesJson) {
          try {
            final postulacion = Postulacion.fromJson(json);
            todasPostulaciones.add(postulacion);
          } catch (e, stack) {
            print('[v0] Error parsing postulacion: $e');
            print('Stack: $stack');
          }
        }

        // Filtrar: postulaciones ACEPTADAS con defensa FINALIZADA
        final completadas = todasPostulaciones
            .where((p) {
              final postulacionEstado = (p.estado.toLowerCase() == 'aceptado' ||
                  p.estado.toLowerCase() == 'aceptada');
              final defensa = p.defensa;
              if (defensa == null) return false;
              final defensaEstado = (defensa.estado ?? '').toLowerCase();
              final isFinalized = defensaEstado == 'finalizado' ||
                  defensaEstado == 'finalizada';
              return postulacionEstado && isFinalized;
            })
            .toList();

        setState(() {
          _defensasCompletadas = completadas;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error en _loadDefensasCompletadas: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ... resto del código (mismos métodos que antes, sin cambios)
  Future<void> _subirConstancia(Postulacion postulacion) async {
    // ... (igual que antes)
  }

  Future<void> _descargarComprobante(Postulacion postulacion) async {
    // ... (igual que antes)
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_defensasCompletadas.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.history,
                size: 64,
                color: Colors.grey[300],
              ),
              SizedBox(height: 16),
              Text(
                'No hay defensas completadas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _defensasCompletadas.length,
      itemBuilder: (context, index) {
        final postulacion = _defensasCompletadas[index];
        return _buildDefensaCard(postulacion);
      },
    );
  }

  Widget _buildDefensaCard(Postulacion postulacion) {
    final defensa = postulacion.defensa;
    if (defensa == null) return SizedBox();

    final dateFormat = DateFormat('dd/MM/yyyy');
    final tieneConstancia = postulacion.constanciaAsistencia != null &&
        postulacion.constanciaAsistencia!.isNotEmpty;
    final tienePago =
        postulacion.montoPago != null && postulacion.montoPago! > 0;
    final isPagado = (postulacion.estadoPago?.toLowerCase() == 'pagado') ||
        (postulacion.comprobantePago != null &&
            postulacion.comprobantePago!.isNotEmpty);

    // ... resto del widget igual que antes
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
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
                        defensa.nombreEstudiante,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        defensa.tipoDocumento,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(0xFF2FC66F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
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
            SizedBox(height: 16),
            _buildInfoRow(
              Icons.calendar_today_outlined,
              dateFormat.format(defensa.fecha),
              defensa.hora,
            ),
            SizedBox(height: 12),
            _buildInfoRow(
              Icons.location_on_outlined,
              defensa.lugar,
              defensa.universidadNombre,
            ),
            SizedBox(height: 16),
            // Sección de pago
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFFF5F6FA),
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
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPagado
                              ? Color(0xFF2FC66F).withOpacity(0.15)
                              : Color(0xFFFFA500).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isPagado ? 'PAGADO' : 'PENDIENTE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isPagado
                                ? Color(0xFF2FC66F)
                                : Color(0xFFFFA500),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (tienePago) ...[
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Bs. ${postulacion.montoPago?.toStringAsFixed(2) ?? '0.00'}',
                          style: TextStyle(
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
            SizedBox(height: 12),
            // Sección de constancia
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tieneConstancia
                    ? Color(0xFF2FC66F).withOpacity(0.1)
                    : Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: tieneConstancia
                      ? Color(0xFF2FC66F).withOpacity(0.3)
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
                            tieneConstancia
                                ? Icons.check_circle
                                : Icons.upload_file,
                            size: 18,
                            color: tieneConstancia
                                ? Color(0xFF2FC66F)
                                : Colors.grey[600],
                          ),
                          SizedBox(width: 8),
                          Text(
                            tieneConstancia
                                ? 'Constancia Subida'
                                : 'Subir Constancia',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: tieneConstancia
                                  ? Color(0xFF2FC66F)
                                  : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      if (!tieneConstancia)
                        SizedBox(
                          width: 100,
                          child: ElevatedButton(
                            onPressed: _uploadingMap[postulacion.id] == true
                                ? null
                                : () => _subirConstancia(postulacion),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF4A90E2),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Text(
                              _uploadingMap[postulacion.id] == true
                                  ? 'Subiendo...'
                                  : 'Subir',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () => _showFilePreview(
                            context,
                            postulacion.constanciaAsistencia ?? '',
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFF2FC66F).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Color(0xFF2FC66F)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.visibility, size: 14, color: Color(0xFF2FC66F)),
                                SizedBox(width: 4),
                                Text(
                                  'Ver',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF2FC66F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (isPagado && postulacion.comprobantePago != null) ...[
                    SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () => _showFilePreview(
                          context,
                          postulacion.comprobantePago ?? '',
                        ),
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF4A90E2).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Color(0xFF4A90E2)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.receipt, color: Color(0xFF4A90E2), size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  postulacion.comprobantePago ?? 'Comprobante',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4A90E2),
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(Icons.visibility, color: Color(0xFF4A90E2), size: 16),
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
        SizedBox(width: 8),
        Expanded(
          child: Text(
            '$value1 • $value2',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }

  void _showFilePreview(BuildContext context, String fileName) {
    // ... (igual que antes)
    if (fileName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No hay archivo disponible')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Vista Previa del Archivo',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                if (fileName.toLowerCase().endsWith('.png') ||
                    fileName.toLowerCase().endsWith('.jpg') ||
                    fileName.toLowerCase().endsWith('.jpeg') ||
                    fileName.toLowerCase().endsWith('.gif'))
                  Container(
                    constraints: BoxConstraints(maxHeight: 400),
                    child: Image.network(
                      'http://localhost:5000/uploads/$fileName',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Column(
                        children: [
                          Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No se puede cargar la imagen'),
                          SizedBox(height: 8),
                          SelectableText(
                            fileName,
                            style: TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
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
                    ),
                  )
                else
                  Column(
                    children: [
                      Icon(Icons.file_present, size: 48, color: Colors.blue),
                      SizedBox(height: 8),
                      SelectableText(
                        fileName,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4A90E2),
                  ),
                  child: Text('Cerrar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}