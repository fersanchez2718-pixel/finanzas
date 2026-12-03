-- ======================================================================
-- RESTAURAR Y PROTEGER LA CUENTA SUPERADMIN DE FERNANDO RAMÍREZ
-- Ejecutar en HeidiSQL con F9
-- ======================================================================

USE `railway`; -- Si estás en tu base local de AppServ cambia a: USE `finanzas_bd`;

-- 1. Reinsertar la cuenta de Fernando Ramírez con su ID original (4)
--    Contraseña por defecto: Admin123!
INSERT INTO `usuarios` (
  `id_usuario`,
  `nombre_completo`,
  `nombre_negocio`,
  `username`,
  `email`,
  `password_hash`,
  `rol`,
  `estado`,
  `tema_preferido`
) VALUES (
  4,
  'Fernando Ramírez',
  'FoodERP Restaurant & Gourmet',
  'fernandoramirez',
  'fernandoramirez@gmail.com',
  '3937a05f698bafae8a3a5bdb6eca98bd9fb9a622d3217978fa7f3f4317c42008',
  'SuperAdmin',
  'Activo',
  'nvidia-dark'
)
ON DUPLICATE KEY UPDATE
  `nombre_completo` = VALUES(`nombre_completo`),
  `nombre_negocio`  = VALUES(`nombre_negocio`),
  `username`        = VALUES(`username`),
  `email`           = VALUES(`email`),
  `password_hash`   = VALUES(`password_hash`),
  `rol`             = 'SuperAdmin',
  `estado`          = 'Activo';

-- 2. Trigger de protección: impide eliminar ÚNICAMENTE a este SuperAdmin
--    (funciona tanto desde la app web como directamente desde HeidiSQL)
DROP TRIGGER IF EXISTS `proteger_eliminar_superadmin_fernando`;

DELIMITER $$

CREATE TRIGGER `proteger_eliminar_superadmin_fernando`
BEFORE DELETE ON `usuarios`
FOR EACH ROW
BEGIN
  IF LOWER(OLD.email) = 'fernandoramirez@gmail.com'
     OR LOWER(OLD.username) = 'fernandoramirez' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Operación bloqueada: La cuenta SuperAdmin de Fernando Ramírez está protegida y no puede ser eliminada.';
  END IF;
END $$

DELIMITER ;

-- 3. Verificar que quedó restaurado correctamente
SELECT id_usuario, nombre_completo, username, email, rol, estado
FROM `usuarios`
WHERE email = 'fernandoramirez@gmail.com';
