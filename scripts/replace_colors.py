#!/usr/bin/env python3
import os
import re
from pathlib import Path

# Directorio base
base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lib_dir = os.path.join(base_dir, 'lib')

# Colores a reemplazar
color_replacements = {
    # Reemplazar azul claro por azul oscuro corporativo
    '0xFF3498DB': '0xFF041A54',
    '3498DB': '041A54',
    
    # Reemplazar gris oscuro por azul oscuro corporativo
    '0xFF2C3E50': '0xFF041A54',
    '2C3E50': '041A54',
    
    # Reemplazar secundario gris por azul oscuro corporativo
    '0xFF34495E': '0xFF0A2B7E',
    '34495E': '0A2B7E',
}

def replace_colors_in_file(file_path):
    """Reemplaza colores en un archivo"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Realizar reemplazos
        for old_color, new_color in color_replacements.items():
            content = content.replace(old_color, new_color)
        
        # Escribir el archivo si hubo cambios
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            return True
        return False
    except Exception as e:
        print(f"Error en {file_path}: {e}")
        return False

def main():
    """Procesa todos los archivos Dart"""
    count = 0
    total = 0
    
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart'):
                file_path = os.path.join(root, file)
                total += 1
                if replace_colors_in_file(file_path):
                    count += 1
                    print(f"✓ Actualizado: {file}")
    
    print(f"\n✅ Archivos actualizados: {count}/{total}")

if __name__ == '__main__':
    main()