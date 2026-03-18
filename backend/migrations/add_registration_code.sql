-- Add registration code field to usuarios table
-- This field will be used to verify in-person registration at schools

ALTER TABLE `colegio_profesionales`.`usuarios` 
ADD COLUMN `codigo_registro` VARCHAR(20) NULL UNIQUE AFTER `id`;

-- Create an index for faster lookups
CREATE INDEX `idx_usuarios_codigo_registro` ON `colegio_profesionales`.`usuarios` (`codigo_registro` ASC);
