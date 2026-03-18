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
        title: const Text('Cambiar Contraseña'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Text(
              widget.esPrivilegido
                  ? 'Crea tu contraseña'
                  : 'Cambiar contraseña',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              widget.esPrivilegido
                  ? 'Esta es tu primera vez. Por favor crea una contraseña segura.'
                  : 'Ingresa tu contraseña actual y luego tu nueva contraseña.',
              style: const TextStyle(color: Color(0xFF7F8C8D)),
            ),
            const SizedBox(height: 32),
            if (!widget.esPrivilegido) ...[
              // Campo de contraseña actual (solo si no es primera vez)
              Text(
                'Contraseña Actual',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contrasenaActualController,
                obscureText: !mostrarActual,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(mostrarActual
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () {
                      setState(() {
                        mostrarActual = !mostrarActual;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
            ],
            // Campo de contraseña nueva
            Text(
              'Nueva Contraseña',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: contrasenaNewController,
              obscureText: !mostrarNueva,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(mostrarNueva
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      mostrarNueva = !mostrarNueva;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
              ),
            ),
            const SizedBox(height: 20),
            // Campo de confirmación
            Text(
              'Confirmar Contraseña',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmarController,
              obscureText: !mostrarConfirmar,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(mostrarConfirmar
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    setState(() {
                      mostrarConfirmar = !mostrarConfirmar;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _cambiarContrasena,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90E2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text('Cambiar Contraseña'),
              ),
            ),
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
