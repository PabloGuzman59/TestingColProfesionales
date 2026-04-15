const fs = require('fs');
const path = require('path');

// Colors to replace
const colorMap = {
  '0xFF3498DB': '0xFF041A54',  // Primary blue -> Dark blue
  '0xFF2C3E50': '0xFF041A54',  // Dark text -> Dark blue
  '0xFF34495E': '0xFF0A2B7E',  // Secondary -> Lighter dark blue
};

// Files to process
const filesToProcess = [
  'lib/screens/auth/login.dart',
  'lib/screens/auth/recuperar_contrasena.dart',
  'lib/screens/auth/cambiar_contrasena.dart',
  'lib/screens/auth/splash_screen.dart',
  'lib/screens/professional/auth/register_profesional.dart',
  'lib/screens/professional/dashboard/panel_profesional.dart',
  'lib/screens/admin/dashboard/admin_dashboard.dart',
  'lib/screens/admin/defensas/admin_crear_defensa.dart',
  'lib/screens/admin/defensas/admin_editar_defensa.dart',
  'lib/screens/admin/defensas/admin_defensas.dart',
  'lib/screens/admin/defensas/admin_postulantes.dart',
  'lib/screens/admin/notifications/admin_notificaciones.dart',
  'lib/screens/admin/notifications/admin_whatsapp_reminders.dart',
  'lib/screens/admin/pagos/admin_pagos.dart',
  'lib/screens/admin/pagos/admin_registrar_pago.dart',
  'lib/screens/admin/pagos/admin_subir_comprobante.dart',
  'lib/screens/admin/profesionales/admin_crear_profesional.dart',
  'lib/screens/admin/profesionales/admin_pendientes.dart',
  'lib/screens/admin/profesionales/admin_profesional_detalle.dart',
  'lib/screens/admin/profesionales/admin_profesionales.dart',
  'lib/screens/admin/profesionales/perfil_profesional.dart',
  'lib/screens/professional/dashboard/disponibles_tab.dart',
  'lib/screens/professional/dashboard/historial_defensas_tab.dart',
  'lib/screens/professional/dashboard/historial_tab.dart',
  'lib/screens/professional/dashboard/horarios_tab.dart',
  'lib/screens/professional/dashboard/mis_defensas_tab.dart',
  'lib/screens/professional/notifications/notificaciones_screen.dart',
  'lib/widgets/custom_button.dart',
  'lib/widgets/defensa_card.dart',
  'lib/widgets/profesional_card.dart',
  'lib/widgets/stat_card.dart',
];

filesToProcess.forEach(file => {
  const filePath = path.join(__dirname, '..', file);
  
  if (fs.existsSync(filePath)) {
    let content = fs.readFileSync(filePath, 'utf8');
    let modified = false;
    
    Object.keys(colorMap).forEach(oldColor => {
      const newColor = colorMap[oldColor];
      const regex = new RegExp(oldColor, 'g');
      if (regex.test(content)) {
        content = content.replace(regex, newColor);
        modified = true;
        console.log(`✓ Updated ${file}: ${oldColor} → ${newColor}`);
      }
    });
    
    if (modified) {
      fs.writeFileSync(filePath, content, 'utf8');
    }
  } else {
    console.log(`⚠ File not found: ${file}`);
  }
});

console.log('✓ Color replacement completed!');
