// En panel_profesional.dart
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import '../../auth/login.dart';
import '../../auth/cambiar_contrasena.dart' as cambiar_mod;
import 'disponibles_tab.dart';
import 'mis_defensas_tab.dart';
import 'historial_tab.dart';
import 'horarios_tab.dart';
import '../notifications/notificaciones_screen.dart';

class PanelProfesional extends StatefulWidget {
  final int profesionalId;

  const PanelProfesional({
    Key? key,
    required this.profesionalId,
  }) : super(key: key);

  @override
  State<PanelProfesional> createState() => _PanelProfesionalState();
}

class _PanelProfesionalState extends State<PanelProfesional> {
  Profesional? _profesional;
  bool _isLoading = true;
  int _selectedTab = 0;
  int _defensasDisponibles = 0;
  int _misDefensas = 0;
  int _defensasCompletadas = 0;
  int _notificacionesPendientes = 0;

  @override
  void initState() {
    super.initState();
    _loadProfesionalData();
    _loadStats();
    _loadNotificacionesPendientes();
  }

  Future<void> _loadProfesionalData() async {
    try {
      final response = await ApiService.getProfesionalDetail(widget.profesionalId);
      if (response['success']) {
        setState(() {
          _profesional = Profesional.fromJson(response['profesional']);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('[v0] Error loading professional data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStats() async {
    try {
      final defensasResult = await ApiService.getDefensasDisponibles();
      int disponibles = 0;
      if (defensasResult['success'] == true) {
        disponibles = (defensasResult['defensas'] as List).length;
      }
      
      final misDefensasResult = await ApiService.getMisDefensas(widget.profesionalId);
      int misDefensas = 0;
      int completadas = 0;
      if (misDefensasResult['success'] == true) {
        final postulaciones = (misDefensasResult['postulaciones'] as List);
        misDefensas = postulaciones.length;
        completadas = postulaciones.where((p) => p['estado'] == 'aceptado').length;
      }

      if (mounted) {
        setState(() {
          _defensasDisponibles = disponibles;
          _misDefensas = misDefensas;
          _defensasCompletadas = completadas;
        });
      }
    } catch (e) {
      print('[v0] Error loading stats: $e');
    }
  }

  Future<void> _loadNotificacionesPendientes() async {
    try {
      final response = await ApiService.getNotificacionesNoLeidas(widget.profesionalId);
      if (response['success'] == true) {
        setState(() {
          _notificacionesPendientes = response['count'] ?? 0;
        });
      }
    } catch (e) {
      print('[v0] Error loading notifications count: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Stack(
            children: [
              const Icon(Icons.notifications_outlined, color: Color(0xFF4A90E2)),
              if (_notificacionesPendientes > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      _notificacionesPendientes > 9 ? '9+' : '$_notificacionesPendientes',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          tooltip: 'Notificaciones',
          onPressed: () async {
            final result = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => NotificacionesScreen(
                  profesionalId: widget.profesionalId,
                ),
              ),
            );
            
            // Recargar contador al volver de notificaciones
            if (result == true) {
              _loadNotificacionesPendientes();
            }
          },
        ),
        title: const Text('Panel Profesional'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline, color: Color(0xFF2C3E50)),
            tooltip: 'Cambiar Contraseña',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => cambiar_mod.CambiarContrasenaScreen(
                    usuarioId: widget.profesionalId,
                    esPrivilegido: false,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF2C3E50)),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  title: const Text('Cerrar Sesión'),
                  content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const Login()),
                        );
                      },
                      child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Greeting Card
          Container(
            margin: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.waving_hand,
                      color: Color(0xFF4A90E2),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Hola, ${_profesional?.nombre}!',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explora defensas disponibles y gestiona tu calendario',
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF7F8C8D),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Stats Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  icon: Icons.calendar_today,
                  label: 'Disponibles',
                  value: _defensasDisponibles.toString(),
                  color: const Color(0xFF4A90E2),
                ),
                _buildStatCard(
                  icon: Icons.assignment,
                  label: 'Mis Defensas',
                  value: _misDefensas.toString(),
                  color: const Color(0xFF9B6FFF),
                ),
                _buildStatCard(
                  icon: Icons.check_circle,
                  label: 'Completadas',
                  value: _defensasCompletadas.toString(),
                  color: const Color(0xFF2FC66F),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Tab Navigation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTab('Disponibles', 0),
                  _buildTab('Mis Defensas', 1),
                  _buildTab('Historial', 2),
                  _buildTab('Horarios', 3),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Tab Content - IMPORTANTE: Expanded para darle altura al contenido
          Expanded(
            child: _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7F8C8D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTab = index);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4A90E2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF4A90E2) : const Color(0xFFE0E0E0),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2C3E50),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return DisponiblesTab(profesionalId: widget.profesionalId);
      case 1:
        return MisDefensasTab(profesionalId: widget.profesionalId);
      case 2:
        return HistorialTab(profesionalId: widget.profesionalId);
      case 3:
        return HorariosTab(profesionalId: widget.profesionalId);
      default:
        return Container();
    }
  }
}