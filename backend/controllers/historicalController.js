const db = require("../config/db");

// Obtener historial de defensas completadas del profesional
const getDefensasHistorial = (req, res) => {
  const { profesionalId } = req.params;

  const query = `
    SELECT 
      d.id,
      d.estudiante,
      d.tipo_documento,
      d.fecha,
      d.hora,
      d.lugar,
      d.universidad,
      d.monto_interno,
      d.estado,
      p.estado as postulacion_estado,
      p.constancia_asistencia,
      pg.estado as pago_estado,
      pg.comprobante
    FROM defensas d
    INNER JOIN postulaciones p ON d.id = p.defensa_id
    LEFT JOIN pagos pg ON d.id = pg.defensa_id AND pg.profesional_id = ?
    WHERE p.profesional_id = ? AND (d.estado = 'finalizado' OR p.estado = 'aceptado')
    ORDER BY d.fecha DESC
  `;

  db.query(query, [profesionalId, profesionalId], (err, results) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error en la base de datos" });
    }
    res.json({ success: true, historial: results });
  });
};

module.exports = {
  getDefensasHistorial
};
