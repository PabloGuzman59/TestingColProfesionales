#!/usr/bin/env python3
import os
import re

# Color a reemplazar
old_color = "0xFF4A90E2"
new_color = "0xFF041A54"

# Directorio base
base_dir = "/vercel/share/v0-project"

# Archivos específicos donde encontramos el color
files_to_fix = [
    "lib/screens/professional/dashboard/mis_defensas_tab.dart",
    "lib/screens/professional/dashboard/horarios_tab.dart",
    "lib/screens/professional/dashboard/historial_tab.dart",
    "lib/screens/professional/dashboard/historial_defensas_tab.dart",
    "lib/screens/professional/dashboard/disponibles_tab.dart",
    "lib/screens/professional/auth/register_profesional.dart",
    "lib/screens/auth/recuperar_contrasena.dart",
    "lib/constants/app_constants.dart",
    "lib/screens/admin/profesionales/perfil_profesional.dart",
    "lib/screens/admin/profesionales/admin_profesionales.dart",
    "lib/screens/admin/profesionales/admin_profesional_detalle.dart",
    "lib/screens/admin/profesionales/admin_pendientes.dart",
    "lib/screens/admin/profesionales/admin_crear_profesional.dart",
    "lib/screens/admin/defensas/admin_editar_defensa.dart",
    "lib/screens/admin/defensas/admin_defensas.dart",
    "lib/screens/admin/defensas/admin_crear_defensa.dart",
    "lib/screens/admin/pagos/admin_pagos.dart",
    "lib/screens/admin/pagos/admin_subir_comprobante.dart",
    "lib/screens/admin/pagos/admin_registrar_pago.dart",
]

count = 0
for file_path in files_to_fix:
    full_path = os.path.join(base_dir, file_path)
    
    if os.path.exists(full_path):
        with open(full_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Contar reemplazos
        replacements = content.count(old_color)
        
        # Reemplazar
        new_content = content.replace(old_color, new_color)
        
        # Escribir si hubo cambios
        if new_content != content:
            with open(full_path, 'w', encoding='utf-8') as f:
                f.write(new_content)
            print(f"✓ {file_path}: {replacements} reemplazos")
            count += replacements
        else:
            print(f"- {file_path}: sin cambios")
    else:
        print(f"✗ {file_path}: NO ENCONTRADO")

print(f"\nTotal: {count} colores reemplazados de #4A90E2 a #041A54")