const db = require("../config/db");

// Get all pagos
const getPagos = (req, res) => {
  const query = `SELECT p.*, u.nombre, u.apellido, d.estudiante FROM pagos p
    LEFT JOIN usuarios u ON p.profesional_id = u.id
    LEFT JOIN defensas d ON p.defensa_id = d.id
    ORDER BY p.created_at DESC`;
  
  db.query(query, (err, result) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error en la base de datos" });
    }
    res.json({ success: true, pagos: result });
  });
};

// Get pagos by profesional
const getPagosByProfesional = (req, res) => {
  const { profesionalId } = req.params;
  
  const query = `SELECT p.*, d.estudiante, d.fecha FROM pagos p
    LEFT JOIN defensas d ON p.defensa_id = d.id
    WHERE p.profesional_id = ?
    ORDER BY p.created_at DESC`;

  db.query(query, [profesionalId], (err, result) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error en la base de datos" });
    }
    res.json({ success: true, pagos: result });
  });
};

// Get pagos by estado
const getPagosByEstado = (req, res) => {
  const { estado } = req.params;
  const validEstados = ["pendiente", "pagado", "rechazado"];
  
  if (!validEstados.includes(estado)) {
    return res.status(400).json({ error: "Estado inválido" });
  }

  const query = `SELECT p.*, u.nombre, u.apellido, d.estudiante FROM pagos p
    LEFT JOIN usuarios u ON p.profesional_id = u.id
    LEFT JOIN defensas d ON p.defensa_id = d.id
    WHERE p.estado = ?
    ORDER BY p.created_at DESC`;

  db.query(query, [estado], (err, result) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error en la base de datos" });
    }
    res.json({ success: true, pagos: result });
  });
};

// Create pago
const createPago = (req, res) => {
  const { profesional_id, defensa_id, monto_pagado, comprobante } = req.body;

  if (!profesional_id || !defensa_id || !monto_pagado) {
    return res.status(400).json({
      error: "profesional_id, defensa_id y monto_pagado son requeridos"
    });
  }

  const query = `INSERT INTO pagos (profesional_id, defensa_id, monto_pagado, comprobante, estado)
    VALUES (?, ?, ?, ?, 'pendiente')`;

  db.query(
    query,
    [profesional_id, defensa_id, monto_pagado, comprobante || null],
    (err, result) => {
      if (err) {
        console.error("[ERROR] Database error:", err);
        return res.status(500).json({ error: "Error al crear el pago" });
      }
      res.status(201).json({
        success: true,
        id: result.insertId,
        message: "Pago creado exitosamente"
      });
    }
  );
};

// Update pago status
const updatePagoStatus = (req, res) => {
  const { id } = req.params;
  const { estado, comprobante } = req.body;

  if (!estado) {
    return res.status(400).json({ error: "Estado es requerido" });
  }

  const validEstados = ["pendiente", "pagado", "rechazado"];
  if (!validEstados.includes(estado)) {
    return res.status(400).json({ error: "Estado inválido" });
  }

  const query = `UPDATE pagos SET estado = ?, comprobante = ?, fecha_pago = CURDATE() WHERE id = ?`;

  db.query(query, [estado, comprobante || null, id], (err, result) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error al actualizar el pago" });
    }
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "Pago no encontrado" });
    }
    res.json({ success: true, message: "Pago actualizado exitosamente" });
  });
};

// Delete pago
const deletePago = (req, res) => {
  const { id } = req.params;
  const query = "DELETE FROM pagos WHERE id = ?";

  db.query(query, [id], (err, result) => {
    if (err) {
      console.error("[ERROR] Database error:", err);
      return res.status(500).json({ error: "Error al eliminar el pago" });
    }
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "Pago no encontrado" });
    }
    res.json({ success: true, message: "Pago eliminado exitosamente" });
  });
};

// Upload comprobante for a pago
const uploadComprobante = (req, res) => {
  const { id } = req.params;
  
  console.log("[v0] Upload request for pago ID:", id);
  console.log("[v0] File received:", req.file ? req.file.filename : "NO FILE");

  if (!req.file) {
    console.log("[v0] No file provided in request");
    return res.status(400).json({ error: "Archivo requerido", success: false });
  }

  const comprobanteRuta = `/uploads/comprobantes/${req.file.filename}`;
  console.log("[v0] Comprobante ruta:", comprobanteRuta);

  const query = `UPDATE pagos 
    SET comprobante = ?, estado = 'aprobado', fecha_pago = CURDATE() 
    WHERE id = ?`;

  db.query(query, [comprobanteRuta, id], (err, result) => {
    if (err) {
      console.error("[ERROR] Database error in uploadComprobante:", err);
      return res.status(500).json({ 
        error: "Error al actualizar el pago", 
        success: false,
        details: err.message 
      });
    }

    if (result.affectedRows === 0) {
      console.log("[v0] Pago ID not found:", id);
      return res.status(404).json({ 
        error: "Pago no encontrado", 
        success: false 
      });
    }

    console.log("[v0] Comprobante uploaded successfully for pago:", id);
    res.status(200).json({
      success: true,
      message: "Comprobante subido exitosamente",
      comprobante: comprobanteRuta,
      pagoId: id
    });
  });
};

module.exports = {
  getPagos,
  getPagosByProfesional,
  getPagosByEstado,
  createPago,
  updatePagoStatus,
  deletePago,
  uploadComprobante
};
