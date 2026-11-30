-- ======================================================================
-- GENERADOR COMPACTO DE 1,500 REGISTROS POR TABLA (MEDIANTE BUCLE WHILE)
-- Menos de 90 líneas de código - Ejecutable directamente en HeidiSQL con F9
-- ======================================================================

USE `railway`; -- Si estás en tu base de datos local de AppServ cambia a: USE `finanzas_bd`;

SET FOREIGN_KEY_CHECKS = 0;

DROP PROCEDURE IF EXISTS PoblarDatosERP;

DELIMITER $$

CREATE PROCEDURE PoblarDatosERP()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE v_fecha DATE;
  DECLARE v_metodo VARCHAR(30);
  DECLARE v_cant INT;
  DECLARE v_precio DECIMAL(10,2);
  DECLARE v_prod_id INT;
  DECLARE v_subtotal DECIMAL(10,2);

  -- 1. Limpieza de pruebas anteriores (IDs >= 100) para dejar exactamente 1,500 limpios
  DELETE FROM `detalle_venta` WHERE `id_detalle` >= 100;
  DELETE FROM `ventas` WHERE `id_venta` >= 100;
  DELETE FROM `pagos_empleados` WHERE `id_pago` >= 100;
  DELETE FROM `gastos_operativos` WHERE `id_gasto` >= 100;
  DELETE FROM `desperdicios` WHERE `id_desperdicio` >= 100;
  DELETE FROM `compras_materia_prima` WHERE `id_compra` >= 100;

  -- 2. Bucle incremental de 1 hasta 1,500 registros por tabla
  WHILE i <= 1500 DO
    -- Distribución cronológica progresiva desde 2025-01-01 hasta 2026-11-28
    SET v_fecha = DATE_ADD('2025-01-01', INTERVAL FLOOR((i - 1) * 700 / 1500) DAY);
    SET v_metodo = ELT(1 + (i % 4), 'Efectivo', 'Tarjeta de Débito', 'Tarjeta de Crédito', 'Transferencia');
    
    -- TABLA 1: Compras de Materia Prima (1,500)
    INSERT INTO `compras_materia_prima` (`id_compra`, `id_materia_prima`, `fecha_compra`, `cantidad`, `costo_total`, `id_usuario`)
    VALUES (1000 + i, 2 + (i % 12), v_fecha, 10 + (i % 30), 200.00 + ((i % 50) * 45.00), 4);

    -- TABLA 2: Desperdicios / Mermas (1,500)
    INSERT INTO `desperdicios` (`id_desperdicio`, `id_materia_prima`, `fecha`, `cantidad_desperdiciada`, `porcentaje_desperdicio`, `motivo`, `id_usuario`)
    VALUES (
      1000 + i, 
      2 + (i % 12), 
      v_fecha, 
      0.5 + ((i % 20) * 0.1), 
      2.0 + ((i % 15) * 0.3), 
      ELT(1 + (i % 5), 'Recorte de grasa y limpieza', 'Exceso de cocción', 'Verdura sobremadura', 'Pan aplastado', 'Lote caducado'),
      4
    );

    -- TABLA 3: Gastos Operativos (1,500)
    INSERT INTO `gastos_operativos` (`id_gasto`, `concepto`, `categoria`, `monto`, `fecha_gasto`, `metodo_pago`, `comprobante_referencia`, `notas`, `id_usuario`)
    VALUES (
      1000 + i,
      ELT(1 + (i % 6), 'Renta Local Comercial', 'Consumo CFE Luz', 'Gas LP Estacionario', 'Internet y Teléfono', 'Insumos Limpieza', 'Empaques Térmicos'),
      ELT(1 + (i % 6), 'Renta', 'Servicios', 'Servicios', 'Servicios', 'Insumos Limpieza', 'Empaques'),
      500.00 + ((i % 40) * 75.00),
      v_fecha,
      v_metodo,
      CONCAT('FAC-', 1000 + i),
      'Gasto operativo ordinario del negocio',
      4
    );

    -- TABLA 4: Pagos Empleados / Nómina (1,500)
    INSERT INTO `pagos_empleados` (`id_pago`, `id_empleado`, `fecha_pago`, `periodo`, `dias_trabajados`, `sueldo_diario`, `total_pagado`, `metodo_pago`, `bonos`, `deducciones`, `notas`, `id_usuario`)
    VALUES (
      1000 + i,
      1 + (i % 5),
      v_fecha,
      CONCAT('Quincena ', DATE_FORMAT(v_fecha, '%Y-%m')),
      15,
      350.00 + ((i % 5) * 50.00),
      5250.00 + ((i % 5) * 750.00),
      v_metodo,
      IF(i % 7 = 0, 300.00, 0.00),
      IF(i % 13 = 0, 150.00, 0.00),
      'Pago quincenal de nómina',
      4
    );

    -- TABLA 5 y 6: Ventas y Detalle de Venta vinculados 1:1 (1,500 en cada una)
    SET v_prod_id = 1 + (i % 6);
    SET v_cant = 1 + (i % 5);
    SET v_precio = ELT(v_prod_id, 120.00, 165.00, 140.00, 65.00, 30.00, 35.00);
    SET v_subtotal = v_cant * v_precio;

    INSERT INTO `ventas` (`id_venta`, `fecha_venta`, `total`, `metodo_pago`, `id_usuario`)
    VALUES (1000 + i, v_fecha, v_subtotal, v_metodo, 4);

    INSERT INTO `detalle_venta` (`id_detalle`, `id_venta`, `id_producto`, `cantidad`, `precio_unitario`, `subtotal`)
    VALUES (1000 + i, 1000 + i, v_prod_id, v_cant, v_precio, v_subtotal);

    SET i = i + 1;
  END WHILE;
END $$

DELIMITER ;

-- 3. Ejecutar el procedimiento para generar los datos
CALL PoblarDatosERP();

-- 4. Eliminar el procedimiento temporal
DROP PROCEDURE PoblarDatosERP;

SET FOREIGN_KEY_CHECKS = 1;

-- 5. Consulta de verificación inmediata de los 1,500 por tabla
SELECT 'compras_materia_prima' AS tabla, COUNT(*) AS total FROM compras_materia_prima WHERE id_usuario = 4
UNION ALL SELECT 'desperdicios (mermas)', COUNT(*) FROM desperdicios WHERE id_usuario = 4
UNION ALL SELECT 'gastos_operativos', COUNT(*) FROM gastos_operativos WHERE id_usuario = 4
UNION ALL SELECT 'pagos_empleados (nómina)', COUNT(*) FROM pagos_empleados WHERE id_usuario = 4
UNION ALL SELECT 'ventas', COUNT(*) FROM ventas WHERE id_usuario = 4
UNION ALL SELECT 'detalle_venta', COUNT(*) FROM detalle_venta dv JOIN ventas v ON v.id_venta = dv.id_venta WHERE v.id_usuario = 4;
