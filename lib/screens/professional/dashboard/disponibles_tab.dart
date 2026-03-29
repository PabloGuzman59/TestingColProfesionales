import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/defensa_model.dart';
import 'package:intl/intl.dart';

class DisponiblesTab extends StatefulWidget {
  final int profesionalId;

  const DisponiblesTab({
    Key? key,
    required this.profesionalId,
  }) : super(key: key);

  @override
  State<DisponiblesTab> createState() => _DisponiblesTabState();
}

class _DisponiblesTabState extends State<DisponiblesTab> {
  List<Defensa> _defensas = [];
  bool _isLoading = true;
  Set<int> _postulatedDefensas = {};

  @override
  void initState() {
    super.initState();
    _loadDefensas();
  }

  Future<void> _loadDefensas() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Obtener todas las defensas disponibles (no finalizadas)
      final defensasResponse = await ApiService.getDefensasDisponibles();
      List<Defensa> todasLasDefensas = [];
      
      if (defensasResponse['success']) {
        todasLasDefensas = (defensasResponse['defensas'] as List)
            .map((d) => Defensa.fromJson(d))
            .toList();
      }

      if (!mounted) return;

      // 2. Obtener las postulaciones del profesional (cualquier estado)
      final postulacionesResponse = await ApiService.getPostulacionesProfesional(widget.profesionalId);
      Set<int> postuladas = {};

      if (postulacionesResponse['success']) {
        final postulaciones = postulacionesResponse['postulaciones'] as List? ?? [];
        for (var p in postulaciones) {
          final defensaId = p['defensa_id'] as int?;
          if (defensaId != null) {
            postuladas.add(defensaId);
          }
        }
      }

      if (!mounted) return;

      // 3. Filtrar defensas: excluir las que ya tienen postulación (cualquier estado)
      final defensasFiltradas = todasLasDefensas.where((d) => !postuladas.contains(d.id)).toList();

      setState(() {
        _defensas = defensasFiltradas;
        _postulatedDefensas = postuladas; // Opcional: aún se puede usar si quieres
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _postularme(Defensa defensa) async {
    if (!mounted) return;
    
    try {
      final response = await ApiService.postularseDefensa(
        widget.profesionalId,
        defensa.id!,
      );

      if (!mounted) return;

      if (response['success']) {
        // Después de postular, eliminamos la defensa de la lista visible
        setState(() {
          _defensas.removeWhere((d) => d.id == defensa.id);
          // También podrías agregar el id a _postulatedDefensas si quieres mantenerlo
          _postulatedDefensas.add(defensa.id!);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Postulación enviada correctamente'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Error al postularse')),
        );
      }
    } catch (e) {
      if (!mounted) return;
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

    if (_defensas.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No hay defensas disponibles en este momento',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF999999)),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          children: _defensas.map((defensa) {
            return _buildDefensaCard(defensa);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDefensaCard(Defensa defensa) {
    try {
      final dateFormat = DateFormat('dd/MM/yyyy');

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
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          defensa.nombreEstudiante.isNotEmpty
                              ? defensa.nombreEstudiante
                              : defensa.estudiante.isNotEmpty
                                  ? defensa.estudiante
                                  : 'Sin nombre',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          defensa.tipoDocumento.isNotEmpty ? defensa.tipoDocumento : 'Tesis',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4A90E2),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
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
                    defensa.universidadNombre.isNotEmpty
                        ? defensa.universidadNombre
                        : defensa.universidad,
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFEEEEEE)),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _postularme(defensa), // Ya no está deshabilitado porque la defensa ya fue filtrada
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Postularme',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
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
}