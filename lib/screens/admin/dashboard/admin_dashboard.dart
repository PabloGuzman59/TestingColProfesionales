import 'package:flutter/material.dart';
import '../defensas/admin_defensas.dart';
import '../profesionales/admin_profesionales.dart';
import '../pagos/admin_pagos.dart';
import '../../auth/login.dart';
import '../../../services/api_service.dart';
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
      
      int abiertos = defensas.where((d) => d.estado == 'abierta').length;
      int pendientes = profesionales.where((p) => p.estado == 'pendiente').length;
      int completadas = defensas.where((d) => d.estado == 'completada').length;
      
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
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'Panel Administrativo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu, color: Colors.black87),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.admin_panel_settings, color: Color(0xFF4A90E2)),
                            SizedBox(width: 12),
                            Text(
                              'Opciones Admin',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: Icon(Icons.notifications, color: Color(0xFF4A90E2)),
                        title: Text('Notificaciones'),
                        subtitle: Text('Postulaciones y constancias'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const admin_notif.AdminNotificaciones(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.message, color: Color(0xFF2FC66F)),
                        title: Text('WhatsApp Recordatorios'),
                        subtitle: Text('Enviar recordatorios de defensas'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const admin_whatsapp.AdminWhatsappReminders(),
                            ),
                          );
                        },
                      ),
                      Divider(height: 0),
                      ListTile(
                        leading: Icon(Icons.home, color: Color(0xFF999999)),
                        title: Text('Volver al Panel'),
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.black87),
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
      body: Column(
        children: [
          // Welcome Section
          Container(
            color: Colors.white,
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF4A90E2), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Bienvenida',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4A90E2),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Gestiona defensas académicas y profesionales de forma eficiente',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF999999),
                  ),
                ),
              ],
            ),
          ),

          // Stats Section
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  icon: Icons.description,
                  number: defensasAbiertas.toString(),
                  label: 'Defensas\nAbiertas',
                  color: Color(0xFF4A90E2),
                ),
                _buildStatCard(
                  icon: Icons.people,
                  number: profesionalesPendientes.toString(),
                  label: 'Pendientes',
                  color: Color(0xFFF5A623),
                ),
                _buildStatCard(
                  icon: Icons.check_circle,
                  number: defensasCompletadas.toString(),
                  label: 'Completadas',
                  color: Color(0xFF2FC66F),
                ),
              ],
            ),
          ),

          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: 'Defensas'),
                Tab(text: 'Profesionales'),
                Tab(text: 'Pagos'),
              ],
              labelColor: Color(0xFF4A90E2),
              unselectedLabelColor: Color(0xFF999999),
              indicatorColor: Color(0xFF4A90E2),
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
    return Container(
      width: 100,
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          SizedBox(height: 12),
          Text(
            number,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2C3E50),
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF999999),
            ),
          ),
        ],
      ),
    );
  }
}
