import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class AdminNotificaciones extends StatefulWidget {
  const AdminNotificaciones({Key? key}) : super(key: key);

  @override
  State<AdminNotificaciones> createState() => _AdminNotificacionesState();
}

class _AdminNotificacionesState extends State<AdminNotificaciones>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _postulaciones = [];
  List<dynamic> _constancias = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadNotificaciones();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadNotificaciones() async {
    try {
      setState(() => _isLoading = true);
      final response = await ApiService.getAdminNotificaciones();
      if (response['success']) {
        final notifs = response['notificaciones'] ?? [];
        setState(() {
          _postulaciones = notifs
              .where((n) => n['tipo'] == 'postulacion')
              .toList();
          _constancias = notifs
              .where((n) => n['tipo'] == 'constancia')
              .toList();
        });
      }
    } catch (e) {
      print('[v0] Error loading notifications: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones del Admin'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF041A54),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF041A54),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Postulaciones'),
                  if (_postulaciones.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_postulaciones.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Constancias'),
                  if (_constancias.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_constancias.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPostulacionesTab(),
                _buildConstanciasTab(),
              ],
            ),
    );
  }

  Widget _buildPostulacionesTab() {
    if (_postulaciones.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.done_all, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Sin postulaciones pendientes',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotificaciones,
      child: ListView.builder(
        itemCount: _postulaciones.length,
        itemBuilder: (context, index) {
          final post = _postulaciones[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.person_add, color: Color(0xFF041A54)),
              title: Text(
                '${post['profesional_nombre']} ${post['profesional_apellido']}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Especialidad: ${post['especialidad'] ?? 'No especificada'}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Defensa: ${post['tipo_documento']} - ${post['estudiante']}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    '${post['fecha']} a las ${post['hora']}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              onTap: () {
                Navigator.pop(context, {'postulacionId': post['id']});
              },
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConstanciasTab() {
    if (_constancias.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Sin constancias pendientes',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotificaciones,
      child: ListView.builder(
        itemCount: _constancias.length,
        itemBuilder: (context, index) {
          final const_ = _constancias[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.description, color: Color(0xFFF39C12)),
              title: Text(
                '${const_['profesional_nombre']} ${const_['profesional_apellido']}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Defensa: ${const_['tipo_documento']} - ${const_['estudiante']}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Constancia: ${const_['constancia_asistencia'] != null ? 'Subida ✓' : 'Pendiente'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: const_['constancia_asistencia'] != null
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          );
        },
      ),
    );
  }
}
