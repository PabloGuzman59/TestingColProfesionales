const mysql = require('mysql2/promise');
require('dotenv').config();

const runCalculation = async () => {
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
  });

  try {
    console.log('[INFO] Calculando montos para todos los profesionales...');

    // Obtener todos los profesionales
    const [profesionales] = await connection.execute(`
      SELECT id FROM usuarios WHERE rol = 'profesional'
    `);

    for (const prof of profesionales) {
      const profId = prof.id;

      // Calcular total ganado (pagos pagados)
      const [ganados] = await connection.execute(`
        SELECT COALESCE(SUM(monto_pagado), 0) as total
        FROM pagos
        WHERE profesional_id = ? AND estado = 'pagado'
      `, [profId]);

      const totalGanado = ganados[0].total || 0;

      // Calcular pendiente (pagos pendientes o con comprobante)
      const [pendientes] = await connection.execute(`
        SELECT COALESCE(SUM(monto_pagado), 0) as total
        FROM pagos
        WHERE profesional_id = ? AND (estado = 'pendiente' OR estado = 'comprobante_subido')
      `, [profId]);

      const totalPendiente = pendientes[0].total || 0;

      // Actualizar usuario
      await connection.execute(`
        UPDATE usuarios
        SET total_ganado = ?, pendiente = ?
        WHERE id = ?
      `, [totalGanado, totalPendiente, profId]);

      console.log(`[SUCCESS] Profesional ${profId}: Ganado=${totalGanado}, Pendiente=${totalPendiente}`);
    }

    console.log('[INFO] ✓ Cálculo de montos completado');
    process.exit(0);
  } catch (error) {
    console.error('[ERROR]', error.message);
    process.exit(1);
  } finally {
    await connection.end();
  }
};

runCalculation();
