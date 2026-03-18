#!/usr/bin/env node

/**
 * Backend Setup & Verification Script
 * Verifies database connection and required dependencies
 */

const mysql = require('mysql2');
const path = require('path');
require('dotenv').config();

console.log('\n╔════════════════════════════════════════════════════════════════╗');
console.log('║     COLEGIO PROFESIONALES - BACKEND SETUP VERIFICATION          ║');
console.log('╚════════════════════════════════════════════════════════════════╝\n');

// Check environment variables
console.log('📋 Verificando variables de entorno...');
const requiredEnvVars = ['DB_HOST', 'DB_USER', 'DB_PASSWORD', 'DB_NAME'];
const missingEnvVars = requiredEnvVars.filter(key => !process.env[key]);

if (missingEnvVars.length > 0) {
  console.error('❌ Variables de entorno faltantes:', missingEnvVars.join(', '));
  console.log('\nℹ️  Crear archivo .env basado en .env.example');
  process.exit(1);
}

console.log('✅ Variables de entorno correctas\n');

// Test database connection
console.log('🔗 Conectando a la base de datos...');

const db = mysql.createConnection({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME
});

db.connect((err) => {
  if (err) {
    console.error('❌ Error de conexión a MySQL:');
    console.error(`   Host: ${process.env.DB_HOST}`);
    console.error(`   Usuario: ${process.env.DB_USER}`);
    console.error(`   Base de datos: ${process.env.DB_NAME}`);
    console.error(`   Error: ${err.message}\n`);
    process.exit(1);
  }

  console.log('✅ Conectado a MySQL exitosamente\n');

  // Verify tables
  console.log('📊 Verificando tablas de la base de datos...');
  const requiredTables = [
    'usuarios',
    'defensas',
    'horarios',
    'postulaciones',
    'pagos'
  ];

  db.query('SHOW TABLES', (err, tables) => {
    if (err) {
      console.error('❌ Error al verificar tablas:', err.message);
      db.end();
      process.exit(1);
    }

    const existingTables = tables.map(t => Object.values(t)[0]);
    const missingTables = requiredTables.filter(t => !existingTables.includes(t));

    if (missingTables.length > 0) {
      console.error('❌ Tablas faltantes:', missingTables.join(', '));
      console.log('\nℹ️  Ejecutar: mysql -u root -p colegio_profesionales < backend/database/schema.sql\n');
      db.end();
      process.exit(1);
    }

    console.log('✅ Todas las tablas existen\n');

    // Verify dependencies
    console.log('📦 Verificando dependencias del proyecto...');
    const requiredPackages = [
      'express',
      'mysql2',
      'bcrypt',
      'jsonwebtoken',
      'cors',
      'dotenv'
    ];

    try {
      requiredPackages.forEach(pkg => {
        require(pkg);
        console.log(`   ✅ ${pkg}`);
      });
    } catch (e) {
      console.error(`❌ Dependencia faltante: ${e.message}`);
      console.log('\nℹ️  Ejecutar: npm install\n');
      db.end();
      process.exit(1);
    }

    console.log('\n╔════════════════════════════════════════════════════════════════╗');
    console.log('║                    ✅ TODO ESTÁ LISTO                         ║');
    console.log('╠════════════════════════════════════════════════════════════════╣');
    console.log('║ Base de datos: CONECTADA                                       ║');
    console.log('║ Tablas: CREADAS                                                ║');
    console.log('║ Dependencias: INSTALADAS                                       ║');
    console.log('╠════════════════════════════════════════════════════════════════╣');
    console.log('║ Para iniciar el servidor:                                      ║');
    console.log('║   npm run dev     (desarrollo)                                 ║');
    console.log('║   npm start       (producción)                                 ║');
    console.log('╚════════════════════════════════════════════════════════════════╝\n');

    db.end();
    process.exit(0);
  });
});
