import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CambiarContrasenaScreen extends StatefulWidget {
  final int usuarioId;
  final bool esPrivilegido; // true si es la primera vez que entra

  const CambiarContrasenaScreen({
    required this.usuarioId,
    this.esPrivilegido = false,
  });

  @override
  _CambiarContrasenaScreenState createState() =>
      _CambiarContrasenaScreenState();
}

class _CambiarContrasenaScreenState extends State<CambiarContrasenaScreen> {
  final TextEditingController contrasenaActualController =
      TextEditingController();
  final TextEditingController contrasenaNewController = TextEditingController();
  final TextEditingController confirmarController = TextEditingController();

  bool mostrarActual = false;
  bool mostrarNueva = false;
  bool mostrarConfirmar = false;
  bool isLoading = false;

  Future<void> _cambiarContrasena() async {
    if (widget.esPrivilegido) {
      // Primera vez: solo pide contraseña nueva
      if (contrasenaNewController.text.isEmpty ||
          confirmarController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor completa todos los campos')),
        );
        return;
      }

      if (contrasenaNewController.text != confirmarController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las contraseñas no coinciden')),
        );
        return;
      }

      if (contrasenaNewController.text.length < 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('La contraseña debe tener al menos 6 caracteres')),
        );
        return;
      }
    } else {
      // Cambio normal: valida contraseña actual
      if (contrasenaActualController.text.isEmpty ||
          contrasenaNewController.text.isEmpty ||
          confirmarController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor completa todos los campos')),
        );
        return;
      }

      if (contrasenaNewController.text != confirmarController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las contraseñas no coinciden')),
        );
        return;
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      Map<String, dynamic> result;

      if (widget.esPrivilegido) {
        // Primera vez: cambiar contraseña sin validar la anterior
        result = await ApiService.cambiarContrasenaProimeraVez(
          widget.usuarioId,
          contrasenaNewController.text,
        );
      } else {
        // Cambio normal: validar contraseña actual
        result = await ApiService.cambiarContrasena(
          widget.usuarioId,
          contrasenaActualController.text,
          contrasenaNewController.text,
        );
      }

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contraseña cambiada exitosamente'),
            backgroundColor: Color(0xFF2FC66F),
          ),
        );

        // Si es la primera vez (esPrivilegido), ir al panel profesional
        // Si no, solo pop para volver al panel anterior
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            if (widget.esPrivilegido) {
              // Primera vez: reemplazar esta pantalla con panel profesional
              Navigator.of(context).pushReplacementNamed(
                '/panel_profesional',
                arguments: {'profesionalId': widget.usuarioId},
              );
            } else {
              // Cambio normal: volver al panel anterior
              Navigator.pop(context);
            }
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Error al cambiar contraseña'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF041A54).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.lock_outline,
                color: Color(0xFF041A54),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Cambiar Contraseña',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Encabezado
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF041A54).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF041A54).withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.esPrivilegido
                        ? 'Crear Tu Contraseña'
                        : 'Cambiar Contraseña',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.esPrivilegido
                        ? 'Esta es tu primera vez. Crea una contraseña segura con al menos 6 caracteres.'
                        : 'Ingresa tu contraseña actual y luego tu nueva contraseña.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF7F8C8D),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (!widget.esPrivilegido) ...[
              // Campo de contraseña actual
              const Text(
                'Contraseña Actual',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contrasenaActualController,
                obscureText: !mostrarActual,
                decoration: InputDecoration(
                  labelText: 'Ingresa tu contraseña actual',
                  prefixIcon: const Icon(Icons.lock_outlined,
                      color: Color(0xFF041A54)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      mostrarActual
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: const Color(0xFF041A54),
                    ),
                    onPressed: () {
                      setState(() {
                        mostrarActual = !mostrarActual;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F6FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFE8EAED),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFE8EAED),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF041A54),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
            ],
            // Campo de contraseña nueva
            const Text(
              'Nueva Contraseña',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: contrasenaNewController,
              obscureText: !mostrarNueva,
              decoration: InputDecoration(
                labelText: 'Mínimo 6 caracteres',
                prefixIcon: const Icon(Icons.lock_outlined,
                    color: Color(0xFF041A54)),
                suffixIcon: IconButton(
                  icon: Icon(
                    mostrarNueva
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: const Color(0xFF041A54),
                  ),
                  onPressed: () {
                    setState(() {
                      mostrarNueva = !mostrarNueva;
                    });
                  },
                ),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EAED),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EAED),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF041A54),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            // Campo de confirmación
            const Text(
              'Confirmar Contraseña',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmarController,
              obscureText: !mostrarConfirmar,
              decoration: InputDecoration(
                labelText: 'Confirma tu nueva contraseña',
                prefixIcon: const Icon(Icons.lock_outlined,
                    color: Color(0xFF041A54)),
                suffixIcon: IconButton(
                  icon: Icon(
                    mostrarConfirmar
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: const Color(0xFF041A54),
                  ),
                  onPressed: () {
                    setState(() {
                      mostrarConfirmar = !mostrarConfirmar;
                    });
                  },
                ),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EAED),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EAED),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF041A54),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _cambiarContrasena,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF041A54),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        'Cambiar Contraseña',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    contrasenaActualController.dispose();
    contrasenaNewController.dispose();
    confirmarController.dispose();
    super.dispose();
  }
}
