const mysql = require('mysql2/promise');
require('dotenv').config();

const runSetup = async () => {
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
  });

  try {
    console.log('[INFO] Iniciando configuración de BD...');

    // Agregar columnas a defensas
    await connection.execute(`
      ALTER TABLE defensas 
      ADD COLUMN IF NOT EXISTS num_postulados INT DEFAULT 0,
      ADD COLUMN IF NOT EXISTS documento_academico VARCHAR(255)
    `);
    console.log('[SUCCESS] Columnas agregadas a tabla defensas');

    // Agregar motivo a postulaciones
    await connection.execute(`
      ALTER TABLE postulaciones 
      ADD COLUMN IF NOT EXISTS motivo TEXT
    `);
    console.log('[SUCCESS] Columna motivo agregada a tabla postulaciones');

    // Agregar columnas de montos a usuarios
    await connection.execute(`
      ALTER TABLE usuarios 
      ADD COLUMN IF NOT EXISTS total_ganado DECIMAL(10, 2) DEFAULT 0,
      ADD COLUMN IF NOT EXISTS pendiente DECIMAL(10, 2) DEFAULT 0
    `);
    console.log('[SUCCESS] Columnas de montos agregadas a tabla usuarios');

    // Actualizar num_postulados
    await connection.execute(`
      UPDATE defensas d 
      SET num_postulados = (
        SELECT COUNT(*) FROM postulaciones p 
        WHERE p.defensa_id = d.id AND p.estado = 'aceptado'
      )
    `);
    console.log('[SUCCESS] num_postulados actualizado');

    console.log('[INFO] ✓ Base de datos configurada correctamente');
    process.exit(0);
  } catch (error) {
    console.error('[ERROR]', error.message);
    process.exit(1);
  } finally {
    await connection.end();
  }
};

runSetup();
