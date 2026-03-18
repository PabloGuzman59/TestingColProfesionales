-- Migración: Agregar campos para motivo de rechazo y constancia de asistencia
-- Fecha: 2026-03-08

-- Agregar columnas a postulaciones si no existen
ALTER TABLE postulaciones ADD COLUMN IF NOT EXISTS motivo_rechazo VARCHAR(500) DEFAULT NULL AFTER estado;
ALTER TABLE postulaciones ADD COLUMN IF NOT EXISTS constancia_asistencia VARCHAR(255) DEFAULT NULL AFTER motivo_rechazo;

-- Verificar que se crearon correctamente
-- SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'postulaciones' AND COLUMN_NAME IN ('motivo_rechazo', 'constancia_asistencia');
