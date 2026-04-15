import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import '../../../config/api_config.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class PerfilProfesional extends StatefulWidget {
  final int profesionalId;

  const PerfilProfesional({required this.profesionalId});

  @override
  _PerfilProfesionalState createState() => _PerfilProfesionalState();
}

class _PerfilProfesionalState extends State<PerfilProfesional> {
  late Future<Map<String, dynamic>> _profesionalData;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadProfesionalData();
  }

  void _loadProfesionalData() {
    setState(() {
      _profesionalData = _fetchProfesionalData();
    });
  }

  Future<Map<String, dynamic>> _fetchProfesionalData() async {
    try {
      final profesionalResult = await apiService.getProfesional(widget.profesionalId);
      final horariosResult = await ApiService.getHorarios(widget.profesionalId);
      final historialResult = await ApiService.getDefensasHistorial(widget.profesionalId);

      // Calculate total earned and pending
      final historial = historialResult['historial'] as List? ?? [];
      double totalGanado = 0;
      double pendiente = 0;

      for (var h in historial) {
        final monto = (h['monto'] as num?)?.toDouble() ?? 0;
        final estadoPago = h['estado_pago'] as String? ?? '';
        if (estadoPago.toLowerCase() == 'pagado') {
          totalGanado += monto;
        } else {
          pendiente += monto;
        }
      }

      return {
        'profesional': profesionalResult,
        'horarios': horariosResult['horarios'] ?? [],
        'historial': historial,
        'totalGanado': totalGanado,
        'pendiente': pendiente,
      };
    } catch (e) {
      throw Exception('Error loading profesional data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panel Profesional'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profesionalData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return Center(child: Text('No data found'));
          }

          final data = snapshot.data!;
          final profesional = data['profesional'] as Map<String, dynamic>;
          final horarios = data['horarios'] as List<dynamic>;
          final historial = data['historial'] as List<dynamic>;
          final totalGanado = data['totalGanado'] as double;
          final pendiente = data['pendiente'] as double;

          final nombre = profesional['nombre'] ?? 'N/A';
          final apellido = profesional['apellido'] ?? '';
          final especialidad = profesional['especialidad'] ?? 'N/A';
          final email = profesional['correo'] ?? 'N/A';
          final telefono = profesional['telefono'] ?? 'N/A';
          final codigoRegistro = profesional['codigo_registro'] ?? 'No asignado';
          final estado = profesional['estado'] ?? 'pendiente';

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Color(0xFF041A54),
                        child: Text(
                          nombre.isNotEmpty ? nombre[0].toUpperCase() : 'P',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$nombre $apellido',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              especialidad,
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7F8C8D),
                              ),
                            ),
                            SizedBox(height: 6),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: estado.toLowerCase() == 'aprobado'
                                    ? Color(0xFF041A54).withOpacity(0.1)
                                    : Color(0xFFFFA500).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                estado,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: estado.toLowerCase() == 'aprobado'
                                      ? Color(0xFF041A54)
                                      : Color(0xFFFFA500),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Contact Info
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Información de Contacto',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        SizedBox(height: 12),
                        _infoRow('Email:', email),
                        SizedBox(height: 8),
                        _infoRow('Teléfono:', telefono),
                        SizedBox(height: 8),
                        _infoRow('Código Registro:', codigoRegistro),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Earnings Cards
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Color(0xFF2FC66F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF2FC66F).withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                color: Color(0xFF2FC66F),
                                size: 28,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Total Ganado',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7F8C8D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Bs. ${totalGanado.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2FC66F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Color(0xFFFFA500).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFFFFA500).withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.pending_actions,
                                color: Color(0xFFFFA500),
                                size: 28,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Pendiente',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7F8C8D),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Bs. ${pendiente.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFFA500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  // Horarios Disponibles
                  Text(
                    'Horarios Disponibles',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 12),
                  if (horarios.isEmpty)
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Sin horarios configurados',
                          style: TextStyle(
                            color: Color(0xFF999999),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: horarios.map<Widget>((h) {
                          final dia = h['dia'] ?? 'N/A';
                          final horaInicio = h['hora_inicio'] ?? 'N/A';
                          final horaFin = h['hora_fin'] ?? 'N/A';
                          final isLast = horarios.last == h;

                          return Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 18,
                                      color: Color(0xFF041A54),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      '$dia  $horaInicio - $horaFin',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF2C3E50),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isLast)
                                Divider(
                                  height: 1,
                                  color: Color(0xFFE0E0E0),
                                  indent: 42,
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  SizedBox(height: 20),

                  // Historial
                  Text(
                    'Historial de Defensas (${historial.length})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 12),
                  if (historial.isEmpty)
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'Sin defensas completadas',
                          style: TextStyle(color: Color(0xFF999999)),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: historial.map<Widget>((h) {
                        final estudiante = h['estudiante'] ?? 'N/A';
                        final fecha = h['fecha'] ?? 'N/A';
                        final monto = (h['monto'] as num?)?.toDouble() ?? 0;
                        final estadoPago = h['estado_pago'] as String? ?? 'Pendiente';
                        final constancia = h['constancia_asistencia'];
                        final comprobante = h['comprobante'];
                        final hasDocuments = (constancia != null && constancia.toString().isNotEmpty) ||
                            (comprobante != null && comprobante.toString().isNotEmpty);

                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0xFFE0E0E0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          estudiante,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF2C3E50),
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          fecha,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF7F8C8D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: estadoPago.toLowerCase() == 'pagado'
                                          ? Color(0xFF2FC66F).withOpacity(0.1)
                                          : Color(0xFFFFA500).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      estadoPago,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: estadoPago.toLowerCase() == 'pagado'
                                            ? Color(0xFF2FC66F)
                                            : Color(0xFFFFA500),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              if (monto > 0)
                                Text(
                                  'Monto: Bs. ${monto.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF2C3E50),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (monto > 0) SizedBox(height: 12),
                              if (hasDocuments)
                                Row(
                                  children: [
                                    if (constancia != null && constancia.toString().isNotEmpty)
                                      GestureDetector(
                                        onTap: () {
                                          _showDocumentModal(
                                            context,
                                            'Constancia de Asistencia',
                                            constancia.toString(),
                                            true,
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Color(0xFF2FC66F).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: Color(0xFF2FC66F).withOpacity(0.3),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                size: 14,
                                                color: Color(0xFF2FC66F),
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Constancia',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF2FC66F),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    SizedBox(width: 8),
                                    if (comprobante != null && comprobante.toString().isNotEmpty)
                                      GestureDetector(
                                        onTap: () {
                                          _showDocumentModal(
                                            context,
                                            'Comprobante de Pago',
                                            comprobante.toString(),
                                            false,
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Color(0xFF041A54).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: Color(0xFF041A54).withOpacity(0.3),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.receipt,
                                                size: 14,
                                                color: Color(0xFF041A54),
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Comprobante',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF041A54),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF2C3E50),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showDocumentModal(
    BuildContext context,
    String title,
    String filePath,
    bool isConstancia,
  ) {
    // Extract base URL and construct full file URL
    final baseUrl = ApiConfig.API_BASE_URL.replaceAll('/api', '');
    final fileUrl = filePath.startsWith('http')
        ? filePath
        : (filePath.startsWith('/uploads/')
            ? '$baseUrl$filePath'
            : '$baseUrl/uploads/$filePath');

    print('[v0] Opening file: $fileUrl');

    // Determine if file is image or PDF
    final isImage = filePath.toLowerCase().endsWith('.png') ||
        filePath.toLowerCase().endsWith('.jpg') ||
        filePath.toLowerCase().endsWith('.jpeg');
    final isPdf = filePath.toLowerCase().endsWith('.pdf');

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: double.maxFinite,
          height: 500,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isConstancia
                      ? Color(0xFF2FC66F).withOpacity(0.1)
                      : Color(0xFF041A54).withOpacity(0.1),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: isConstancia ? Color(0xFF2FC66F) : Color(0xFF041A54),
                      width: 2,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isConstancia ? Icons.check_circle : Icons.receipt,
                      color: isConstancia ? Color(0xFF2FC66F) : Color(0xFF041A54),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isConstancia ? Color(0xFF2FC66F) : Color(0xFF041A54),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: Container(
                  color: Colors.grey[50],
                  child: isImage
                      ? Image.network(
                          fileUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            print('[v0] Image load error: $error');
                            return Container(
                              color: Colors.grey[100],
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error_outline,
                                        size: 48, color: Colors.red),
                                    SizedBox(height: 12),
                                    Text(
                                      'No se pudo cargar la imagen',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'URL: $fileUrl',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        fontFamily: 'monospace',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : isPdf
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.picture_as_pdf,
                                    size: 64,
                                    color: Colors.red[400],
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Archivo PDF',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    filePath.split('/').last,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      try {
                                        print('[v0] Opening PDF: $fileUrl');
                                        final Uri uri = Uri.parse(fileUrl);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('No se pudo abrir el PDF')),
                                          );
                                        }
                                      } catch (e) {
                                        print('[v0] Error opening PDF: $e');
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: $e')),
                                        );
                                      }
                                    },
                                    icon: Icon(Icons.open_in_new),
                                    label: Text('Abrir PDF'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Color(0xFF041A54),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.insert_drive_file,
                                    size: 64,
                                    color: Colors.blue[400],
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Archivo',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    filePath.split('/').last,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                ),
              ),
              // Footer
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        filePath.split('/').last,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
