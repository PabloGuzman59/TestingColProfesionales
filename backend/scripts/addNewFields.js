const mysql = require('mysql2/promise');
const path = require('path');

// Configuración de conexión
const db_config = {
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'colegio_profesionales',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
};

async function runMigration() {
  const connection = await mysql.createConnection(db_config);
  
  try {
    console.log("[v0] Iniciando migración de campos...");

    const queries = [
      // Añadir columnas a postulaciones si no existen
      `ALTER TABLE postulaciones ADD COLUMN IF NOT EXISTS motivo_rechazo VARCHAR(500) DEFAULT NULL`,
      `ALTER TABLE postulaciones ADD COLUMN IF NOT EXISTS constancia_asistencia VARCHAR(255) DEFAULT NULL`,
    ];

    for (let i = 0; i < queries.length; i++) {
      try {
        await connection.query(queries[i]);
        console.log(`[SUCCESS] Query ${i + 1} ejecutada`);
      } catch (err) {
        if (err.code === "ER_DUP_FIELDNAME") {
          console.log(`[v0] Campo ya existe (query ${i + 1})`);
        } else {
          console.error(`[ERROR] Query ${i + 1}:`, err.message);
        }
      }
    }

    console.log("[SUCCESS] Migración completada");
    await connection.end();
    process.exit(0);
  } catch (err) {
    console.error("[ERROR] Error en migración:", err);
    process.exit(1);
  }
}

runMigration();
