import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/pago_model.dart';
import 'admin_subir_comprobante.dart';

class AdminPagosScreen extends StatefulWidget {
  const AdminPagosScreen({super.key});

  @override
  State<AdminPagosScreen> createState() => _AdminPagosScreenState();
}

class _AdminPagosScreenState extends State<AdminPagosScreen> {
  late Future<List<Pago>> futurePagos;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futurePagos = apiService.getPagos();
  }

  void _refreshPagos() {
    setState(() {
      futurePagos = apiService.getPagos();
    });
  }

  void _navigateToUploadComprobante(Pago pago) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminSubirComprobanteScreen(pago: pago),
      ),
    );
    if (result == true) {
      _refreshPagos();
    }
  }

  void _showCreatePaymentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Crear Nuevo Pago'),
        content: Text('Funcionalidad de crear pagos en desarrollo'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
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
      case 'comprobante_subido':
        return Color(0xFFF5A623);
      default:
        return Color(0xFF4A90E2);
    }
  }

  String _getStatusLabel(String estado) {
    switch (estado.toLowerCase()) {
      case 'comprobante_subido':
        return 'COMPROBANTE SUBIDO';
      default:
        return estado.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePaymentDialog,
        backgroundColor: Color(0xFF4A90E2),
        child: Icon(Icons.add),
      ),
      body: FutureBuilder<List<Pago>>(
        future: futurePagos,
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
                    onPressed: _refreshPagos,
                    child: Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final pagos = snapshot.data ?? [];

          if (pagos.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _refreshPagos(),
              child: ListView(
                children: [
                  SizedBox(height: 150),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No hay pagos registrados'),
                        SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _showCreatePaymentDialog,
                          icon: Icon(Icons.add),
                          label: Text('Crear Pago'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4A90E2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _refreshPagos();
              await futurePagos;
            },
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Header Card
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.receipt, color: Color(0xFF4A90E2), size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Subir el comprobante de Pago',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2C3E50),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Pagos List
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(pagos.length, (index) {
                      final pago = pagos[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pago.nombreProfesional,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  pago.proyectoGrado,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7F8C8D),
                                  ),
                                ),
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today,
                                        size: 14, color: Color(0xFF7F8C8D)),
                                    SizedBox(width: 6),
                                    Text(
                                      '${pago.fechaPago.day}/${pago.fechaPago.month}/${pago.fechaPago.year}',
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
                                    Icon(Icons.monetization_on,
                                        size: 14, color: Color(0xFF2FC66F)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Monta Pagado (Bs.)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF7F8C8D),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Text(
                                      pago.montoPagado > 0
                                          ? pago.montoPagado.toStringAsFixed(2)
                                          : pago.monto.toStringAsFixed(2),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Comprobante',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Center(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _navigateToUploadComprobante(pago),
                                    icon: Icon(Icons.download),
                                    label: Text('Subir Archivo'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFFE8E8E8),
                                      foregroundColor: Color(0xFF7F8C8D),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () =>
                                            _navigateToUploadComprobante(pago),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0xFF4A90E2),
                                          padding: EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: Text(
                                          'Registrar Pago',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {},
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          side: BorderSide(
                                            color: Color(0xFF4A90E2),
                                          ),
                                        ),
                                        child: Text(
                                          'Cancelar',
                                          style: TextStyle(
                                            color: Color(0xFF4A90E2),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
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

                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
