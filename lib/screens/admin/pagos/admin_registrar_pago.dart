import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../../services/api_service.dart';
import 'package:intl/intl.dart';

class AdminRegistrarPagoScreen extends StatefulWidget {
  final Map<String, dynamic> defensa;

  const AdminRegistrarPagoScreen({
    Key? key,
    required this.defensa,
  }) : super(key: key);

  @override
  State<AdminRegistrarPagoScreen> createState() => _AdminRegistrarPagoScreenState();
}

class _AdminRegistrarPagoScreenState extends State<AdminRegistrarPagoScreen> {
  late TextEditingController _montoController;
  bool _isLoading = false;
  File? _comprobanteFile;
  bool _isSubmitting = false;
  bool _pagoExistente = false;
  late Future<bool> _checkPagoFuture;

  @override
  void initState() {
    super.initState();
    _montoController = TextEditingController();
    _checkPagoFuture = _checkPagoExistente();
  }

  Future<bool> _checkPagoExistente() async {
    try {
      final defensaId = widget.defensa['defensa_id'] as int? ?? 0;
      final profesionalId = widget.defensa['profesional_id'] as int? ?? 0;
      
      if (profesionalId == 0 || defensaId == 0) {
        return false;
      }

      final response = await ApiService.verificarPagoExistente(
        profesionalId: profesionalId,
        defensaId: defensaId,
      );

      final existe = response['existe'] ?? false;
      if (mounted) {
        setState(() {
          _pagoExistente = existe;
        });
      }
      return existe;
    } catch (e) {
      print('[v0] Error checking payment: $e');
      return false;
    }
  }

  Future<void> _seleccionarComprobante() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _comprobanteFile = File(result.files.first.path!);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _registrarPagos() async {
    try {
      final monto = double.tryParse(_montoController.text);
      if (monto == null || monto <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ingresa un monto válido')),
        );
        return;
      }

      if (_comprobanteFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selecciona un comprobante')),
        );
        return;
      }

      if (!mounted) return;

      setState(() => _isSubmitting = true);

      // Registrar pago para la defensa completa
      final defensaId = widget.defensa['defensa_id'] as int? ?? 0;
      final profesionalId = widget.defensa['profesional_id'] as int? ?? 0;
      
      if (profesionalId == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: No se encontró el profesional')),
        );
        return;
      }
      
      final response = await ApiService.crearPago(
        profesionalId: profesionalId,
        defensaId: defensaId,
        monto: monto,
        comprobante: _comprobanteFile,
      );

      if (!mounted) return;

      setState(() => _isSubmitting = false);

      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pago registrado exitosamente'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar pago: ${response['message']}')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrar Pago'),
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF041A54),
        elevation: 0,
      ),
      body: FutureBuilder<bool>(
        future: _checkPagoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (_pagoExistente) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 40),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF2FC66F).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Color(0xFF2FC66F), width: 2),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 60,
                          color: Color(0xFF2FC66F),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Pago Ya Registrado',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2FC66F),
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Esta defensa ya tiene un pago registrado. No es posible registrar múltiples pagos para la misma defensa.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF2FC66F),
                          ),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2FC66F),
                            padding: EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'Volver',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return _isLoading
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Defensa Info
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información de Defensa',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 12),
                          _buildInfoRow(
                            'Estudiante:',
                            widget.defensa['defensa']['estudiante'] ?? 'N/A',
                          ),
                          SizedBox(height: 8),
                          _buildInfoRow(
                            'Tipo:',
                            widget.defensa['defensa']['tipo_documento'] ?? 'N/A',
                          ),
                          SizedBox(height: 8),
                          _buildInfoRow(
                            'Monto Total de Defensa:',
                            'Bs. ${widget.defensa['monto_pagado'].toString()}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Monto
                  Text(
                    'Monto de Pago por Defensa (Bs.)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _montoController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Ingresa el monto',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixText: 'Bs. ',
                    ),
                  ),
                  SizedBox(height: 20),
                  // Comprobante
                  Text(
                    'Comprobante de Pago',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _comprobanteFile != null
                            ? Color(0xFF2FC66F)
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _comprobanteFile != null ? Icons.check_circle : Icons.upload_file,
                          size: 32,
                          color: _comprobanteFile != null
                              ? Color(0xFF2FC66F)
                              : Colors.grey[400],
                        ),
                        SizedBox(height: 8),
                        Text(
                          _comprobanteFile != null
                              ? _comprobanteFile!.path.split('/').last
                              : 'No se ha seleccionado archivo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: _comprobanteFile != null
                                ? Color(0xFF2FC66F)
                                : Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _seleccionarComprobante,
                          icon: Icon(Icons.folder_open),
                          label: Text('Seleccionar Archivo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4A90E2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text('Cancelar'),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _registrarPagos,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2FC66F),
                            padding: EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            _isSubmitting ? 'Registrando...' : 'Registrar Pagos',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                    ],
                  ),
                );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
        ),
      ],
    );
  }
}
