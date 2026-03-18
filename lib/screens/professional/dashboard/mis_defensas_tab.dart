import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/postulacion_model.dart';
import 'package:intl/intl.dart';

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

  @override
  void initState() {
    super.initState();
    _loadPostulaciones();
  }

  Future<void> _loadPostulaciones() async {
    try {
      debugPrint('[v0] Loading postulaciones for professional: ${widget.profesionalId}');
      final response = await ApiService.getMisDefensas(widget.profesionalId);
      debugPrint('[v0] Mis defensas response: $response');
      
      if (response['success']) {
        final postulacionesList = (response['postulaciones'] as List)
            .map((p) => Postulacion.fromJson(p))
            .toList();
        debugPrint('[v0] Total postulaciones loaded: ${postulacionesList.length}');
        
        // Ordenar por estado: aceptadas primero, luego rechazadas
        postulacionesList.sort((a, b) {
          final aEstado = a.estado.toLowerCase();
          final bEstado = b.estado.toLowerCase();
          
          final isAceptedA = (aEstado == 'aceptado' || aEstado == 'aceptada');
          final isAceptedB = (bEstado == 'aceptado' || bEstado == 'aceptada');
          
          if (isAceptedA && !isAceptedB) return -1;
          if (!isAceptedA && isAceptedB) return 1;
          return 0;
        });
        
        setState(() {
          _postulaciones = postulacionesList;
          _isLoading = false;
        });
      } else {
        debugPrint('[v0] Error in response: ${response['message']}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('[v0] Error loading my defenses: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_postulaciones.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => await _loadPostulaciones(),
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height - 200,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No hay defensas en las que hayas participado',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF999999)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => await _loadPostulaciones(),
      child: ListView.builder(
        padding: EdgeInsets.all(18),
        physics: AlwaysScrollableScrollPhysics(),
        itemCount: _postulaciones.length,
        itemBuilder: (context, index) {
          final postulacion = _postulaciones[index];
          if (postulacion.defensa == null) return SizedBox.shrink();
          return _buildPostulacionCard(postulacion);
        },
      ),
    );
  }

  Widget _buildPostulacionCard(Postulacion postulacion) {
    try {
      final defensa = postulacion.defensa;
      if (defensa == null) {
        return Container(
          margin: EdgeInsets.only(bottom: 20),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text('No hay información de la defensa disponible'),
        );
      }

      final dateFormat = DateFormat('dd/MM/yyyy');
      final Color statusColor = _getStatusColor(postulacion.estado);
      final String statusLabel = _getStatusLabel(postulacion.estado);

      return Container(
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      defensa.nombreEstudiante ?? defensa.estudiante ?? 'Sin nombre',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
              SizedBox(height: 16),
              _buildInfoRow(
                Icons.assignment,
                'Tipo',
                defensa.tipoDocumento.isNotEmpty ? defensa.tipoDocumento : 'Tesis',
              ),
              SizedBox(height: 12),
              _buildInfoRow(
                Icons.calendar_today,
                'Fecha',
                dateFormat.format(defensa.fecha),
              ),
              SizedBox(height: 12),
              _buildInfoRow(
                Icons.access_time,
                'Hora',
                defensa.hora.isNotEmpty ? defensa.hora : '--:--',
              ),
              SizedBox(height: 12),
              _buildInfoRow(
                Icons.location_on,
                'Lugar',
                defensa.lugar.isNotEmpty ? defensa.lugar : 'No especificado',
              ),
              SizedBox(height: 12),
              _buildInfoRow(
                Icons.school,
                'Universidad',
                defensa.universidadNombre.isNotEmpty ? defensa.universidadNombre : defensa.universidad,
              ),
              if (postulacion.estado.toLowerCase() == 'rechazado' || postulacion.estado.toLowerCase() == 'rechazada') ...[
                SizedBox(height: 12),
                if (postulacion.motivoRechazo != null && postulacion.motivoRechazo!.isNotEmpty) ...[
                  _buildRechazoRow(postulacion.motivoRechazo!),
                ],
              ],
              if (postulacion.estado.toLowerCase() == 'aceptado' || postulacion.estado.toLowerCase() == 'aceptada') ...[
                if (defensa.documentoAcademico != null && defensa.documentoAcademico!.isNotEmpty) ...[
                  SizedBox(height: 12),
                  _buildDocumentoRow(defensa.documentoAcademico!),
                ],
                SizedBox(height: 12),
                _buildConstanciaButton(postulacion),
              ],
            ],
          ),
        ),
      );
    } catch (e) {
      print('[v0] Error building postulacion card: $e');
      return Container(
        margin: EdgeInsets.only(bottom: 20),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text('Error al cargar defensa: $e'),
      );
    }
  }



  Widget _buildDocumentoRow(String documento) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Documento: ${documento.split('/').last}'),
            backgroundColor: Color(0xFF2FC66F),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Color(0xFF4A90E2), width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.description, color: Color(0xFF4A90E2), size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Documento Académico',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF666666),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    documento.split('/').last,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF4A90E2),
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new, color: Color(0xFF4A90E2), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRechazoRow(String motivo) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFF0AD4E), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.info, color: Color(0xFFF0AD4E), size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Motivo del Rechazo',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF856404),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  motivo,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF856404),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConstanciaButton(Postulacion postulacion) {
    final tieneConstancia = postulacion.constanciaAsistencia != null && 
                            postulacion.constanciaAsistencia!.isNotEmpty;
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: tieneConstancia ? null : () => _uploadConstancia(postulacion),
        style: ElevatedButton.styleFrom(
          backgroundColor: tieneConstancia ? Color(0xFFE8F5E9) : Color(0xFF4CAF50),
          foregroundColor: tieneConstancia ? Color(0xFF2E7D32) : Colors.white,
          padding: EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: Icon(tieneConstancia ? Icons.check_circle : Icons.cloud_upload),
        label: Text(tieneConstancia ? 'Constancia Enviada' : 'Subir Constancia de Asistencia'),
      ),
    );
  }

  Future<void> _uploadConstancia(Postulacion postulacion) async {
    try {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Subir Constancia de Asistencia'),
          content: Text('Por favor sube una foto de tu asistencia a la defensa'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Subiendo constancia...'),
                    backgroundColor: Color(0xFF4A90E2),
                  ),
                );
              },
              child: Text('Subir Foto'),
            ),
          ],
        ),
      );
    } catch (e) {
      print('[v0] Error: $e');
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Color(0xFF4A90E2)),
        SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF7F8C8D),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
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

  Color _getStatusColor(String estado) {
    switch (estado) {
      case 'aceptado':
        return Color(0xFF2FC66F);
      case 'rechazado':
        return Color(0xFFFF6B6B);
      default:
        return Color(0xFFFFA500);
    }
  }

  String _getStatusLabel(String estado) {
    final estadoLower = estado.toLowerCase();
    switch (estadoLower) {
      case 'aceptado':
      case 'aceptada':
        return 'Aceptado';
      case 'rechazado':
      case 'rechazada':
        return 'Rechazado';
      case 'pendiente':
        return 'Pendiente';
      default:
        return 'En revisión';
    }
  }
}
