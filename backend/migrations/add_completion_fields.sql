-- Add completion tracking to defensas table
ALTER TABLE `colegio_profesionales`.`defensas` 
ADD COLUMN `fecha_finalizacion` DATETIME NULL AFTER `estado`;

-- Add constancia_asistencia upload field to postulaciones (it already exists but ensure it's there)
-- This is already in the schema from query-XdWyJ.sql

-- Create a completed_defensas view for easier queries
CREATE OR REPLACE VIEW `colegio_profesionales`.`completed_defensas_view` AS
SELECT 
  d.id,
  d.estudiante,
  d.fecha,
  d.hora,
  d.monto_interno,
  p.profesional_id,
  p.constancia_asistencia,
  d.fecha_finalizacion,
  u.nombre,
  u.apellido,
  u.correo
FROM defensas d
LEFT JOIN postulaciones p ON d.id = p.defensa_id AND p.estado = 'aceptado'
LEFT JOIN usuarios u ON p.profesional_id = u.id
WHERE d.estado = 'finalizado';
