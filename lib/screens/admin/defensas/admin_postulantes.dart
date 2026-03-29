import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/postulacion_model.dart';
import '../../../models/profesional_model.dart';
import '../../../models/defensa_model.dart';

class AdminPostulantesScreen extends StatefulWidget {
  final int defensaId;

  const AdminPostulantesScreen({super.key, required this.defensaId});

  @override
  State<AdminPostulantesScreen> createState() => _AdminPostulantesScreenState();
}

class _AdminPostulantesScreenState extends State<AdminPostulantesScreen>
    with TickerProviderStateMixin {
  late Future<List<Postulacion>> futurePostulantes;
  late Future<List<Profesional>> futureProfesionalesDisponibles;
  late TabController _tabController;
  final ApiService apiService = ApiService();

  Defensa? _defensa;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    futurePostulantes = apiService.getDefensaPostulantes(widget.defensaId);
    // Inicializar con Future vacío para evitar error de late
    futureProfesionalesDisponibles = Future.value([]);
    _loadDefensaAndProfesionales();
  }

  Future<void> _loadDefensaAndProfesionales() async {
    try {
      final defensa = await apiService.getDefensaById(widget.defensaId);
      if (mounted) {
        setState(() {
          _defensa = defensa;
          futureProfesionalesDisponibles = _getProfesionalesDisponibles();
        });
      }
    } catch (e) {
      print('[ERROR] No se pudo cargar la defensa: $e');
      if (mounted) {
        setState(() {
          futureProfesionalesDisponibles = Future.value([]);
        });
      }
    }
  }

  // Normaliza el nombre del día: quita tildes y pasa a minúsculas
  String _normalizeDay(String day) {
    final Map<String, String> accents = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
    };
    String normalized = day.toLowerCase();
    accents.forEach((key, value) {
      normalized = normalized.replaceAll(key, value);
    });
    return normalized;
  }

  String _getDayInSpanish(int weekday) {
    const days = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return days[weekday - 1];
  }

  Future<List<Profesional>> _getProfesionalesDisponibles() async {
    try {
      if (_defensa == null) return [];

      final diaDefensa = _getDayInSpanish(_defensa!.fecha.weekday);
      // Asegurar que hora sea String, incluso si es null
      final horaDefensa = _defensa!.hora?.trim() ?? '';
      print('Defensa ID: ${widget.defensaId}');
      print('Día defensa (original): $diaDefensa');
      print('Hora defensa: "$horaDefensa"');

      // Determinar si filtramos por hora o no
      bool filtrarPorHora = horaDefensa.isNotEmpty;
      int? horaDefensaMinutos;

      if (filtrarPorHora) {
        List<String> horaParts = horaDefensa.split(':');
        if (horaParts.length >= 2) {
          horaDefensaMinutos = int.parse(horaParts[0]) * 60 + int.parse(horaParts[1]);
        } else {
          filtrarPorHora = false;
          print('Hora de defensa con formato inválido, se ignora filtro de hora');
        }
      } else {
        print('Hora de defensa vacía, solo se filtrará por día');
      }

      final allProfesionales = await apiService.getProfesionales();
      final postulantes = await apiService.getDefensaPostulantes(widget.defensaId);
      final alreadyAssignedIds = postulantes.map((p) => p.profesionalId).toSet();

      final disponibles = <Profesional>[];

      for (final prof in allProfesionales) {
        if (alreadyAssignedIds.contains(prof.id)) continue;
        if (prof.estado?.toLowerCase() != 'aprobado') continue;

        final horariosResponse = await ApiService.getHorarios(prof.id ?? 0);
        final horarios = horariosResponse['horarios'] as List? ?? [];

        bool tieneCoincidencia = false;
        for (final horario in horarios) {
          final diaHorario = horario['dia'] as String? ?? '';
          if (_normalizeDay(diaHorario) != _normalizeDay(diaDefensa)) continue;

          if (!filtrarPorHora) {
            // Si no filtramos por hora, cualquier horario en el día sirve
            tieneCoincidencia = true;
            break;
          }

          // Filtro por hora
          final horaInicio = horario['hora_inicio'] as String? ?? '';
          final horaFin = horario['hora_fin'] as String? ?? '';
          final inicioParts = horaInicio.split(':');
          final finParts = horaFin.split(':');
          if (inicioParts.length < 2 || finParts.length < 2) continue;

          int inicioMinutos = int.parse(inicioParts[0]) * 60 + int.parse(inicioParts[1]);
          int finMinutos = int.parse(finParts[0]) * 60 + int.parse(finParts[1]);

          if (horaDefensaMinutos! >= inicioMinutos && horaDefensaMinutos <= finMinutos) {
            tieneCoincidencia = true;
            break;
          }
        }

        if (tieneCoincidencia) disponibles.add(prof);
      }

      print('Total disponibles encontrados: ${disponibles.length}');
      return disponibles;
    } catch (e) {
      print('[ERROR] en _getProfesionalesDisponibles: $e');
      return [];
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refreshPostulantes() {
    setState(() {
      futurePostulantes = apiService.getDefensaPostulantes(widget.defensaId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestionar Postulantes'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Postulados'),
            Tab(text: 'Disponibles'),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: _refreshPostulantes,
        backgroundColor: Color(0xFF6C63FF),
        child: Icon(Icons.refresh),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPostuladosTab(),
          _buildDisponiblesTab(),
        ],
      ),
    );
  }

  Widget _buildPostuladosTab() {
    return FutureBuilder<List<Postulacion>>(
      future: futurePostulantes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final postulantes = snapshot.data ?? [];
        if (postulantes.isEmpty) {
          return Center(child: Text('No hay postulantes'));
        }
        return RefreshIndicator(
          onRefresh: () async => _refreshPostulantes(),
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: postulantes.length,
            itemBuilder: (context, index) {
              final postulante = postulantes[index];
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
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Color(0xFF6C63FF),
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  postulante.nombreProfesional,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  postulante.especialidadProfesional,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7F8C8D),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(postulante.estado),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    postulante.estado.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      if (postulante.estado.toLowerCase() == 'pendiente')
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _rejectPostulante(
                                  postulante.id ?? 0,
                                  postulante.nombreProfesional,
                                ),
                                child: Text('Rechazar'),
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _approvePostulante(
                                  postulante.id ?? 0,
                                  postulante.nombreProfesional,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF2FC66F),
                                ),
                                child: Text('Aprobar',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDisponiblesTab() {
    return FutureBuilder<List<Profesional>>(
      future: futureProfesionalesDisponibles,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final profesionales = snapshot.data ?? [];
        if (profesionales.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No hay profesionales disponibles con horarios que coincidan con la fecha y hora de esta defensa.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            setState(() {
              futureProfesionalesDisponibles = _getProfesionalesDisponibles();
            });
          },
          child: ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: profesionales.length,
            itemBuilder: (context, index) {
              final prof = profesionales[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFF6C63FF),
                        child: Text(
                          prof.nombre.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prof.nombre,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              prof.especialidad,
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF7F8C8D),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            _assignProfesionalToDefensa(prof.id ?? 0, prof.nombre),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF6C63FF),
                        ),
                        child: Text('Asignar',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _approvePostulante(int postulacionId, String nombreProfesional) async {
    try {
      await apiService.updatePostulacion(postulacionId, 'aceptado');
      if (mounted) {
        _refreshPostulantes();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nombreProfesional aprobado'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _rejectPostulante(int postulacionId, String nombreProfesional) async {
    String motivo = '';
    final shouldReject = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Rechazar Postulante'),
        content: TextField(
          onChanged: (value) => motivo = value,
          decoration: InputDecoration(
            hintText: 'Motivo del rechazo',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Rechazar', style: TextStyle(color: Color(0xFFE74C3C))),
          ),
        ],
      ),
    );

    if (shouldReject != true || !mounted) return;

    try {
      await apiService.updatePostulacionWithMotivo(
        postulacionId,
        'rechazado',
        motivo,
      );
      if (mounted) {
        _refreshPostulantes();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nombreProfesional rechazado'),
            backgroundColor: Color(0xFFE74C3C),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _assignProfesionalToDefensa(int profesionalId, String nombre) async {
    try {
      final response = await ApiService.postularseDefensa(profesionalId, widget.defensaId);
      if (!mounted) return;
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nombre asignado a la defensa'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
        _refreshPostulantes();
        setState(() {
          futureProfesionalesDisponibles = _getProfesionalesDisponibles();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response['message'] ?? 'Error desconocido'}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al asignar: $e')),
        );
      }
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aceptado':
      case 'aceptada':
        return Color(0xFF2FC66F);
      case 'rechazado':
      case 'rechazada':
        return Color(0xFFE74C3C);
      case 'pendiente':
        return Color(0xFFF5A623);
      default:
        return Color(0xFF7F8C8D);
    }
  }
}