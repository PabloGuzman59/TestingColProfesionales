import 'package:flutter/material.dart';
import '../../../services/api_service.dart';

class NotificacionesScreen extends StatefulWidget {
  final int profesionalId;

  const NotificacionesScreen({
    Key? key,
    required this.profesionalId,
  }) : super(key: key);

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  List<Map<String, dynamic>> _notificaciones = [];
  bool _isLoading = true;
  bool _filterUnread = false;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotificaciones();
  }

  Future<void> _loadNotificaciones() async {
    try {
      setState(() => _isLoading = true);
      final response = await ApiService.getNotificaciones(
        widget.profesionalId,
        leida: _filterUnread ? false : null,
      );
      if (response['success']) {
        final List<dynamic> rawList = response['notificaciones'] ?? [];
        // Convertir cada notificación para que 'leida' sea bool
        final List<Map<String, dynamic>> normalized = rawList.map((item) {
          final map = Map<String, dynamic>.from(item);
          // Convertir leida: si es int (0/1) o null a bool
          final leidaValue = map['leida'];
          if (leidaValue is int) {
            map['leida'] = leidaValue == 1;
          } else if (leidaValue == null) {
            map['leida'] = false;
          } else if (leidaValue is bool) {
            // ya está bien
          } else {
            map['leida'] = false; // fallback
          }
          return map;
        }).toList();

        setState(() {
          _notificaciones = normalized;
          _unreadCount = _notificaciones.where((n) => n['leida'] == false).length;
        });
      }
    } catch (e) {
      print('[v0] Error loading notifications: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar notificaciones: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markAsRead(int notificacionId) async {
    try {
      final response = await ApiService.markNotificationAsRead(
        notificacionId, 
        widget.profesionalId
      );
      if (response['success']) {
        _loadNotificaciones(); // recargar
      }
    } catch (e) {
      print('[v0] Error marking as read: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al marcar como leída: $e')),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      final response = await ApiService.markAllNotificationsAsRead(widget.profesionalId);
      if (response['success']) {
        _loadNotificaciones();
      }
    } catch (e) {
      print('[v0] Error marking all as read: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al marcar todas como leídas: $e')),
        );
      }
    }
  }

  void _toggleFilter() {
    setState(() {
      _filterUnread = !_filterUnread;
      _loadNotificaciones();
    });
  }

  String _getTipoLabel(String tipo) {
    switch (tipo) {
      case 'defensa_creada':
        return '📋 Nueva Defensa Disponible';
      case 'postulacion_aceptada':
        return '✅ Postulación Aceptada';
      case 'postulacion_rechazada':
        return '❌ Postulación Rechazada';
      case 'admin_postulacion':
        return '👨‍💼 Postulación del Admin';
      case 'pago_realizado':
        return '💰 Pago Realizado';
      default:
        return tipo;
    }
  }

  String _getNotificacionIcon(String tipo) {
    switch (tipo) {
      case 'defensa_creada':
        return '📋';
      case 'postulacion_aceptada':
        return '✅';
      case 'postulacion_rechazada':
        return '❌';
      case 'admin_postulacion':
        return '👨‍💼';
      case 'pago_realizado':
        return '💰';
      default:
        return '🔔';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        actions: [
          IconButton(
            icon: Icon(
              _filterUnread ? Icons.filter_alt : Icons.filter_alt_outlined,
              color: _filterUnread ? const Color(0xFF041A54) : Colors.grey,
            ),
            tooltip: 'Mostrar solo no leídas',
            onPressed: _toggleFilter,
          ),
          if (_notificaciones.isNotEmpty && _unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Marcar todo',
                style: TextStyle(color: Color(0xFF041A54)),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notificaciones.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.notifications_none,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        _filterUnread 
                            ? 'No hay notificaciones no leídas' 
                            : 'Sin notificaciones',
                        style: const TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      if (_filterUnread)
                        TextButton(
                          onPressed: _toggleFilter,
                          child: const Text('Ver todas las notificaciones'),
                        ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadNotificaciones,
                  child: ListView.builder(
                    itemCount: _notificaciones.length,
                    itemBuilder: (context, index) {
                      final notif = _notificaciones[index];
                      final leida = notif['leida'] as bool; // ahora es bool seguro
                      final tipo = notif['tipo'] as String? ?? '';
                      final titulo = notif['titulo'] as String? ?? '';
                      final mensaje = notif['mensaje'] as String? ?? '';
                      final motivo = notif['motivo'];
                      final fecha = notif['created_at'];
                      final notificacionId = notif['id'];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        elevation: leida ? 0 : 2,
                        color: leida ? Colors.white : Colors.blue.shade50,
                        child: InkWell(
                          onTap: !leida ? () => _markAsRead(notificacionId) : null,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: leida 
                                        ? Colors.grey.shade100 
                                        : Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _getNotificacionIcon(tipo),
                                      style: const TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        titulo,
                                        style: TextStyle(
                                          fontWeight: leida 
                                              ? FontWeight.normal 
                                              : FontWeight.bold,
                                          fontSize: 16,
                                          color: const Color(0xFF2C3E50),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        mensaje,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: leida 
                                              ? Colors.grey.shade600 
                                              : const Color(0xFF2C3E50),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (motivo != null && motivo.toString().isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            'Motivo: $motivo',
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          _formatDate(fecha),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!leida)
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF041A54),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  String _formatDate(dynamic dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString.toString());
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) {
        return 'Hace un momento';
      } else if (diff.inMinutes < 60) {
        return 'Hace ${diff.inMinutes} ${diff.inMinutes == 1 ? 'minuto' : 'minutos'}';
      } else if (diff.inHours < 24) {
        return 'Hace ${diff.inHours} ${diff.inHours == 1 ? 'hora' : 'horas'}';
      } else if (diff.inDays < 7) {
        return 'Hace ${diff.inDays} ${diff.inDays == 1 ? 'día' : 'días'}';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateString.toString();
    }
  }

  @override
  void dispose() {
    // Al cerrar, devolvemos true para que el panel padre refresque contador si es necesario
    Navigator.of(context).pop(true);
    super.dispose();
  }
}
