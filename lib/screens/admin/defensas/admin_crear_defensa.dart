import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../../../services/api_service.dart';
import '../../../models/defensa_model.dart';

class AdminCrearDefensaScreen extends StatefulWidget {
  @override
  _AdminCrearDefensaScreenState createState() => _AdminCrearDefensaScreenState();
}

class _AdminCrearDefensaScreenState extends State<AdminCrearDefensaScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController fechaController = TextEditingController();
  final TextEditingController horaController = TextEditingController();
  final TextEditingController lugarController = TextEditingController();
  final TextEditingController universidadOtraController = TextEditingController();
  final TextEditingController montoController = TextEditingController();
  final TextEditingController numeroProfsController = TextEditingController(text: '3');

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedTipo = 'Tesis';
  String selectedUniversidad = 'Universidad Autónoma de Bolivia';
  bool mostrarOtraUniversidad = false;
  File? documentoAcademico;
  String? nombreDocumento;
  bool isLoading = false;

  final List<String> tiposDocumento = [
    'Tesis',
    'Proyecto de Grado',
    'Trabajo Final',
    'Monografía',
    'Otro'
  ];

  final List<String> universidadesBolivia = [
    'Universidad Autónoma de Bolivia',
    'Universidad Mayor de San Andrés (UMSA)',
    'Universidad Católica Boliviana San Pablo',
    'Universidad Privada Boliviana',
    'Universidad del Valle',
    'Universidad Autónoma Tomás Frías',
    'Universidad Técnica de Oruro',
    'Universidad Autónoma Juan Misael Saracho',
    'Universidad Autónoma Gabriel René Moreno',
    'Universidad de Aquino Bolivia',
    'Universidad Franz Tamayo',
    'Universidad Andina Simón Bolívar',
    'Universidad Metropolitana de Bolivia',
    'Otra Universidad'
  ];

  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    fechaController.text = '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
    horaController.text = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    nombreController.dispose();
    fechaController.dispose();
    horaController.dispose();
    lugarController.dispose();
    universidadOtraController.dispose();
    montoController.dispose();
    numeroProfsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        fechaController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
        horaController.text = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );
      if (result != null) {
        setState(() {
          documentoAcademico = File(result.files.single.path!);
          nombreDocumento = result.files.single.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al seleccionar archivo: $e')),
      );
    }
  }

  Future<void> _createDefensa() async {
    if (nombreController.text.isEmpty ||
        fechaController.text.isEmpty ||
        horaController.text.isEmpty ||
        lugarController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos requeridos')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String universidadFinal = mostrarOtraUniversidad 
          ? universidadOtraController.text 
          : selectedUniversidad;

      final defensa = Defensa(
        nombreEstudiante: nombreController.text,
        tipoDocumento: selectedTipo,
        fecha: selectedDate,
        hora: horaController.text,
        lugar: lugarController.text,
        universidad: universidadFinal,
        universidadNombre: universidadFinal,
        monto: montoController.text.isNotEmpty
            ? double.parse(montoController.text)
            : 0.0,
        maxProfesionales: numeroProfsController.text.isNotEmpty
            ? int.parse(numeroProfsController.text)
            : 3,
        documentoAcademico: documentoAcademico != null ? documentoAcademico!.path : null,
      );

      await apiService.createDefensa(defensa);
      
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Defensa creada exitosamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Defensa', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: const Color(0xFFF5F6FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Nombre del Estudiante
            _buildCard(
              'Nombre del Estudiante',
              TextField(
                controller: nombreController,
                decoration: _inputDecoration('Ej. Juan Carlos Quispe'),
              ),
            ),

            // Tipo de Documento
            _buildCard(
              'Tipo de Documento Académico',
              DropdownButtonFormField<String>(
                value: selectedTipo,
                isExpanded: true,
                decoration: _inputDecoration(),
                items: tiposDocumento.map((tipo) {
                  return DropdownMenuItem<String>(
                    value: tipo,
                    child: Text(tipo),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedTipo = value);
                  }
                },
              ),
            ),

            // Fecha y Hora
            Row(
              children: [
                Expanded(
                  child: _buildCard(
                    'Fecha',
                    GestureDetector(
                      onTap: _selectDate,
                      child: TextField(
                        controller: fechaController,
                        enabled: false,
                        decoration: _inputDecoration().copyWith(
                          suffixIcon: const Icon(Icons.calendar_today),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCard(
                    'Hora',
                    GestureDetector(
                      onTap: _selectTime,
                      child: TextField(
                        controller: horaController,
                        enabled: false,
                        decoration: _inputDecoration().copyWith(
                          suffixIcon: const Icon(Icons.access_time),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Lugar
            _buildCard(
              'Lugar',
              TextField(
                controller: lugarController,
                decoration: _inputDecoration('Ej. Aula 101'),
              ),
            ),

            // Universidad
            _buildCard(
              'Universidad',
              DropdownButtonFormField<String>(
                value: selectedUniversidad,
                isExpanded: true,
                decoration: _inputDecoration(),
                items: universidadesBolivia.map((uni) {
                  return DropdownMenuItem<String>(
                    value: uni,
                    child: Text(uni, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedUniversidad = value;
                      mostrarOtraUniversidad = value == 'Otra Universidad';
                      if (!mostrarOtraUniversidad) {
                        universidadOtraController.clear();
                      }
                    });
                  }
                },
              ),
            ),

            // Universidad Otra (si es necesario)
            if (mostrarOtraUniversidad)
              _buildCard(
                'Especifica tu Universidad',
                TextField(
                  controller: universidadOtraController,
                  decoration: _inputDecoration('Nombre de la universidad'),
                ),
              ),

            // Documento Académico (Opcional)
            _buildCard(
              'Documento Académico (Opcional)',
              Column(
                children: [
                  Text(
                    'Sube la tesis, proyecto o documento en formato PDF o Word',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7F8C8D)),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDocument,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: documentoAcademico != null
                              ? const Color(0xFF2FC66F)
                              : const Color(0xFFE0E0E0),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: documentoAcademico != null
                            ? const Color(0xFF2FC66F).withValues(alpha: 0.05)
                            : Colors.transparent,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            documentoAcademico != null
                                ? Icons.check_circle
                                : Icons.cloud_upload_outlined,
                            color: documentoAcademico != null
                                ? const Color(0xFF2FC66F)
                                : const Color(0xFF4A90E2),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombreDocumento ?? 'Haz clic para seleccionar archivo',
                                  style: TextStyle(
                                    color: nombreDocumento != null
                                        ? const Color(0xFF2FC66F)
                                        : const Color(0xFF041A54),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (documentoAcademico != null)
                                  const Text(
                                    'Archivo cargado correctamente',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF2FC66F),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Monto
            _buildCard(
              'Monto (Bs.) - Opcional',
              TextField(
                controller: montoController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Ej. 500'),
              ),
            ),

            // Número de Profesionales
            _buildCard(
              'Número de Profesionales',
              TextField(
                controller: numeroProfsController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Ej. 3'),
              ),
            ),

            const SizedBox(height: 24),

            // Botones
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _createDefensa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Guardar Cambios',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, Widget child) {
    return Column(
      children: [
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF041A54),
                  ),
                ),
                const SizedBox(height: 8),
                child,
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  InputDecoration _inputDecoration([String? hint]) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}
