import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../../../services/api_service.dart';
import '../../../models/defensa_model.dart';

class AdminEditarDefensaScreen extends StatefulWidget {
  final Defensa? defensa;

  AdminEditarDefensaScreen({this.defensa});

  @override
  _AdminEditarDefensaScreenState createState() =>
      _AdminEditarDefensaScreenState();
}

class _AdminEditarDefensaScreenState extends State<AdminEditarDefensaScreen> {
  late TextEditingController nombreController;
  late TextEditingController fechaController;
  late TextEditingController horaController;
  late TextEditingController lugarController;
  late TextEditingController universidadOtraController;
  late TextEditingController montoController;
  late TextEditingController numeroProfsController;

  late DateTime selectedDate;
  late TimeOfDay selectedTime;
  late String selectedTipo;
  late String selectedUniversidad;
  late bool mostrarOtraUniversidad;
  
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

  /// Extrae solo el nombre del archivo de una ruta completa
  String? _extractFileName(String? fullPath) {
    if (fullPath == null || fullPath.isEmpty) return null;
    // Puede venir como "uploads/documentos/archivo.pdf" o solo "archivo.pdf"
    final parts = fullPath.split('/');
    return parts.last;
  }

  @override
  void initState() {
    super.initState();
    if (widget.defensa != null && widget.defensa!.id != null) {
      print('[v0] Initializing with defensa: ${widget.defensa!.id}');
      print('[v0] Nombre estudiante: ${widget.defensa!.nombreEstudiante}');
      print('[v0] Tipo documento: ${widget.defensa!.tipoDocumento}');
      print('[v0] Documento académico: ${widget.defensa!.documentoAcademico}');
      
      nombreController = TextEditingController(text: widget.defensa!.nombreEstudiante ?? '');
      // Validar que selectedTipo existe en la lista
      selectedTipo = (widget.defensa!.tipoDocumento != null && tiposDocumento.contains(widget.defensa!.tipoDocumento))
          ? widget.defensa!.tipoDocumento!
          : tiposDocumento[0];
      lugarController = TextEditingController(text: widget.defensa!.lugar ?? '');
      
      selectedUniversidad = (widget.defensa!.universidad != null && universidadesBolivia.contains(widget.defensa!.universidad))
          ? widget.defensa!.universidad!
          : 'Otra Universidad';
      mostrarOtraUniversidad = selectedUniversidad == 'Otra Universidad';
      
      if (mostrarOtraUniversidad) {
        universidadOtraController = TextEditingController(text: widget.defensa!.universidad ?? '');
      } else {
        universidadOtraController = TextEditingController();
      }

      montoController = TextEditingController(text: (widget.defensa!.monto ?? 0).toString());
      numeroProfsController = TextEditingController(text: (widget.defensa!.maxProfesionales ?? 3).toString());

      selectedDate = widget.defensa!.fecha ?? DateTime.now();
      fechaController = TextEditingController(text: '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}');

      final tiempoStr = widget.defensa!.hora ?? '09:00';
      final timeParts = tiempoStr.split(':');
      selectedTime = TimeOfDay(
        hour: int.tryParse(timeParts[0]) ?? 9,
        minute: int.tryParse(timeParts[1]) ?? 0,
      );
      horaController = TextEditingController(text: tiempoStr);
      
      nombreDocumento = _extractFileName(widget.defensa!.documentoAcademico);
      print('[v0] nombreDocumento set to: $nombreDocumento');
    } else {
      // New defensa mode
      nombreController = TextEditingController();
      selectedTipo = tiposDocumento[0]; // Always set to first item
      selectedUniversidad = universidadesBolivia[0]; // Always set to first item
      mostrarOtraUniversidad = false;
      universidadOtraController = TextEditingController();
      lugarController = TextEditingController();
      montoController = TextEditingController();
      numeroProfsController = TextEditingController(text: '1');

      selectedDate = DateTime.now();
      fechaController = TextEditingController(text: '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}');
      selectedTime = TimeOfDay(hour: 9, minute: 0);
      horaController = TextEditingController(text: '09:00');
    }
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

  Future<void> _saveDefensa() async {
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

      // Determinar el documentoAcademico a guardar
      String? documentoToSave;
      if (documentoAcademico != null) {
        // Si se seleccionó un archivo nuevo, usa su nombre
        documentoToSave = nombreDocumento;
      } else if (widget.defensa != null) {
        // Si es edición y no se cambió el documento, mantén el existente
        documentoToSave = widget.defensa!.documentoAcademico;
      }

      if (widget.defensa != null) {
        // Update existing
        final updatedDefensa = widget.defensa!.copyWith(
          nombreEstudiante: nombreController.text,
          tipoDocumento: selectedTipo,
          fecha: selectedDate,
          hora: horaController.text,
          lugar: lugarController.text,
          universidad: universidadFinal,
          universidadNombre: universidadFinal,
          monto: montoController.text.isNotEmpty ? double.parse(montoController.text) : 0.0,
          maxProfesionales: numeroProfsController.text.isNotEmpty ? int.parse(numeroProfsController.text) : 1,
          documentoAcademico: documentoToSave,
        );

        await apiService.updateDefensa(widget.defensa!.id ?? 0, updatedDefensa);
      } else {
        // Create new
        final newDefensa = Defensa(
          nombreEstudiante: nombreController.text,
          tipoDocumento: selectedTipo,
          fecha: selectedDate,
          hora: horaController.text,
          lugar: lugarController.text,
          universidad: universidadFinal,
          universidadNombre: universidadFinal,
          monto: montoController.text.isNotEmpty ? double.parse(montoController.text) : 0.0,
          maxProfesionales: numeroProfsController.text.isNotEmpty ? int.parse(numeroProfsController.text) : 1,
          documentoAcademico: documentoToSave,
        );

        await apiService.createDefensa(newDefensa);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.defensa != null ? 'Defensa actualizada exitosamente' : 'Defensa creada exitosamente')),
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

  InputDecoration _inputDecoration([String? hint]) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  Widget _buildCard(String title, Widget child) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.defensa != null ? 'Editar Defensa' : 'Nueva Defensa',
          style: const TextStyle(color: Colors.black87),
        ),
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
            _buildCard(
              'Nombre del Estudiante',
              TextField(
                controller: nombreController,
                decoration: _inputDecoration('Ej. Juan Carlos Quispe'),
              ),
            ),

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

            _buildCard(
              'Lugar',
              TextField(
                controller: lugarController,
                decoration: _inputDecoration('Ej. Aula 101'),
              ),
            ),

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

            if (mostrarOtraUniversidad)
              _buildCard(
                'Especifica tu Universidad',
                TextField(
                  controller: universidadOtraController,
                  decoration: _inputDecoration('Nombre de la universidad'),
                ),
              ),

            _buildCard(
              'Documento Académico (Opcional)',
              Column(
                children: [
                  const Text(
                    'Sube la tesis, proyecto o documento en formato PDF o Word',
                    style: TextStyle(fontSize: 12, color: Color(0xFF7F8C8D)),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDocument,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: documentoAcademico != null ? const Color(0xFF2FC66F) : const Color(0xFFE0E0E0),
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
                            documentoAcademico != null ? Icons.check_circle : Icons.cloud_upload_outlined,
                            color: documentoAcademico != null ? const Color(0xFF2FC66F) : const Color(0xFF041A54),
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
                                    color: nombreDocumento != null ? const Color(0xFF2FC66F) : const Color(0xFF2C3E50),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (documentoAcademico != null)
                                  const Text(
                                    'Archivo cargado correctamente',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF2FC66F)),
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

            _buildCard(
              'Monto (Bs.) - Opcional',
              TextField(
                controller: montoController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Ej. 500'),
              ),
            ),

            _buildCard(
              'Número de profesionales (aceptados para la defensa)',
              TextField(
                controller: numeroProfsController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Ej. 1'),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _saveDefensa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF041A54),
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
                        : const Text('Guardar Cambios', style: TextStyle(color: Colors.white)),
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
}
