-- Fix estado column truncation error in pagos table
ALTER TABLE pagos MODIFY COLUMN estado VARCHAR(50) DEFAULT 'pendiente';

-- Add new status values support
-- Valid estados: pendiente, subido, aprobado, pagado, rechazado, completado
