const mysql = require('mysql2/promise');
require('dotenv').config();

const runMigration = async () => {
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
  });

  try {
    console.log('[INFO] Iniciando migración para agregar motivo_rechazo...');

    // Agregar columna motivo_rechazo a usuarios
    await connection.execute(`
      ALTER TABLE usuarios 
      ADD COLUMN IF NOT EXISTS motivo_rechazo TEXT
    `);
    console.log('[SUCCESS] Columna motivo_rechazo agregada a tabla usuarios');

    console.log('[INFO] ✓ Migración completada correctamente');
    process.exit(0);
  } catch (error) {
    console.error('[ERROR]', error.message);
    process.exit(1);
  } finally {
    await connection.end();
  }
};

runMigration();
