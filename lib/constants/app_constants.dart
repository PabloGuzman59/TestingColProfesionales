/// App Constants and Configuration
/// API_BASE_URL can be easily swapped for deployment:
/// - Emulator: 10.0.2.2:3000
/// - Localhost: localhost:3000
/// - Production: your-domain.com
import 'package:flutter/material.dart';
const String API_BASE_URL = 'http://10.0.2.2:3000/api';

// Color Theme
const Color COLOR_PRIMARY = Color(0xFF4A90E2); // Blue
const Color COLOR_SECONDARY_ORANGE = Color(0xFFF5A623); // Orange
const Color COLOR_SECONDARY_GREEN = Color(0xFF2FC66F); // Green
const Color COLOR_BACKGROUND = Color(0xFFF5F6FA);
const Color COLOR_SURFACE = Color(0xFFFFFFFF);
const Color COLOR_TEXT_PRIMARY = Color(0xFF041A54);
const Color COLOR_TEXT_SECONDARY = Color(0xFF7F8C8D);
const Color COLOR_BORDER = Color(0xFFE8EAED);
const Color COLOR_ERROR = Color(0xFFE74C3C);
const Color COLOR_SUCCESS = Color(0xFF27AE60);
const Color COLOR_WARNING = Color(0xFFF39C12);

// Status Labels
const String STATUS_PENDIENTE = 'pendiente';
const String STATUS_APROBADO = 'aprobado';
const String STATUS_RECHAZADO = 'rechazado';
const String STATUS_ABIERTA = 'abierta';
const String STATUS_CERRADA = 'cerrada';

// Routes
const String ROUTE_LOGIN = '/login';
const String ROUTE_DASHBOARD = '/dashboard';
const String ROUTE_PROFESIONALES = '/profesionales';
const String ROUTE_DEFENSAS = '/defensas';
const String ROUTE_PAGOS = '/pagos';


