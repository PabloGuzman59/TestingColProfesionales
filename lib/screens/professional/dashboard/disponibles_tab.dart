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
      // 1. Obtener todas las defensas disponibles
      final defensasResponse = await ApiService.getDefensasDisponibles();
      List<Defensa> todasLasDefensas = [];
      
      if (defensasResponse['success']) {
        todasLasDefensas = (defensasResponse['defensas'] as List)
            .map((d) => Defensa.fromJson(d))
            .toList();
      }

      if (!mounted) return;

      // 2. Obtener las postulaciones del profesional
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

      // 3. FILTRAR: Excluir defensas finalizadas, con fecha pasada, y las que ya tienen postulación
      final now = DateTime.now();
      final defensasFiltradas = todasLasDefensas.where((d) {
        // Verificar si la defensa está finalizada por estado
        final estado = d.estado?.toLowerCase() ?? '';
        final isFinalizada = estado == 'completado' || 
                           estado == 'finalizado' || 
                           estado == 'completada' ||
                           estado == 'finalizada' ||
                           estado == 'rechazada';
        
        // Verificar si la fecha ya pasó (comparar solo la fecha, sin hora)
        final fechaDefensa = DateTime(d.fecha.year, d.fecha.month, d.fecha.day);
        final fechaActual = DateTime(now.year, now.month, now.day);
        final isFechaPasada = fechaDefensa.isBefore(fechaActual);
        
        // Verificar si es hoy pero la hora ya pasó
        final isHoraPasada = fechaDefensa.isAtSameMomentAs(fechaActual) && 
                             _isHoraPasada(d.hora);
        
        // Excluir si está finalizada, tiene fecha pasada, hora pasada, o ya tiene postulación
        return !isFinalizada && 
               !isFechaPasada && 
               !isHoraPasada && 
               !postuladas.contains(d.id);
      }).toList();

      setState(() {
        _defensas = defensasFiltradas;
        _postulatedDefensas = postuladas;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading defensas: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _isHoraPasada(String hora) {
    if (hora.isEmpty) return false;
    
    try {
      final now = DateTime.now();
      final horaParts = hora.split(':');
      if (horaParts.length >= 2) {
        final horaDefensa = int.parse(horaParts[0]);
        final minutoDefensa = int.parse(horaParts[1]);
        
        final fechaHoraDefensa = DateTime(
          now.year, now.month, now.day, 
          horaDefensa, minutoDefensa
        );
        
        return fechaHoraDefensa.isBefore(now);
      }
    } catch (e) {
      print('Error parsing hora: $e');
    }
    return false;
  }

  Future<void> _postularme(Defensa defensa) async {
    if (!mounted) return;
    
    // Verificar nuevamente antes de postular
    final estado = defensa.estado?.toLowerCase() ?? '';
    final isFinalizada = estado == 'completado' || 
                       estado == 'finalizado' || 
                       estado == 'completada' ||
                       estado == 'finalizada' ||
                       estado == 'rechazada';
    
    final now = DateTime.now();
    final fechaDefensa = DateTime(defensa.fecha.year, defensa.fecha.month, defensa.fecha.day);
    final fechaActual = DateTime(now.year, now.month, now.day);
    final isFechaPasada = fechaDefensa.isBefore(fechaActual);
    final isHoraPasada = fechaDefensa.isAtSameMomentAs(fechaActual) && _isHoraPasada(defensa.hora);
    
    if (isFinalizada || isFechaPasada || isHoraPasada) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta defensa ya no está disponible para postularse'),
          backgroundColor: Colors.red,
        ),
      );
      _loadDefensas(); // Recargar la lista
      return;
    }
    
    try {
      final response = await ApiService.postularseDefensa(
        widget.profesionalId,
        defensa.id!,
      );

      if (!mounted) return;

      if (response['success']) {
        setState(() {
          _defensas.removeWhere((d) => d.id == defensa.id);
          _postulatedDefensas.add(defensa.id!);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_defensas.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy,
                size: 64,
                color: const Color(0xFFCCCCCC),
              ),
              const SizedBox(height: 16),
              Text(
                'No hay defensas disponibles en este momento',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: const Color(0xFF999999),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _loadDefensas,
                child: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDefensas,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: _defensas.map((defensa) {
              return _buildDefensaCard(defensa);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDefensaCard(Defensa defensa) {
    try {
      final dateFormat = DateFormat('dd/MM/yyyy');
      
      // Verificar si la defensa está próxima a vencer (menos de 24 horas)
      final now = DateTime.now();
      final fechaDefensa = DateTime(
        defensa.fecha.year, 
        defensa.fecha.month, 
        defensa.fecha.day,
        _getHourFromString(defensa.hora),
        _getMinuteFromString(defensa.hora),
      );
      final isProxima = fechaDefensa.isAfter(now) && 
                        fechaDefensa.difference(now).inHours <= 24;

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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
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
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          if (isProxima)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF9800).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Próxima',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFFF9800),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              defensa.tipoDocumento.isNotEmpty ? defensa.tipoDocumento : 'Tesis',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF041A54),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
                    defensa.universidadNombre.isNotEmpty
                        ? defensa.universidadNombre
                        : defensa.universidad,
                  ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFEEEEEE)),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _postularme(defensa),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF041A54),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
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

  int _getHourFromString(String hora) {
    try {
      final parts = hora.split(':');
      if (parts.isNotEmpty) {
        return int.parse(parts[0]);
      }
    } catch (e) {
      print('Error parsing hour: $e');
    }
    return 0;
  }

  int _getMinuteFromString(String hora) {
    try {
      final parts = hora.split(':');
      if (parts.length > 1) {
        return int.parse(parts[1]);
      }
    } catch (e) {
      print('Error parsing minute: $e');
    }
    return 0;
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF041A54)),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF7F8C8D),
            fontWeight: FontWeight.w500,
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
}
