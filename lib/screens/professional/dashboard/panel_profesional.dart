import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import '../../auth/login.dart';
import '../../auth/cambiar_contrasena.dart' as cambiar_mod;
import 'disponibles_tab.dart';
import 'mis_defensas_tab.dart';
import 'historial_tab.dart';
import 'horarios_tab.dart';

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

  @override
  void initState() {
    super.initState();
    _loadProfesionalData();
    _loadStats();
  }
  
  @override
  void dispose() {
    super.dispose();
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
      // Load defensas disponibles
      final defensasResult = await ApiService.getDefensasDisponibles();
      int disponibles = 0;
      if (defensasResult['success'] == true) {
        disponibles = (defensasResult['defensas'] as List).length;
      }
      
      // Load mis defensas from the professional endpoint
      final misDefensasResult = await ApiService.getMisDefensas(widget.profesionalId);
      int misDefensas = 0;
      int completadas = 0;
      if (misDefensasResult['success'] == true) {
        final postulaciones = (misDefensasResult['postulaciones'] as List);
        misDefensas = postulaciones.length;
        // Count completed/accepted ones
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Panel Profesional'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF2C3E50),
        actions: [
          IconButton(
            icon: Icon(Icons.lock_outline, color: Color(0xFF2C3E50)),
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
            icon: Icon(Icons.logout, color: Color(0xFF2C3E50)),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  title: Text('Cerrar Sesión'),
                  content: Text('¿Estás seguro de que deseas cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => Login()),
                        );
                      },
                      child: Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Greeting Card
            Container(
              margin: EdgeInsets.fromLTRB(16, 20, 16, 24),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.waving_hand,
                        color: Color(0xFF4A90E2),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Hola, ${_profesional?.nombre}!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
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
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard(
                    icon: Icons.calendar_today,
                    label: 'Disponibles',
                    value: _defensasDisponibles.toString(),
                    color: Color(0xFF4A90E2),
                  ),
                  _buildStatCard(
                    icon: Icons.assignment,
                    label: 'Mis Defensas',
                    value: _misDefensas.toString(),
                    color: Color(0xFF9B6FFF),
                  ),
                  _buildStatCard(
                    icon: Icons.check_circle,
                    label: 'Completadas',
                    value: _defensasCompletadas.toString(),
                    color: Color(0xFF2FC66F),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // Tab Navigation
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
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
            SizedBox(height: 16),
            // Tab Content
            _buildTabContent(),
          ],
        ),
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
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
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
        margin: EdgeInsets.only(right: 12),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF4A90E2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Color(0xFF4A90E2) : Color(0xFFE0E0E0),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Color(0xFF2C3E50),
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
