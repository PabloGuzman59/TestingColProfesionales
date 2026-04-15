import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/pago_model.dart';
import 'admin_subir_comprobante.dart';
import 'admin_registrar_pago.dart';

class AdminPagosScreen extends StatefulWidget {
  const AdminPagosScreen({super.key});

  @override
  State<AdminPagosScreen> createState() => _AdminPagosScreenState();
}

class _AdminPagosScreenState extends State<AdminPagosScreen> {
  late Future<Map<String, dynamic>> futureCompletedDefenses;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureCompletedDefenses = ApiService.getCompletedDefensePayments();
  }

  void _refreshPagos() {
    setState(() {
      futureCompletedDefenses = ApiService.getCompletedDefensePayments();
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
      body: _buildCompletedDefensesContent(),
    );
  }

  Widget _buildCompletedDefensesContent() {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureCompletedDefenses,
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

        final data = snapshot.data ?? {'pagos': []};
        final completedDefenses = (data['pagos'] as List?) ?? [];

        if (completedDefenses.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => _refreshPagos(),
            child: ListView(
              children: [
                SizedBox(height: 150),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 48, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No hay defensas completadas pendientes de pago'),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _refreshPagos(),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.receipt, color: Color(0xFF041A54), size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Defensas Completadas - Pagos Pendientes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF041A54),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(completedDefenses.length, (index) {
                    final pago = completedDefenses[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pago['profesional']['nombre_completo'] ?? 'Profesional',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF041A54),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                pago['defensa']['estudiante'] ?? 'Estudiante',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7F8C8D),
                                ),
                              ),
                              SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: pago['id'] != null &&
                                          pago['id'] != 0 &&
                                          pago['estado'] == 'pagado'
                                      ? () => _showPaymentDetailsModal(context, pago)
                                      : () => _showPaymentDialog(pago),
                                  child: Text(
                                    pago['estado'] == 'pagado'
                                        ? 'Ver Pago Registrado'
                                        : 'Registrar Pago',
                                  ),
                                ),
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
    );
  }

  void _showPaymentDialog(dynamic pago) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminRegistrarPagoScreen(
          defensa: pago as Map<String, dynamic>,
        ),
      ),
    );

    if (result == true) {
      _refreshPagos();
    }
  }

  void _showFilePreview(BuildContext context, String fileName) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(fileName),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentDetailsModal(BuildContext context, dynamic pago) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pago Registrado'),
              SizedBox(height: 16),
              Text('Monto: Bs. ${pago['monto_pagado']}'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}