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
    try {
      // Cargar defensas disponibles
      final response = await ApiService.getDefensasDisponibles();
      if (response['success']) {
        final defensasList = (response['defensas'] as List)
            .map((d) => Defensa.fromJson(d))
            .toList();
        
        // Cargar postulaciones del usuario actual
        try {
          final postulacionesResponse = await ApiService.getPostulacionesProfesional(widget.profesionalId);
          if (postulacionesResponse['success']) {
            final postulaciones = postulacionesResponse['postulaciones'] as List? ?? [];
            
            // Defensas donde está PENDIENTE - mostrar "esperando respuesta"
            final postulacionesPendientes = postulaciones
                .where((p) => (p['estado'] as String? ?? '').toLowerCase() == 'pendiente')
                .map((p) => p['defensa_id'] as int)
                .toSet();
            
            // Defensas donde está RECHAZADO - quitarlas de la lista (no puede postularse de nuevo)
            final postulacionesRechazadas = postulaciones
                .where((p) => (p['estado'] as String? ?? '').toLowerCase() == 'rechazado' || 
                              (p['estado'] as String? ?? '').toLowerCase() == 'rechazada')
                .map((p) => p['defensa_id'] as int)
                .toSet();
            
            // Defensas donde está ACEPTADO - quitarlas de la lista
            final postulacionesAceptadas = postulaciones
                .where((p) => (p['estado'] as String? ?? '').toLowerCase() == 'aceptado' || 
                              (p['estado'] as String? ?? '').toLowerCase() == 'aceptada')
                .map((p) => p['defensa_id'] as int)
                .toSet();
            
            // Filtrar defensas: quitar las aceptadas y rechazadas
            final defensasFiltradas = defensasList.where((d) {
              final id = d.id;
              return !postulacionesAceptadas.contains(id) && !postulacionesRechazadas.contains(id);
            }).toList();
            
            print('[v0] Postulaciones pendientes: $postulacionesPendientes');
            print('[v0] Postulaciones rechazadas: $postulacionesRechazadas');
            print('[v0] Defensas filtradas: ${defensasFiltradas.length}');
            
            setState(() {
              _defensas = defensasFiltradas;
              _postulatedDefensas = postulacionesPendientes;
              _isLoading = false;
            });
          } else {
            setState(() {
              _defensas = defensasList;
              _isLoading = false;
            });
          }
        } catch (e) {
          print('[v0] Error loading postulations: $e');
          setState(() {
            _defensas = defensasList;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('[v0] Error loading defenses: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _postularme(Defensa defensa) async {
    try {
      print('[v0] Postulating professional ${widget.profesionalId} to defense ${defensa.id}');
      final response = await ApiService.postularseDefensa(
        widget.profesionalId,
        defensa.id!,
      );

      if (response['success']) {
        setState(() {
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
      print('[v0] Error postulating: $e');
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
      final timeFormat = DateFormat('HH:mm');

      return Container(
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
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
                          defensa.nombreEstudiante.isNotEmpty ? defensa.nombreEstudiante : defensa.estudiante.isNotEmpty ? defensa.estudiante : 'Sin nombre',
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
                    defensa.universidadNombre.isNotEmpty ? defensa.universidadNombre : defensa.universidad,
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
                  onPressed: _postulatedDefensas.contains(defensa.id) 
                    ? null 
                    : () => _postularme(defensa),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _postulatedDefensas.contains(defensa.id)
                      ? Colors.white
                      : Color(0xFF4A90E2),
                    foregroundColor: _postulatedDefensas.contains(defensa.id)
                      ? Color(0xFF7F8C8D)
                      : Colors.white,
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
                    _postulatedDefensas.contains(defensa.id)
                      ? 'Esperando respuesta...'
                      : 'Postularme',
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
      print('[v0] Error building defensa card: $e');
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
