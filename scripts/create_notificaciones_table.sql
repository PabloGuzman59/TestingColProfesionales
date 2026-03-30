-- Create notificaciones table if it doesn't exist
CREATE TABLE IF NOT EXISTS `colegio_profesionales`.`notificaciones` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `usuario_id` INT NULL DEFAULT NULL,
  `tipo` VARCHAR(50) NULL DEFAULT NULL COMMENT 'postulacion, defensa_creada, pago_recibido, solicitud_recibida, aceptacion, rechazo',
  `defensa_id` INT NULL DEFAULT NULL,
  `profesional_id` INT NULL DEFAULT NULL,
  `titulo` VARCHAR(255) NULL DEFAULT NULL,
  `mensaje` TEXT NULL DEFAULT NULL,
  `motivo` TEXT NULL DEFAULT NULL,
  `leida` BOOLEAN DEFAULT FALSE,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  INDEX `idx_notificaciones_usuario` (`usuario_id` ASC),
  INDEX `idx_notificaciones_tipo` (`tipo` ASC),
  INDEX `idx_notificaciones_defensa` (`defensa_id` ASC),
  INDEX `idx_notificaciones_profesional` (`profesional_id` ASC),
  INDEX `idx_notificaciones_leida` (`leida` ASC),
  CONSTRAINT `notificaciones_ibfk_1`
    FOREIGN KEY (`usuario_id`)
    REFERENCES `colegio_profesionales`.`usuarios` (`id`)
    ON DELETE CASCADE,
  CONSTRAINT `notificaciones_ibfk_2`
    FOREIGN KEY (`defensa_id`)
    REFERENCES `colegio_profesionales`.`defensas` (`id`)
    ON DELETE CASCADE,
  CONSTRAINT `notificaciones_ibfk_3`
    FOREIGN KEY (`profesional_id`)
    REFERENCES `colegio_profesionales`.`usuarios` (`id`)
    ON DELETE CASCADE
)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;

-- Add some indices for better query performance
CREATE INDEX IF NOT EXISTS `idx_notificaciones_created_at` ON `colegio_profesionales`.`notificaciones` (`created_at` ASC);
