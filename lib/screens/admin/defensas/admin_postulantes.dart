import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/postulacion_model.dart';
import '../../../models/profesional_model.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    futurePostulantes = apiService.getDefensaPostulantes(widget.defensaId);
    futureProfesionalesDisponibles = apiService.getProfesionales();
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
          return Center(child: Text('No hay profesionales disponibles'));
        }

        return RefreshIndicator(
          onRefresh: () async => setState(() {
            futureProfesionalesDisponibles = apiService.getProfesionales();
          }),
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
    showDialog(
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
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await apiService.updatePostulacionWithMotivo(
                  postulacionId,
                  'rechazado',
                  motivo,
                );
                if (mounted) {
                  Navigator.pop(dialogContext);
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
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: Text('Rechazar', style: TextStyle(color: Color(0xFFE74C3C))),
          ),
        ],
      ),
    );
  }

  Future<void> _assignProfesionalToDefensa(int profesionalId, String nombre) async {
    try {
      final response = await apiService.createPostulacion(widget.defensaId, profesionalId);
      if (response['success'] ?? false) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$nombre asignado a la defensa'),
              backgroundColor: Color(0xFF2FC66F),
              duration: Duration(seconds: 2),
            ),
          );
          _refreshPostulantes();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${response['message'] ?? 'Error desconocido'}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al asignar: $e')),
        );
      }
    }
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
