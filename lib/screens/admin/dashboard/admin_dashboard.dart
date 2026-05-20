import 'package:flutter/material.dart';
import '../defensas/admin_defensas.dart';
import '../profesionales/admin_profesionales.dart';
import '../pagos/admin_pagos.dart';
import '../../auth/login.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../notifications/admin_notificaciones.dart' as admin_notif;
import '../notifications/admin_whatsapp_reminders.dart' as admin_whatsapp;

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService apiService = ApiService();
  int defensasAbiertas = 0;
  int profesionalesPendientes = 0;
  int defensasCompletadas = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final defensas = await apiService.getDefensas();
      final profesionales = await apiService.getProfesionales();
      
      // Debug: imprimir estados para verificar valores
      print('[v0] Total defensas: ${defensas.length}');
      if (defensas.isNotEmpty) {
        print('[v0] Estados de defensas: ${defensas.map((d) => d.estado).toSet().toList()}');
      }
      
      // Usar toLowerCase() para comparaciones más flexibles
      int abiertos = defensas.where((d) => 
        d.estado.toLowerCase() == 'abierta' || 
        d.estado.toLowerCase() == 'activa' ||
        d.estado.toLowerCase() == 'pendiente'
      ).length;
      int pendientes = profesionales.where((p) => 
        p.estado.toLowerCase() == 'pendiente'
      ).length;
      int completadas = defensas.where((d) => 
        d.estado.toLowerCase() == 'completada' || 
        d.estado.toLowerCase() == 'finalizada'
      ).length;
      
      print('[v0] Stats - Abiertas: $abiertos, Pendientes: $pendientes, Completadas: $completadas');
      
      setState(() {
        defensasAbiertas = abiertos;
        profesionalesPendientes = pendientes;
        defensasCompletadas = completadas;
      });
    } catch (e) {
      print('[v0] Error loading stats: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF041A54).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.admin_panel_settings,
                color: Color(0xFF041A54),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Panel Administrativo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFF041A54)),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          border: Border(
                              bottom: BorderSide(color: Color(0xFFE8EAED))),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF041A54).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.notifications,
                                  color: Color(0xFF041A54)),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Funciones Especiales',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications,
                            color: Color(0xFF041A54)),
                        title: const Text('Notificaciones'),
                        subtitle: const Text('Postulaciones y constancias'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const admin_notif.AdminNotificaciones(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.message,
                            color: Color(0xFF27AE60)),
                        title: const Text('WhatsApp Recordatorios'),
                        subtitle:
                            const Text('Enviar recordatorios de defensas'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const admin_whatsapp.AdminWhatsappReminders(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 0),
                      ListTile(
                        leading: const Icon(Icons.close,
                            color: Color(0xFF7F8C8D)),
                        title: const Text('Cerrar'),
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF2C3E50)),
            onSelected: (value) {
              if (value == 'logout') {
                showDialog(
                  context: context,
                  builder: (BuildContext context) => AlertDialog(
                    title: const Text('Cerrar Sesión'),
                    content: const Text(
                        '¿Estás seguro de que deseas cerrar sesión?'),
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
                              MaterialPageRoute(builder: (context) => Login()),
                            );
                          }
                        },
                        child: const Text('Cerrar Sesión',
                            style:
                                TextStyle(color: Color(0xFFE74C3C))),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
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
          // Welcome Section mejorada
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF041A54),
                  Color(0xFF2980B9),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF041A54).withOpacity(0.2),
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
                        Icons.check_circle,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Bienvenido',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gestiona defensas académicas, profesionales y pagos de forma eficiente',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFECF0F1),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          // Stats Section mejorada
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  icon: Icons.description,
                  number: defensasAbiertas.toString(),
                  label: 'Defensas\nAbiertas',
                  color: const Color(0xFF041A54),
                ),
                _buildStatCard(
                  icon: Icons.people,
                  number: profesionalesPendientes.toString(),
                  label: 'Pendientes',
                  color: const Color(0xFFF39C12),
                ),
                _buildStatCard(
                  icon: Icons.check_circle,
                  number: defensasCompletadas.toString(),
                  label: 'Completadas',
                  color: const Color(0xFF27AE60),
                ),
              ],
            ),
          ),

          // Tab Bar mejorado
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Defensas'),
                Tab(text: 'Profesionales'),
                Tab(text: 'Pagos'),
              ],
              labelColor: const Color(0xFF041A54),
              unselectedLabelColor: const Color(0xFF7F8C8D),
              indicatorColor: const Color(0xFF041A54),
              indicatorWeight: 3,
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                AdminDefensasScreen(),
                AdminProfesionalesScreen(),
                AdminPagosScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String number,
    required String label,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              number,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 8),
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
}
