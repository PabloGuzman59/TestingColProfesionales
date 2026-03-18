import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/pago_model.dart';
import 'package:intl/intl.dart';

class HistorialTab extends StatefulWidget {
  final int profesionalId;

  const HistorialTab({
    Key? key,
    required this.profesionalId,
  }) : super(key: key);

  @override
  State<HistorialTab> createState() => _HistorialTabState();
}

class _HistorialTabState extends State<HistorialTab> {
  List<Pago> _pagos = [];
  bool _isLoading = true;
  double _totalGanado = 0.0;
  double _pendiente = 0.0;

  @override
  void initState() {
    super.initState();
    _loadHistorial();
  }

  Future<void> _loadHistorial() async {
    try {
      final response = await ApiService.getPagosHistorial(widget.profesionalId);
      if (response['success']) {
        final pagosList = (response['pagos'] as List)
            .map((p) => Pago.fromJson(p))
            .toList();
        
        double ganado = 0.0;
        double pendiente = 0.0;

        for (var pago in pagosList) {
          if (pago.estado == 'pagado') {
            ganado += pago.montoPagado ?? 0.0;
          } else if (pago.estado == 'pendiente') {
            pendiente += pago.montoPagado ?? 0.0;
          }
        }

        setState(() {
          _pagos = pagosList;
          _totalGanado = ganado;
          _pendiente = pendiente;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('[v0] Error loading payment history: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return ListView(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(16),
      children: [
        // Summary Cards
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.attach_money,
                label: 'Total Ganado',
                amount: 'Bs. ${_totalGanado.toStringAsFixed(2)}',
                color: Color(0xFF2FC66F),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.schedule,
                label: 'Pendiente',
                amount: 'Bs. ${_pendiente.toStringAsFixed(2)}',
                color: Color(0xFFFFA500),
              ),
            ),
          ],
        ),
        SizedBox(height: 24),
        // Completed Defenses
        if (_pagos.isNotEmpty) ...[
          Text(
            'Defensas Completadas (${_pagos.length})',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          SizedBox(height: 12),
          ..._pagos.map((pago) => _buildPagoCard(pago)).toList(),
        ] else
          Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'No tienes pagos registrados aún',
                style: TextStyle(color: Color(0xFF999999)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String amount,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 12),
          Text(
            amount,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagoCard(Pago pago) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final statusColor = _getStatusColor(pago.estado ?? 'pendiente');
    final statusLabel = _getStatusLabel(pago.estado ?? 'pendiente');

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Defensa #${pago.defensaId}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            'Fecha de Pago',
            pago.fechaPago != null ? dateFormat.format(pago.fechaPago!) : 'No pagado',
          ),
          SizedBox(height: 8),
          _buildDetailRow(
            'Monto',
            'Bs. ${pago.montoPagado?.toStringAsFixed(2) ?? '0.00'}',
          ),
          if (pago.comprobante != null && pago.comprobante!.isNotEmpty) ...[
            SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                // Ver comprobante
              },
              child: Row(
                children: [
                  Icon(Icons.attach_file, size: 16, color: Color(0xFF4A90E2)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ver Comprobante de Pago',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4A90E2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF666666),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String estado) {
    switch (estado) {
      case 'pagado':
        return Color(0xFF2FC66F);
      case 'rechazado':
        return Color(0xFFFF6B6B);
      default:
        return Color(0xFFFFA500);
    }
  }

  String _getStatusLabel(String estado) {
    switch (estado) {
      case 'pagado':
        return 'Pagado';
      case 'rechazado':
        return 'Rechazado';
      default:
        return 'Pendiente';
    }
  }
}
