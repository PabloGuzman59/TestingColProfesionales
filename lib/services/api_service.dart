import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/profesional_model.dart';
import '../models/defensa_model.dart';
import '../models/pago_model.dart';
import '../models/horario_model.dart';
import '../models/postulacion_model.dart' as postulacion_model;

class ApiService {
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // ==================== AUTH ====================
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.LOGIN),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'correo': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  // ==================== PROFESIONALES ====================
  Future<List<Profesional>> getProfesionales() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.PROFESIONALES));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Profesional.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load profesionales');
      }
    } catch (e) {
      throw Exception('Error fetching profesionales: $e');
    }
  }

  Future<Profesional> getProfesionalById(int id) async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.profesionalById(id)));

      if (response.statusCode == 200) {
        return Profesional.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load profesional');
      }
    } catch (e) {
      throw Exception('Error fetching profesional: $e');
    }
  }

  Future<List<Profesional>> getProfesionesByEstado(String estado) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.profesionalesPendientes(estado)),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> profesionalesList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          profesionalesList = data;
        } else if (data is Map && data['profesionales'] != null) {
          profesionalesList = data['profesionales'] is List ? data['profesionales'] : [];
        }
        
        return profesionalesList.map((json) => Profesional.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load profesionales by estado');
      }
    } catch (e) {
      throw Exception('Error fetching profesionales by estado: $e');
    }
  }

 Future<Profesional?> createProfesional(
  Profesional profesional, {
  String? codigoRegistro,   // nuevo parámetro opcional
}) async {
  try {
    final body = {
      'nombre': profesional.nombre,
      'apellido': profesional.apellido,
      'correo': profesional.email,
      'telefono': profesional.telefono,
      'especialidad': profesional.especialidad,
      'password': profesional.contrasena,
    };

    // Agregar código de registro solo si se proporciona
    if (codigoRegistro != null && codigoRegistro.isNotEmpty) {
      body['codigo_registro'] = codigoRegistro;
    }

    final response = await http.post(
      Uri.parse(ApiConfig.PROFESIONALES_CREATE),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Profesional.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create profesional: ${response.body}');
    }
  } catch (e) {
    return null;
  }
}
  Future<List<Defensa>> getDefensas() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.DEFENSAS));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> defensasList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          defensasList = data;
        } else if (data is Map && data['defensas'] != null) {
          defensasList = data['defensas'] is List ? data['defensas'] : [];
        }
        
        return defensasList.map((json) => Defensa.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

// En ApiService.dart
Future<Defensa> getDefensaById(int id) async {
  try {
    final response = await http.get(Uri.parse(ApiConfig.defensaById(id)));
    print('Respuesta getDefensaById: ${response.body}');
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      // Extraer el objeto 'defensa' si existe
      if (jsonResponse.containsKey('defensa')) {
        return Defensa.fromJson(jsonResponse['defensa']);
      } else {
        // Si no tiene 'defensa', asumimos que es directamente el objeto defensa
        return Defensa.fromJson(jsonResponse);
      }
    } else {
      throw Exception('Failed to load defensa');
    }
  } catch (e) {
    throw Exception('Error fetching defensa: $e');
  }
}
  Future<Defensa> createDefensa(Defensa defensa) async {
    try {
      final Map<String, dynamic> requestBody = {
        'estudiante': defensa.nombreEstudiante,
        'tipo_documento': defensa.tipoDocumento,
        'fecha': defensa.fecha.toIso8601String().split('T')[0],
        'hora': defensa.hora,
        'lugar': defensa.lugar,
        'universidad': defensa.universidad,
        'universidad_nombre': defensa.universidadNombre,
        'estado': defensa.estado,
        'monto_interno': defensa.monto ?? 0,
        'max_profesionales': defensa.maxProfesionales ?? 3,
      };
      
      // Incluir documentoAcademico si existe
      if (defensa.documentoAcademico != null && defensa.documentoAcademico!.isNotEmpty) {
        requestBody['documento_academico'] = defensa.documentoAcademico;
      }
      
      final response = await http.post(
        Uri.parse(ApiConfig.DEFENSAS_CREATE),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Defensa.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create defensa: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating defensa: $e');
    }
  }

  Future<Defensa> updateDefensa(int id, Defensa defensa) async {
    try {
      final Map<String, dynamic> requestBody = {
        'estudiante': defensa.nombreEstudiante,
        'tipo_documento': defensa.tipoDocumento,
        'fecha': defensa.fecha.toIso8601String().split('T')[0],
        'hora': defensa.hora,
        'lugar': defensa.lugar,
        'universidad': defensa.universidad,
        'universidad_nombre': defensa.universidadNombre,
        'estado': defensa.estado,
        'monto_interno': defensa.monto ?? 0,
        'max_profesionales': defensa.maxProfesionales ?? 3,
      };
      
      // Incluir documentoAcademico si existe
      if (defensa.documentoAcademico != null && defensa.documentoAcademico!.isNotEmpty) {
        requestBody['documento_academico'] = defensa.documentoAcademico;
      }
      
      final response = await http.put(
        Uri.parse(ApiConfig.defensaById(id)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        return Defensa.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update defensa: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating defensa: $e');
    }
  }

  Future<void> deleteDefensa(int id) async {
    try {
      final response = await http.delete(Uri.parse(ApiConfig.defensaById(id)));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete defensa');
      }
    } catch (e) {
      throw Exception('Error deleting defensa: $e');
    }
  }

  Future<List<postulacion_model.Postulacion>> getDefensaPostulantes(int defensaId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.defensaPostulantes(defensaId)),
      );

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        
        // Handle both direct array and wrapped response
        late final List<dynamic> data;
        if (responseData is List) {
          data = responseData;
        } else if (responseData is Map<String, dynamic> && responseData.containsKey('postulaciones')) {
          data = responseData['postulaciones'] as List<dynamic>;
        } else {
          return [];
        }
        
        return data.map((json) => postulacion_model.Postulacion.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load postulantes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching postulantes: $e');
    }
  }

  Future<Map<String, dynamic>> updatePostulacion(int postulacionId, String nuevoEstado) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones/$postulacionId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'estado': nuevoEstado}),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Postulación actualizada'};
      } else {
        throw Exception('Failed to update postulacion');
      }
    } catch (e) {
      throw Exception('Error updating postulacion: $e');
    }
  }

  Future<Map<String, dynamic>> updatePostulacionWithMotivo(int postulacionId, String nuevoEstado, String motivo) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones/$postulacionId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'estado': nuevoEstado,
          'motivo': motivo.isNotEmpty ? motivo : null,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Postulación actualizada'};
      } else {
        throw Exception('Failed to update postulacion');
      }
    } catch (e) {
      throw Exception('Error updating postulacion: $e');
    }
  }

  Future<Map<String, dynamic>> getProfesional(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['profesional'] ?? data;
      } else {
        throw Exception('Failed to load professional');
      }
    } catch (e) {
      throw Exception('Error loading professional: $e');
    }
  }

  // ==================== PROFESSIONAL PANEL ====================
  static Future<Map<String, dynamic>> registerProfesional({
    required String nombre,
    required String apellido,
    required String correo,
    required String telefono,
    required String especialidad,
    required String codigoRegistro,
    required String password,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'nombre': nombre,
        'apellido': apellido,
        'correo': correo,
        'telefono': telefono,
        'especialidad': especialidad,
        'codigo_registro': codigoRegistro,
        'password': password,
        'rol': 'profesional',
      };
      
      // NOTA: Se han eliminado fotoPerfil, documentoAcademico y universidad
      
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Usuario registrado exitosamente',
          ...jsonDecode(response.body),
        };
      }
      final errorData = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorData['error'] ?? 'Error al registrar'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> loginProfesional(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'correo': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Extract user data and add role at top level
        if (data['success'] == true && data['user'] != null) {
          return {
            'success': true,
            'token': data['token'],
            'id': data['user']['id'],
            'rol': data['user']['rol'],
            'nombre': data['user']['nombre'],
            'apellido': data['user']['apellido'],
            'correo': data['user']['correo'],
            'user': data['user'],
          };
        }
        return data;
      }
      final errorData = jsonDecode(response.body);
      return {'success': false, 'message': errorData['error'] ?? 'Invalid credentials'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProfesionalDetail(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$id'),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'profesional': jsonDecode(response.body),
        };
      }
      return {'success': false, 'message': 'Error loading profile'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProfesionalMontos(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId/montos'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'totalGanado': data['total_ganado'] ?? 0,
          'totalPendiente': data['total_pendiente'] ?? 0,
        };
      }
      return {'success': false, 'totalGanado': 0, 'totalPendiente': 0};
    } catch (e) {
      return {'success': false, 'totalGanado': 0, 'totalPendiente': 0};
    }
  }

  static Future<Map<String, dynamic>> getProfesionalHorarios(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/horarios/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> horarios = [];
        
        if (data is List) {
          horarios = data;
        } else if (data is Map && data['horarios'] != null) {
          horarios = data['horarios'] is List ? data['horarios'] : [];
        }
        
        return {
          'success': true,
          'horarios': horarios,
        };
      }
      return {'success': false, 'horarios': []};
    } catch (e) {
      return {'success': false, 'horarios': []};
    }
  }

  static Future<Map<String, dynamic>> getDefensasDisponibles() async {
  try {
    // Intentar obtener solo defensas con estado pendiente/activa
    final response = await http.get(
      Uri.parse('${ApiConfig.BASE_URL}/defensas?estado=pendiente'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List<dynamic> defensasList = [];
      
      // Handle both direct array and wrapped response
      if (data is List) {
        defensasList = data;
      } else if (data is Map && data['defensas'] != null) {
        defensasList = data['defensas'] is List ? data['defensas'] : [];
      }
      
      // Filtrar adicionalmente en el frontend para asegurar
      final defensasFiltradas = defensasList.where((d) {
        final estado = d['estado']?.toString().toLowerCase() ?? '';
        final fecha = DateTime.tryParse(d['fecha'] ?? '');
        final isFechaFutura = fecha != null && fecha.isAfter(DateTime.now());
        
        // Solo mostrar defensas que NO estén finalizadas/completadas y que tengan fecha futura
        return (estado == 'pendiente' || estado == 'activa' || estado == 'en_curso') && 
               isFechaFutura;
      }).toList();
      
      return {
        'success': true,
        'defensas': defensasFiltradas,
      };
    }
    return {'success': false, 'defensas': []};
  } catch (e) {
    return {'success': false, 'defensas': [], 'message': 'Error: $e'};
  }
}

  static Future<Map<String, dynamic>> getDefensaByIdStatic(int defensaId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/defensas/$defensaId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final defensa = Defensa.fromJson(data is Map ? data : data[0] ?? data);
        return {
          'success': true,
          'defensa': defensa,
        };
      }
      return {'success': false, 'defensa': null};
    } catch (e) {
      return {'success': false, 'defensa': null, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> postularseDefensa(int profesionalId, int defensaId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'profesional_id': profesionalId,
          'defensa_id': defensaId,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Application submitted'};
      }
      return {
        'success': false,
        'message': jsonDecode(response.body)['message'] ?? 'Error al postularse'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPostulacionesProfesional(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones/profesional/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> postulacionesList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          postulacionesList = data;
        } else if (data is Map && data['postulaciones'] != null) {
          postulacionesList = data['postulaciones'] is List ? data['postulaciones'] : [];
        }
        
        return {
          'success': true,
          'postulaciones': postulacionesList,
        };
      }
      return {'success': false, 'postulaciones': []};
    } catch (e) {

      return {'success': false, 'postulaciones': []};
    }
  }

  static Future<Map<String, dynamic>> getMisDefensas(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones/profesional/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> postulacionesList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          postulacionesList = data;
        } else if (data is Map && data['postulaciones'] != null) {
          postulacionesList = data['postulaciones'] is List ? data['postulaciones'] : [];
        }
        
        return {
          'success': true,
          'postulaciones': postulacionesList,
        };
      }
      return {'success': false, 'postulaciones': []};
    } catch (e) {
      return {'success': false, 'postulaciones': [], 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPagosHistorial(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/pagos/profesional/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> pagosList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          pagosList = data;
        } else if (data is Map && data['pagos'] != null) {
          pagosList = data['pagos'] is List ? data['pagos'] : [];
        }
        
        return {
          'success': true,
          'pagos': pagosList,
        };
      }
      return {'success': false, 'pagos': []};
    } catch (e) {
      return {'success': false, 'pagos': [], 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getHorarios(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/horarios/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> horariosList = [];
        
        // Handle both direct array and wrapped response
        if (data is List) {
          horariosList = data;
        } else if (data is Map && data['horarios'] != null) {
          horariosList = data['horarios'] is List ? data['horarios'] : [];
        }
        
        return {
          'success': true,
          'horarios': horariosList,
        };
      }
      return {'success': false, 'horarios': []};
    } catch (e) {
      return {'success': false, 'horarios': [], 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createHorario(Horario horario) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/horarios'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(horario.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': 'Horario created'};
      }
      return {'success': false, 'message': 'Error creating schedule'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteHorario(int horarioId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.BASE_URL}/horarios/$horarioId'),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true, 'message': 'Horario deleted'};
      }
      return {'success': false, 'message': 'Error deleting schedule'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ==================== ADMIN APPROVAL ====================
  static Future<Map<String, dynamic>> getPendingProfesionales() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales?estado=pendiente'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'profesionales': data is List ? data : (data['profesionales'] ?? []),
        };
      }
      return {'success': false, 'profesionales': []};
    } catch (e) {
      return {'success': false, 'profesionales': [], 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> approveProfesional(int profesionalId) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId/approve'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Profesional aprobado',
          ...jsonDecode(response.body),
        };
      }
      return {'success': false, 'message': 'Error al aprobar'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> rejectProfesional(
    int profesionalId, {
    String motivo = '',
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId/reject'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'motivo': motivo}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Profesional rechazado',
          ...jsonDecode(response.body),
        };
      }
      return {'success': false, 'message': 'Error al rechazar'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ==================== PAGOS ====================
  Future<List<Pago>> getPagos() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.PAGOS));
      
      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        
        // Handle both wrapped response and direct array
        late final List<dynamic> data;
        if (responseData is List) {
          data = responseData;
        } else if (responseData is Map<String, dynamic> && responseData.containsKey('pagos')) {
          data = responseData['pagos'] as List<dynamic>;
        } else {
          throw Exception('Unexpected response format');
        }
        
        return data.map((json) => Pago.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load pagos');
      }
    } catch (e) {

      throw Exception('Error fetching pagos: $e');
    }
  }

  static Future<Map<String, dynamic>> getCompletedDefensePayments() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/pagos/completed-defenses/all'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'pagos': data['pagos'] ?? [],
        };
      }
      return {'success': false, 'pagos': []};
    } catch (e) {

      return {'success': false, 'pagos': []};
    }
  }

  Future<Pago> getPagoById(int id) async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.pagoById(id)));

      if (response.statusCode == 200) {
        return Pago.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load pago');
      }
    } catch (e) {
      throw Exception('Error fetching pago: $e');
    }
  }

  Future<Pago> createPago(Pago pago) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.PAGOS_CREATE),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(pago.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Pago.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create pago');
      }
    } catch (e) {
      throw Exception('Error creating pago: $e');
    }
  }

  Future<Pago> updatePago(int id, Pago pago) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConfig.pagoById(id)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(pago.toJson()),
      );

      if (response.statusCode == 200) {
        return Pago.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update pago');
      }
    } catch (e) {
      throw Exception('Error updating pago: $e');
    }
  }

  // Upload proof of payment
  Future<bool> uploadPagoComprobante(int pagoId, String filePath) async {
    try {

      
      final uri = Uri.parse('${ApiConfig.BASE_URL}/pagos/$pagoId/upload');

      
      var request = http.MultipartRequest('POST', uri);
      
      // Add file to request
      request.files.add(
        await http.MultipartFile.fromPath(
          'comprobante',
          filePath,
        ),
      );


      final response = await request.send().timeout(
        Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Upload timeout after 30 seconds');
        },
      );
      
    
      
      final responseBody = await response.stream.bytesToString();
    

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to upload comprobante: ${response.statusCode} - $responseBody');
      }
      
      return true;
    } catch (e) {

      throw Exception('Error uploading comprobante: $e');
    }
  }

  // ==================== CAMBIO DE CONTRASEÑA ====================
  
  // Cambiar contraseña en primera vez (esPrivilegido)
  static Future<Map<String, dynamic>> cambiarContrasenaProimeraVez(
    int usuarioId,
    String nuevaContrasena,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/auth/cambiar-contrasena-primera-vez'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'usuarioId': usuarioId,
          'nuevaContrasena': nuevaContrasena,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Contraseña actualizada exitosamente',
          ...jsonDecode(response.body),
        };
      }
      return {
        'success': false,
        'message': jsonDecode(response.body)['error'] ?? 'Error al cambiar contraseña'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Cambiar contraseña normal
  static Future<Map<String, dynamic>> cambiarContrasena(
    int usuarioId,
    String contrasenaActual,
    String nuevaContrasena,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/auth/cambiar-contrasena'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'usuarioId': usuarioId,
          'contrasenaActual': contrasenaActual,
          'nuevaContrasena': nuevaContrasena,
        }),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Contraseña actualizada exitosamente',
          ...jsonDecode(response.body),
        };
      }
      return {
        'success': false,
        'message': jsonDecode(response.body)['error'] ?? 'Error al cambiar contraseña'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getDefensasHistorial(int profesionalId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/historial/$profesionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'historial': data['historial'] ?? [],
        };
      }
      return {'success': false, 'historial': []};
    } catch (e) {

      return {'success': false, 'historial': []};
    }
  }

  static Future<Map<String, dynamic>> uploadAttendanceCertificate(
    int postulacionId,
    String certificatePath,
  ) async {
    try {
      final file = File(certificatePath);
      if (!await file.exists()) {
        return {'success': false, 'message': 'Archivo no encontrado'};
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.BASE_URL}/postulaciones/$postulacionId/certificate'),
      );

      request.files.add(await http.MultipartFile.fromPath('constancia', certificatePath));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Constancia subida exitosamente',
          ...jsonDecode(responseBody),
        };
      }
      return {'success': false, 'message': 'Error al subir constancia'};
    } catch (e) {

      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ==================== DEFENSA POSTULATIONS ====================
  static Future<Map<String, dynamic>> getPostulacionesPorDefensa(int defensaId) async {
  try {
  final response = await http.get(
  Uri.parse('${ApiConfig.BASE_URL}/defensas/$defensaId/postulaciones'),
  );
  
  if (response.statusCode == 200) {
  final data = jsonDecode(response.body);
  return {
  'success': true,
  'postulaciones': data['postulaciones'] ?? [],
  };
  }
  return {'success': false, 'postulaciones': []};
  } catch (e) {
  return {'success': false, 'postulaciones': []};
  }
  }

  // ==================== PAYMENT CREATION ====================
  static Future<Map<String, dynamic>> verificarPagoExistente({
    required int profesionalId,
    required int defensaId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${ApiConfig.BASE_URL}/pagos/verificar?profesional_id=$profesionalId&defensa_id=$defensaId',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'existe': data['existe'] ?? false,
          'pago': data['pago'],
        };
      }

      return {
        'existe': false,
        'pago': null,
      };
    } catch (e) {
      return {
        'existe': false,
        'pago': null,
      };
    }
  }

  static Future<Map<String, dynamic>> crearPago({
    required int profesionalId,
    required int defensaId,
    required double monto,
    File? comprobante,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.BASE_URL}/pagos'),
      );

      // Send correct IDs
      request.fields['profesional_id'] = profesionalId.toString();
      request.fields['defensa_id'] = defensaId.toString();
      request.fields['monto_pagado'] = monto.toString();

      if (comprobante != null && await comprobante.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'comprobante',
            comprobante.path,
          ),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(responseBody);
        return {
          'success': true,
          'message': 'Pago creado exitosamente',
          ...data,
        };
      }

      return {
        'success': false,
        'message': 'Error al crear pago: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // ==================== CONSTANCIA UPLOAD ====================
// ==================== CONSTANCIA UPLOAD ====================
// ==================== CONSTANCIA UPLOAD ====================
static Future<Map<String, dynamic>> subirConstancia(
  int postulacionId,
  File constanciaFile,
) async {
  try {
    print('[v0] === STARTING UPLOAD ===');
    print('[v0] Postulacion ID: $postulacionId');
    print('[v0] File path: ${constanciaFile.path}');
    
    // Verificar que el archivo existe
    if (!await constanciaFile.exists()) {
      return {
        'success': false,
        'message': 'El archivo no existe',
      };
    }

    // Verificar tamaño del archivo
    final fileSize = await constanciaFile.length();
    print('[v0] File size: $fileSize bytes');
    
    if (fileSize > 10 * 1024 * 1024) {
      return {
        'success': false,
        'message': 'El archivo no debe exceder los 10MB',
      };
    }

    // PROBAR CON DIFERENTES NOMBRES DE CAMPO
    // Cambia el nombre del campo aquí para probar
    
    // Opción 1: constancia (sin guión bajo)
    // Opción 2: certificate
    // Opción 3: file
    // Opción 4: archivo
    // Opción 5: constancia_asistencia (con guión bajo)
    
    final fieldName = 'constancia'; // CAMBIA ESTE VALOR PARA PROBAR
    
    print('[v0] Trying field name: "$fieldName"');
    
    // Crear la solicitud multipart
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.BASE_URL}/postulaciones/$postulacionId/certificate'),
    );

    // Agregar el archivo con el nombre de campo a probar
    request.files.add(
      await http.MultipartFile.fromPath(
        fieldName,  // Cambia esto para probar diferentes nombres
        constanciaFile.path,
      ),
    );

    // Enviar la solicitud
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print('[v0] Upload response status: ${response.statusCode}');
    print('[v0] Upload response body: $responseBody');

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        'success': true,
        'message': 'Constancia subida exitosamente',
      };
    }

    return {
      'success': false,
      'message': 'Error al subir constancia: ${response.statusCode}',
    };
  } catch (e) {
    print('[v0] Error uploading certificate: $e');
    return {
      'success': false,
      'message': 'Error: $e',
    };
  }
}
  // ==================== PROFESIONAL UPDATE ====================
  static Future<Map<String, dynamic>> updateProfesional(int profesionalId, Profesional profesional) async {
    try {
      final body = {
        'nombre': profesional.nombre,
        'apellido': profesional.apellido,
        'correo': profesional.email,
        'telefono': profesional.telefono,
        'especialidad': profesional.especialidad,
      };

      final response = await http.put(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Profesional actualizado',
          'profesional': Profesional.fromJson(jsonDecode(response.body)),
        };
      }
      return {'success': false, 'message': 'Error actualizando profesional'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ==================== PROFESIONAL DELETE ====================
  static Future<Map<String, dynamic>> deleteProfesional(int profesionalId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.BASE_URL}/profesionales/$profesionalId'),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {'success': true, 'message': 'Profesional eliminado'};
      }
      return {'success': false, 'message': 'Error eliminando profesional'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ==================== COMPROBANTE DOWNLOAD ====================
  static Future<Map<String, dynamic>> descargarComprobante(String rutaComprobante) async {
    try {
      return {
        'success': true,
        'message': 'Comprobante disponible para descargar',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // ==================== NOTIFICACIONES ====================
 static Future<Map<String, dynamic>> getNotificaciones(
  int usuarioId, {
  bool? leida,
}) async {
  try {
    String url = '${ApiConfig.BASE_URL}/notificaciones/$usuarioId';
    if (leida != null) {
      url += '?leida=${leida ? 'true' : 'false'}';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Manejar diferentes formatos de respuesta
      List<dynamic> notificaciones = [];
      if (data is List) {
        notificaciones = data;
      } else if (data is Map && data.containsKey('notificaciones')) {
        notificaciones = data['notificaciones'] is List ? data['notificaciones'] : [];
      } else if (data is Map && data.containsKey('data')) {
        notificaciones = data['data'] is List ? data['data'] : [];
      }
      
      return {
        'success': true,
        'notificaciones': notificaciones,
        'count': notificaciones.length,
      };
    }
    return {'success': false, 'notificaciones': [], 'count': 0};
  } catch (e) {
    print('Error getting notifications: $e');
    return {'success': false, 'notificaciones': [], 'count': 0};
  }
}
 static Future<Map<String, dynamic>> markNotificationAsRead(int notificacionId, int usuarioId) async {
  try {
    final response = await http.put(
      Uri.parse('${ApiConfig.BASE_URL}/notificaciones/$notificacionId/read'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      // Obtener el nuevo contador de no leídas
      final unreadCount = await getNotificacionesNoLeidas(usuarioId);
      return {
        'success': true, 
        'message': 'Notificación marcada como leída',
        'unreadCount': unreadCount['count'] ?? 0,
      };
    }
    return {'success': false, 'message': 'Error'};
  } catch (e) {
    return {'success': false, 'message': 'Error: $e'};
  }
}

  static Future<Map<String, dynamic>> markAllNotificationsAsRead(int usuarioId) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.BASE_URL}/notificaciones/$usuarioId/read-all'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Todas marcadas como leídas'};
      }
      return {'success': false, 'message': 'Error'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
static Future<Map<String, dynamic>> getNotificacionesNoLeidas(int usuarioId) async {
  try {
    final response = await http.get(
      Uri.parse('${ApiConfig.BASE_URL}/notificaciones/$usuarioId?leida=false'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final notificaciones = data['notificaciones'] ?? [];
      return {
        'success': true,
        'count': notificaciones.length,
        'notificaciones': notificaciones,
      };
    }
    return {'success': false, 'count': 0, 'notificaciones': []};
  } catch (e) {
    print('Error getting unread notifications: $e');
    return {'success': false, 'count': 0, 'notificaciones': []};
  }
}

  static Future<Map<String, dynamic>> getAdminNotificaciones() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/notificaciones/admin/list'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'notificaciones': data['notificaciones'] ?? [],
        };
      }
      return {'success': false, 'notificaciones': []};
    } catch (e) {
      return {'success': false, 'notificaciones': []};
    }
  }

  // ==================== WHATSAPP REMINDERS ====================
  static Future<Map<String, dynamic>> getAllWhatsappReminders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.BASE_URL}/whatsapp/reminders/all'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'reminders': data['reminders'] ?? [],
          'total': data['total'] ?? 0,
        };
      }
      return {'success': false, 'reminders': [], 'total': 0};
    } catch (e) {
      return {'success': false, 'reminders': [], 'total': 0};
    }
  }

  static Future<Map<String, dynamic>> recordWhatsappReminder(
    int defensaId,
    int profesionalId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.BASE_URL}/whatsapp/reminder/record'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'defensaId': defensaId,
          'profesionalId': profesionalId,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Recordatorio registrado'};
      }
      return {'success': false, 'message': 'Error'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
