import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/horario_model.dart';

class HorariosTab extends StatefulWidget {
  final int profesionalId;

  const HorariosTab({
    Key? key,
    required this.profesionalId,
  }) : super(key: key);

  @override
  State<HorariosTab> createState() => _HorariosTabState();
}

class _HorariosTabState extends State<HorariosTab> {
  List<Horario> _horarios = [];
  bool _isLoading = true;
  String? _selectedDia;
  String? _selectedTurno; // 'manana' or 'tarde'

  final List<String> _dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo'
  ];

  final Map<String, String> _turnos = {
    'manana': 'Mañana (08:00 - 12:00)',
    'tarde': 'Tarde (14:00 - 18:00)',
  };

  @override
  void initState() {
    super.initState();
    _loadHorarios();
  }

  Future<void> _loadHorarios() async {
    try {
      final response = await ApiService.getHorarios(widget.profesionalId);
      if (response['success']) {
        final horariosList = (response['horarios'] as List)
            .map((h) => Horario.fromJson(h))
            .toList();
        setState(() {
          _horarios = horariosList;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('[v0] Error loading schedules: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _agregarHorario() async {
    if (_selectedDia == null || _selectedTurno == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    // Check for duplicate schedules
    final duplicate = _horarios.any((h) => h.dia == _selectedDia && h.horaInicio == (_selectedTurno == 'manana' ? '08:00' : '14:00'));
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ya tienes configurado un horario para ${_selectedDia} en este turno'),
          backgroundColor: Color(0xFFFF6B6B),
        ),
      );
      return;
    }

    // Set fixed times based on turno
    late String horaInicio;
    late String horaFin;
    
    if (_selectedTurno == 'manana') {
      horaInicio = '08:00';
      horaFin = '12:00';
    } else {
      horaInicio = '14:00';
      horaFin = '18:00';
    }

    final horario = Horario(
      usuarioId: widget.profesionalId,
      dia: _selectedDia!,
      horaInicio: horaInicio,
      horaFin: horaFin,
    );

    try {
      final response = await ApiService.createHorario(horario);
      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Horario agregado correctamente'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
        setState(() {
          _selectedDia = null;
          _selectedTurno = null;
        });
        _loadHorarios();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Error al agregar horario')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _deleteHorario(int horarioId) async {
    try {
      final response = await ApiService.deleteHorario(horarioId);
      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Horario eliminado'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );
        _loadHorarios();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Configuration Card
        Container(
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
              Text(
                'Configurar Disponibilidad',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              SizedBox(height: 16),
              // Day Dropdown
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFFDDDDDD)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedDia,
                  isExpanded: true,
                  hint: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Día'),
                  ),
                  underline: SizedBox(),
                  items: _dias.map((dia) {
                    return DropdownMenuItem(
                      value: dia,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(dia),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedDia = value);
                  },
                ),
              ),
              SizedBox(height: 12),
              // Turno Dropdown
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFFDDDDDD)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  value: _selectedTurno,
                  isExpanded: true,
                  hint: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Selecciona un turno'),
                  ),
                  underline: SizedBox(),
                  items: _turnos.entries.map((entry) {
                    return DropdownMenuItem(
                      value: entry.key,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(entry.value),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedTurno = value);
                  },
                ),
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _agregarHorario,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF041A54),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Agregar Horario',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Configura tus turnos disponibles para que la dirección pueda asignarte defensas de manera eficiente.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF7F8C8D),
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
        // Available Hours List
        Text(
          'Mis horarios Disponibles',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2C3E50),
          ),
        ),
        SizedBox(height: 16),
        if (_horarios.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No has configurado horarios aún',
                style: TextStyle(color: Color(0xFF999999)),
              ),
            ),
          )
        else
          ..._horarios.map((horario) => _buildHorarioCard(horario)).toList(),
      ],
    );
  }

  Widget _buildHorarioCard(Horario horario) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xFF041A54).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.schedule, color: Color(0xFF041A54), size: 22),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    horario.dia,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${horario.horaInicio} - ${horario.horaFin}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7F8C8D),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Eliminar horario'),
                  content: Text('¿Estás seguro de que deseas eliminar este horario?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteHorario(horario.id!);
                      },
                      child: Text('Eliminar', style: TextStyle(color: Color(0xFFFF6B6B))),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
