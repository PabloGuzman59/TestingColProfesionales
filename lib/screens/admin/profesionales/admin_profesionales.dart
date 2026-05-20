import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import 'admin_crear_profesional.dart';
import 'perfil_profesional.dart';

class AdminProfesionalesScreen extends StatefulWidget {
  const AdminProfesionalesScreen({super.key});

  @override
  State<AdminProfesionalesScreen> createState() =>
      _AdminProfesionalesScreenState();
}

class _AdminProfesionalesScreenState extends State<AdminProfesionalesScreen> {
  late Future<List<Profesional>> futureProfesionales;
  final ApiService apiService = ApiService();
  String selectedEstado = 'pendiente';

  @override
  void initState() {
    super.initState();
    futureProfesionales = apiService.getProfesionesByEstado('pendiente');
  }

  void _changeEstado(String estado) {
    setState(() {
      selectedEstado = estado;
      futureProfesionales = apiService.getProfesionesByEstado(estado);
    });
  }

  void _refreshProfesionales() {
    setState(() {
      futureProfesionales =
          apiService.getProfesionesByEstado(selectedEstado);
    });
  }

  void _navigateToCreate() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AdminCrearProfesionalScreen()),
    );
    if (result == true) {
      _refreshProfesionales();
    }
  }

  void _navigateToDetail(Profesional profesional) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PerfilProfesional(profesionalId: profesional.id ?? 0),
      ),
    );
    if (result == true) {
      _refreshProfesionales();
    }
  }

  void _deleteProfesional(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Eliminar Profesional'),
        content: Text('¿Está seguro que desea eliminar este profesional?'),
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
                await ApiService.deleteProfesional(id);
                if (mounted) {
                  nav.pop();
                  _refreshProfesionales();
                  messenger.showSnackBar(
                    SnackBar(content: Text('Profesional eliminado')),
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

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobado':
        return Color(0xFF2FC66F);
      case 'rechazado':
        return Color(0xFFE74C3C);
      default:
        return Color(0xFFF5A623);
    }
  }

  /// Formatear la fecha de registro correctamente
  String _formatFechaRegistro(DateTime? fecha) {
    if (fecha == null) return 'No disponible';
    try {
      return DateFormat('dd/MM/yyyy').format(fecha);
    } catch (e) {
      return 'No disponible';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: FutureBuilder<List<Profesional>>(
        future: futureProfesionales,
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
                    onPressed: _refreshProfesionales,
                    child: Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final profesionales = snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: () async {
              _refreshProfesionales();
              await futureProfesionales;
            },
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Create Button
                Padding(
                  padding: EdgeInsets.all(18),
                  child: ElevatedButton(
                    onPressed: _navigateToCreate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF041A54),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Crear Nuevo Profesional',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Search Bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar profesionales...',
                      prefixIcon: Icon(Icons.search, color: Color(0xFF7F8C8D)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 12),

                // Filter Buttons
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildFilterButton('pendiente', 'Pendientes', selectedEstado == 'pendiente'),
                      SizedBox(width: 8),
                      _buildFilterButton('aprobado', 'Aprobados(2)', selectedEstado == 'aprobado'),
                      SizedBox(width: 8),
                      _buildFilterButton('rechazado', 'Rechazados', selectedEstado == 'rechazado'),
                    ],
                  ),
                ),

                SizedBox(height: 16),

                // Profesionales List
                if (profesionales.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(Icons.person_outline, size: 48, color: Color(0xFFC0C0C0)),
                          SizedBox(height: 16),
                          Text(
                            'No hay profesionales',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF7F8C8D),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      children: List.generate(profesionales.length, (index) {
                        final profesional = profesionales[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: Card(
                            elevation: 0,
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 28,
                                        backgroundColor: Color(0xFF041A54),
                                        child: Icon(Icons.person,
                                            color: Colors.white, size: 28),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${profesional.nombre} ${profesional.apellido}',
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF2C3E50),
                                              ),
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              profesional.especialidad,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF7F8C8D),
                                                fontWeight: FontWeight.w500,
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
                                          color: _getStatusColor(profesional.estado)
                                              .withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          profesional.estado == 'pendiente'
                                              ? 'Pendiente'
                                              : profesional.estado.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color:
                                                _getStatusColor(profesional.estado),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Icon(Icons.email_outlined,
                                          size: 16, color: Color(0xFF7F8C8D)),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          profesional.email,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF7F8C8D),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(Icons.phone_outlined,
                                          size: 16, color: Color(0xFF7F8C8D)),
                                      SizedBox(width: 10),
                                      Text(
                                        profesional.telefono,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF7F8C8D),
                                        ),
                                      ),
                                    ],
                                  ),
                                                  SizedBox(height: 12),
                                                  // Código de Registro
                                                  Row(
                                                    children: [
                                                      Icon(Icons.badge_outlined,
                                                          size: 14, color: Color(0xFF7F8C8D)),
                                                      SizedBox(width: 6),
                                                      Text(
                                                        'Código: ${profesional.codigoRegistro ?? "No asignado"}',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Color(0xFF7F8C8D),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 8),
                                                  // Fecha de Registro
                                                  Row(
                                                    children: [
                                                      Icon(Icons.calendar_today_outlined,
                                                          size: 14, color: Color(0xFF7F8C8D)),
                                                      SizedBox(width: 6),
                                                      Text(
                                                        'Registrado: ${_formatFechaRegistro(profesional.fechaRegistro)}',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Color(0xFF7F8C8D),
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
                                        onPressed: () =>
                                            _navigateToDetail(profesional),
                                        tooltip: 'Ver Perfil',
                                      ),
                                      if (profesional.estado == 'pendiente') ...[
                                        IconButton(
                                          icon: Icon(Icons.check,
                                              color: Color(0xFF2FC66F)),
                                          onPressed: () async {
                                            try {
                                              await ApiService.approveProfesional(profesional.id ?? 0);
                                              if (mounted) {
                                                _refreshProfesionales();
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Profesional aprobado')),
                                                );
                                              }
                                            } catch (e) {
                                              if (mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Error: $e')),
                                                );
                                              }
                                            }
                                          },
                                          tooltip: 'Aprobar',
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.close,
                                              color: Color(0xFFE74C3C)),
                                          onPressed: () =>
                                              _showRejectDialog(profesional),
                                          tooltip: 'Rechazar',
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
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

  void _showRejectDialog(Profesional profesional) {
    final TextEditingController motivoController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Rechazar Profesional'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ingresa el motivo del rechazo para ${profesional.nombre}:',
              style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
            ),
            SizedBox(height: 16),
            TextField(
              controller: motivoController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Motivo del rechazo...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (motivoController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Por favor ingresa un motivo')),
                );
                return;
              }

              try {
                await ApiService.rejectProfesional(
                  profesional.id ?? 0,
                  motivo: motivoController.text.trim(),
                );
                Navigator.of(context).pop();
                _refreshProfesionales();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Profesional rechazado y email enviado'),
                    backgroundColor: Color(0xFF2FC66F),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text(
              'Rechazar',
              style: TextStyle(color: Color(0xFFE74C3C)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String estado, String label, bool isActive) {
    return GestureDetector(
      onTap: () => _changeEstado(estado),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Color(0xFF041A54) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Color(0xFF041A54) : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Color(0xFF7F8C8D),
          ),
        ),
      ),
    );
  }
}
