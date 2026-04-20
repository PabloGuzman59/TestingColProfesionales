// En panel_profesional.dart
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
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
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF041A54).withOpacity(0.1),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFF041A54),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Mi Panel',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined, color: Color(0xFF041A54)),
                if (_notificacionesPendientes > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE74C3C),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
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

              if (result == true) {
                _loadNotificacionesPendientes();
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF2C3E50)),
            onSelected: (value) {
              if (value == 'cambiar_contrasena') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => cambiar_mod.CambiarContrasenaScreen(
                      usuarioId: widget.profesionalId,
                      esPrivilegido: false,
                    ),
                  ),
                );
              } else if (value == 'logout') {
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
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await AuthService.logout();
                          if (context.mounted) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (context) => const Login()),
                            );
                          }
                        },
                        child: const Text('Cerrar Sesión',
                            style: TextStyle(color: Color(0xFFE74C3C))),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'cambiar_contrasena',
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: Color(0xFF041A54), size: 20),
                    SizedBox(width: 12),
                    Text('Cambiar Contraseña'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Color(0xFFE74C3C), size: 20),
                    SizedBox(width: 12),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Greeting Card mejorado
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF041A54),
                  Color(0xFF2980B9),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF041A54).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.waving_hand,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Bienvenido, ${_profesional?.nombre}!',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Explora defensas disponibles y gestiona tu participación académica',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFECF0F1),
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          // Stats Cards mejorados
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  icon: Icons.calendar_today,
                  label: 'Disponibles',
                  value: _defensasDisponibles.toString(),
                  color: const Color(0xFF041A54),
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
                  color: const Color(0xFF27AE60),
                ),
              ],
            ),
          ),
          // Tab Navigation mejorado
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          const SizedBox(height: 12),
          // Tab Content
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
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF041A54) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF041A54)
                : const Color(0xFFE0E0E0),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF041A54).withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2C3E50),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.2,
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
