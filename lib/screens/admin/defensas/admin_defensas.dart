import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // <-- AÑADIDO: necesario para DateFormat
import '../../../services/api_service.dart';
import '../../../models/defensa_model.dart';
import 'admin_editar_defensa.dart';
import 'admin_postulantes.dart';

class AdminDefensasScreen extends StatefulWidget {
  const AdminDefensasScreen({Key? key}) : super(key: key);

  @override
  State<AdminDefensasScreen> createState() => _AdminDefensasScreenState();
}

class _AdminDefensasScreenState extends State<AdminDefensasScreen> {
  late Future<List<Defensa>> futureDefensas;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureDefensas = apiService.getDefensas();
  }

  void _refreshDefensas() {
    setState(() {
      futureDefensas = apiService.getDefensas();
    });
  }

  void _navigateToCreate() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AdminEditarDefensaScreen(defensa: null)),
    );
    if (result == true) {
      _refreshDefensas();
    }
  }

  void _navigateToPostulantes(Defensa defensa) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminPostulantesScreen(defensaId: defensa.id ?? 0),
      ),
    );
    if (result == true) {
      _refreshDefensas();
    }
  }

  void _navigateToEdit(Defensa defensa) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminEditarDefensaScreen(defensa: defensa),
      ),
    );
    if (result == true) {
      _refreshDefensas();
    }
  }

  void _completeDefensa(Defensa defensa) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Marcar Defensa como Completada'),
        content: Text('¿Desea marcar esta defensa como finalizada? Se registrará la fecha y hora actual.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(dialogContext);
              final messenger = ScaffoldMessenger.of(dialogContext);
              try {
                final DateTime? now = DateTime.now();
                final updatedDefensa = defensa.copyWith(
                  estado: 'finalizado',
                  fechaFinalizacion: now,
                );
                await apiService.updateDefensa(defensa.id ?? 0, updatedDefensa);
                if (mounted) {
                  nav.pop();
                  _refreshDefensas();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Defensa marcada como finalizada'),
                      backgroundColor: Color(0xFF2FC66F),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  nav.pop();
                  messenger.showSnackBar(
                    SnackBar(content: Text('Error al completar: $e')),
                  );
                }
              }
            },
            child: Text('Finalizar', style: TextStyle(color: Color(0xFF2FC66F))),
          ),
        ],
      ),
    );
  }

  void _deleteDefensa(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Eliminar Defensa'),
        content: Text('¿Está seguro de que desea eliminar esta defensa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(dialogContext);
              final messenger = ScaffoldMessenger.of(dialogContext);
              try {
                await apiService.deleteDefensa(id);
                if (mounted) {
                  nav.pop();
                  _refreshDefensas();
                  messenger.showSnackBar(
                    SnackBar(content: Text('Defensa eliminada')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  nav.pop();
                  messenger.showSnackBar(
                    SnackBar(content: Text('Error al eliminar')),
                  );
                }
              }
            },
            child: Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreate,
        backgroundColor: Color(0xFF6C63FF),
        child: Icon(Icons.add),
      ),
      body: FutureBuilder<List<Defensa>>(
        future: futureDefensas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshDefensas,
                    child: Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final defensas = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: () async {
              _refreshDefensas();
              await futureDefensas;
            },
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Create Button
                Padding(
                  padding: EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: _navigateToCreate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF041A54),
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    child: Text(
                      'Crear Nueva Defensa',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

                // Defensas List
                if (defensas.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_note, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No hay defensas creadas'),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(defensas.length, (index) {
                        final defensa = defensas[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.grey.withValues(alpha: 0.1),
                              ),
                            ),
                            child: InkWell(
                              onTap: () => _navigateToEdit(defensa),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                defensa.nombreEstudiante,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF2C3E50),
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                defensa.tipoDocumento,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF7F8C8D),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: defensa.estado == 'finalizado' 
                                              ? Color(0xFF2FC66F).withValues(alpha: 0.1)
                                              : Color(0xFF041A54).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            defensa.estado == 'finalizado' ? 'Finalizada' : 'Abierta',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: defensa.estado == 'finalizado'
                                                ? Color(0xFF2FC66F)
                                                : Color(0xFF041A54),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_today,
                                            size: 16, color: Color(0xFF7F8C8D)),
                                        SizedBox(width: 6),
                                        // CORREGIDO: ahora usa DateFormat para obtener el nombre del día en español
                                        Expanded(
                                          child: Text(
                                            '${DateFormat('EEEE', 'es').format(defensa.fecha)}, ${defensa.fecha.day} de ${_getMonthName(defensa.fecha.month)} de ${defensa.fecha.year}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF7F8C8D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.access_time,
                                            size: 16, color: Color(0xFF7F8C8D)),
                                        SizedBox(width: 6),
                                        Text(
                                          defensa.hora,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF7F8C8D),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on,
                                            size: 16, color: Color(0xFF7F8C8D)),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            defensa.lugar,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF7F8C8D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.school,
                                            size: 16, color: Color(0xFF7F8C8D)),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            defensa.universidad,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF7F8C8D),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.visibility_outlined,
                                              color: Color(0xFF041A54)),
                                          onPressed: () => _navigateToPostulantes(defensa),
                                          tooltip: 'Ver Postulantes',
                                        ),
                                        if (defensa.estado != 'finalizado')
                                          IconButton(
                                            icon: Icon(Icons.check_circle_outline,
                                                color: Color(0xFF2FC66F)),
                                            onPressed: () => _completeDefensa(defensa),
                                            tooltip: 'Completar Defensa',
                                          ),
                                        if (defensa.estado != 'finalizado')
                                          IconButton(
                                            icon: Icon(Icons.edit_outlined,
                                                color: Color(0xFF041A54)),
                                            onPressed: () => _navigateToEdit(defensa),
                                            tooltip: 'Editar',
                                          ),
                                        if (defensa.estado != 'finalizado')
                                          IconButton(
                                            icon: Icon(Icons.delete_outline,
                                                color: Color(0xFFE74C3C)),
                                            onPressed: () => _deleteDefensa(defensa.id ?? 0),
                                            tooltip: 'Eliminar',
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return months[month - 1];
  }
}
