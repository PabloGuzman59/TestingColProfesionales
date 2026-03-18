#!/usr/bin/env node

const db = require("../config/db");

console.log("[INFO] Iniciando migración automática...\n");

// Array de migraciones a ejecutar
const migrations = [
  // 1. Agregar campo motivo_rechazo
  {
    name: "Agregar motivo_rechazo",
    sql: `ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS motivo_rechazo TEXT NULL DEFAULT NULL`
  },
  // 2. Agregar campo debe_cambiar_password
  {
    name: "Agregar debe_cambiar_password",
    sql: `ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS debe_cambiar_password BOOLEAN DEFAULT FALSE`
  },
  // 3. Actualizar usuarios recientes para cambiar contraseña
  {
    name: "Marcar usuarios recientes para cambio de contraseña",
    sql: `UPDATE usuarios SET debe_cambiar_password = TRUE WHERE rol = 'profesional' AND (estado = 'aprobado' OR estado = 'pendiente') AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)`
  }
];

let completedMigrations = 0;

// Ejecutar migraciones en secuencia
migrations.forEach((migration, index) => {
  db.query(migration.sql, (err, result) => {
    if (err) {
      console.error(`[ERROR] ${migration.name}: ${err.message}`);
    } else {
      console.log(`[SUCCESS] ${migration.name}`);
      completedMigrations++;
    }

    // Si todas las migraciones están completas, mostrar status final
    if (index === migrations.length - 1) {
      setTimeout(() => {
        console.log(`\n[INFO] Migraciones completadas: ${completedMigrations}/${migrations.length}`);
        
        // Verificar campos
        db.query(
          `SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'colegio_profesionales' AND TABLE_NAME = 'usuarios' AND COLUMN_NAME IN ('motivo_rechazo', 'debe_cambiar_password')`,
          (err, result) => {
            if (!err) {
              console.log(`[INFO] Campos verificados en tabla usuarios:`);
              result.forEach(row => {
                console.log(`  - ${row.COLUMN_NAME}: OK`);
              });
            }
            
            // Mostrar algunos usuarios
            db.query(
              `SELECT id, nombre, correo, rol, estado, debe_cambiar_password FROM usuarios WHERE rol = 'profesional' LIMIT 5`,
              (err, result) => {
                if (!err && result.length > 0) {
                  console.log(`\n[INFO] Usuarios profesionales (muestra):`);
                  result.forEach(user => {
                    const flagText = user.debe_cambiar_password ? '✓ Debe cambiar' : '✗ No requiere';
                    console.log(`  ${user.id}. ${user.nombre} (${user.correo}) - ${flagText}`);
                  });
                }
                process.exit(0);
              }
            );
          }
        );
      }, 500);
    }
  });
});
