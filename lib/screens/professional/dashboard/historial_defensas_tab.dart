import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../services/api_service.dart';

class HistorialDefensasTab extends StatefulWidget {
  final int profesionalId;

  const HistorialDefensasTab({
    super.key,
    required this.profesionalId,
  });

  @override
  State<HistorialDefensasTab> createState() => _HistorialDefensasTabState();
}

class _HistorialDefensasTabState extends State<HistorialDefensasTab> {
  List<dynamic> _historial = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistorial();
  }

  Future<void> _loadHistorial() async {
    try {
      final response = await ApiService.getDefensasHistorial(widget.profesionalId);
      if (response['success']) {
        setState(() {
          _historial = response['historial'] as List? ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[v0] Error loading historial: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadCertificate(int postulacionId) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Subiendo constancia...')),
        );

        final response = await ApiService.uploadAttendanceCertificate(
          postulacionId,
          image.path,
        );

        if (response['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Constancia subida exitosamente'),
              backgroundColor: Color(0xFF2FC66F),
            ),
          );
          _loadHistorial();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Error al subir')),
          );
        }
      }
    } catch (e) {
      print('[v0] Error uploading certificate: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_historial.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Sin historial de defensas',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF999999)),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadHistorial(),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: _historial.length,
        itemBuilder: (context, index) {
          final item = _historial[index];
          return _buildHistorialCard(item);
        },
      ),
    );
  }

  Widget _buildHistorialCard(dynamic item) {
    final fecha = DateTime.tryParse(item['fecha'] ?? '');
    final formattedDate = fecha != null 
        ? DateFormat('dd/MM/yyyy').format(fecha)
        : 'N/A';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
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
                        item['estudiante'] ?? 'Estudiante desconocido',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        item['tipo_documento'] ?? 'Documento',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7F8C8D),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item['estado']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item['estado'] ?? 'Pendiente',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(item['estado']),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text(formattedDate, style: TextStyle(fontSize: 12)),
                SizedBox(width: 16),
                Icon(Icons.access_time, size: 14, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text(item['hora'] ?? '--', style: TextStyle(fontSize: 12)),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item['lugar'] ?? 'Lugar desconocido',
                    style: TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (item['pago_estado'] != null) ...[
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xFFFAF7F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF6C63FF), width: 0.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pago: ${item['pago_estado']}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    if (item['comprobante'] != null)
                      Icon(Icons.check_circle, color: Color(0xFF2FC66F), size: 16),
                  ],
                ),
              ),
            ],
            if (item['estado'] == 'finalizado' && (item['constancia_asistencia'] == null || item['constancia_asistencia'] == '')) ...[
              SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _uploadCertificate(item['postulacion_id'] ?? 0),
                  icon: Icon(Icons.camera_alt),
                  label: Text('Subir Constancia de Asistencia'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
            if (item['constancia_asistencia'] != null && item['constancia_asistencia'] != '') ...[
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xFF2FC66F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF2FC66F), size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Constancia subida',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2FC66F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? estado) {
    switch (estado?.toLowerCase()) {
      case 'finalizado':
      case 'completado':
        return Color(0xFF2FC66F);
      case 'aceptado':
      case 'aceptada':
        return Color(0xFF6C63FF);
      case 'rechazado':
      case 'rechazada':
        return Color(0xFFE74C3C);
      default:
        return Color(0xFF95A5A6);
    }
  }
}
