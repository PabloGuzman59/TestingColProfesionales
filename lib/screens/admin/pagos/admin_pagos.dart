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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          '${completedDefenses.length} defensas aguardando registro de pago',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7F8C8D),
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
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
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF2FC66F).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Completada',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2FC66F),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.monetization_on, size: 14, color: Color(0xFF2FC66F)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Monto (Bs.)',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF7F8C8D)),
                                  ),
                                  SizedBox(width: 16),
                                  Text(
                                    (pago['monto_pagado'] ?? 0).toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF041A54),
                                    ),
                                  ),
                                ],
                              ),
                              if (pago['constancia_asistencia'] != null) ...[
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.check_circle, size: 14, color: Color(0xFF2FC66F)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Constancia: Subida',
                                      style: TextStyle(fontSize: 11, color: Color(0xFF2FC66F), fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ],
                              if (pago['comprobante'] != null && pago['comprobante'].toString().isNotEmpty) ...[
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.receipt, size: 14, color: Color(0xFF4A90E2)),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _showFilePreview(context, pago['comprobante']),
                                        child: Text(
                                          'Comprobante: ${pago['comprobante']}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF4A90E2),
                                            fontWeight: FontWeight.w600,
                                            decoration: TextDecoration.underline,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: pago['id'] != null && pago['id'] != 0 && pago['estado'] == 'pagado'
                                      ? () => _showPaymentDetailsModal(context, pago)
                                      : () => _showPaymentDialog(pago),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: pago['id'] != null && pago['id'] != 0 && pago['estado'] == 'pagado'
                                        ? Color(0xFF2FC66F)
                                        : Color(0xFF4A90E2),
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  child: Text(
                                    pago['id'] != null && pago['id'] != 0 && pago['estado'] == 'pagado'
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
              SizedBox(height: 16),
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
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Archivo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              if (fileName.toLowerCase().endsWith('.png') ||
                  fileName.toLowerCase().endsWith('.jpg') ||
                  fileName.toLowerCase().endsWith('.jpeg') ||
                  fileName.toLowerCase().endsWith('.gif'))
                Image.network(
                  'http://localhost:5000/uploads/$fileName',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Column(
                    children: [
                      Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('No se puede cargar la imagen'),
                      SizedBox(height: 8),
                      Text(fileName, style: TextStyle(fontSize: 10)),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Icon(Icons.file_present, size: 48, color: Colors.blue),
                    SizedBox(height: 8),
                    Text(fileName, textAlign: TextAlign.center),
                  ],
                ),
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
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pago Registrado',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Profesional: ${pago['profesional']['nombre_completo']}',
                style: TextStyle(fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                'Estudiante: ${pago['defensa']['estudiante']}',
                style: TextStyle(fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                'Monto: Bs. ${pago['monto_pagado']}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF2FC66F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Estado: ${pago['estado'].toUpperCase()}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2FC66F),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (pago['constancia_asistencia'] != null) ...[
                SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _showFilePreview(context, pago['constancia_asistencia']),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF2FC66F).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFF2FC66F)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Color(0xFF2FC66F)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pago['constancia_asistencia'],
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF2FC66F),
                              decoration: TextDecoration.underline,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (pago['comprobante'] != null) ...[
                SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _showFilePreview(context, pago['comprobante']),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF4A90E2).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Color(0xFF4A90E2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.receipt, color: Color(0xFF4A90E2)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pago['comprobante'],
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF4A90E2),
                              decoration: TextDecoration.underline,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4A90E2),
                    ),
                    child: Text('Cerrar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
