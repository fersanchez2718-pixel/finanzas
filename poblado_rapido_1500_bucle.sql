-- ======================================================================
-- GENERADOR COMPACTO DE 1,500 REGISTROS EN TODAS LAS TABLAS DEL ERP
-- Menos de 160 líneas de código - Bucle incremental WHILE en HeidiSQL
-- 15,000 registros en total (1,500 en CADA UNA de las 10 tablas del sistema)
-- ======================================================================

USE `railway`; -- Si estás en tu base de datos local de AppServ cambia a: USE `finanzas_bd`;

SET FOREIGN_KEY_CHECKS = 0;

DROP PROCEDURE IF EXISTS PoblarTodasLasTablasERP;

DELIMITER $$

CREATE PROCEDURE PoblarTodasLasTablasERP()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE v_fecha DATE;
  DECLARE v_metodo VARCHAR(30);
  DECLARE v_prod_id INT;
  DECLARE v_cant INT;
  DECLARE v_precio DECIMAL(10,2);
  DECLARE v_subtotal DECIMAL(10,2);

  -- 1. Limpieza de registros de prueba anteriores (IDs >= 100) para dejar exactamente 1,500 limpios
  DELETE FROM `detalle_venta` WHERE `id_detalle` >= 100;
  DELETE FROM `ventas` WHERE `id_venta` >= 100;
  DELETE FROM `pagos_empleados` WHERE `id_pago` >= 100;
  DELETE FROM `gastos_operativos` WHERE `id_gasto` >= 100;
  DELETE FROM `desperdicios` WHERE `id_desperdicio` >= 100;
  DELETE FROM `compras_materia_prima` WHERE `id_compra` >= 100;
  DELETE FROM `empleados` WHERE `id_empleado` >= 100;
  DELETE FROM `proveedores` WHERE `id_proveedor` >= 100;
  DELETE FROM `productos` WHERE `id_producto` >= 100;
  DELETE FROM `materia_prima` WHERE `id_materia_prima` >= 100;

  -- 2. Bucle incremental: 1,500 filas en CADA UNA de las 10 tablas
  WHILE i <= 1500 DO
    -- Distribución de fechas entre 2025-01-01 y 2026-11-28
    SET v_fecha = DATE_ADD('2025-01-01', INTERVAL FLOOR((i - 1) * 700 / 1500) DAY);
    SET v_metodo = ELT(1 + (i % 4), 'Efectivo', 'Tarjeta de Débito', 'Tarjeta de Crédito', 'Transferencia');

    -- TABLA 1: Materia Prima / Insumos (1,500)
    INSERT INTO `materia_prima` (`id_materia_prima`, `nombre`, `unidad_medida`, `cantidad_disponible`, `costo_unitario`, `estado`, `id_usuario`)
    VALUES (
      1000 + i,
      CONCAT(ELT(1 + (i % 10), 'Carne de Res Premium', 'Pechuga Pollo', 'Pan Brioche', 'Queso Cheddar', 'Papas Corte Recto', 'Aceite Vegetal', 'Tocino Ahumado', 'Tomate Saladet', 'Lechuga Orejona', 'Cebolla Morada'), ' Lote-', 1000 + i),
      ELT(1 + (i % 4), 'Kg', 'Piezas', 'Litros', 'Cajas'),
      10.00 + (i % 100),
      15.00 + ((i % 50) * 4.5),
      'Disponible',
      4
    );

    -- TABLA 2: Menú de Platillos y Productos (1,500)
    INSERT INTO `productos` (`id_producto`, `nombre_producto`, `descripcion`, `precio`, `estado`, `id_usuario`)
    VALUES (
      1000 + i,
      CONCAT(ELT(1 + (i % 8), 'Hamburguesa Especial', 'Smash Burger Doble', 'Boneless BBQ Crujientes', 'Papas Supremas', 'Refresco de Temporada', 'Malteada Artesanal', 'Hot Dog Gourmet', 'Aros de Cebolla'), ' #', 1000 + i),
      'Platillo artesanal elaborado al momento con ingredientes de calidad.',
      45.00 + ((i % 30) * 5.00),
      'Disponible',
      4
    );

    -- TABLA 3: Directorio de Proveedores (1,500)
    INSERT INTO `proveedores` (`id_proveedor`, `nombre_comercial`, `razon_social`, `contacto_nombre`, `telefono`, `email`, `direccion`, `categoria_suministro`, `dias_entrega`, `estado`, `notas`, `id_usuario`)
    VALUES (
      1000 + i,
      CONCAT('Distribuidora ', ELT(1 + (i % 6), 'Cárnica del Norte', 'Lácteos del Valle', 'Panificadora Central', 'Agrícola San José', 'Empaques Modernos', 'Bebidas Nacionales'), ' #', 1000 + i),
      CONCAT('Comercializadora Alimentos S.A. de C.V. Sucursal ', 1000 + i),
      CONCAT('Agente Comercial ', 1000 + i),
      CONCAT('55-', LPAD(1000 + i, 8, '0')),
      CONCAT('contacto', 1000 + i, '@proveedor.com'),
      CONCAT('Av. Industrial #', 100 + (i % 500), ', Parque Logístico'),
      ELT(1 + (i % 6), 'Carnes y Aves', 'Lácteos', 'Panadería', 'Frutas y Verduras', 'Empaques', 'Bebidas'),
      ELT(1 + (i % 3), 'Lunes y Jueves', 'Martes y Viernes', 'Diario'),
      'Activo',
      'Proveedor verificado para suministro continuo.',
      4
    );

    -- TABLA 4: Colaboradores / Empleados (1,500)
    INSERT INTO `empleados` (`id_empleado`, `nombre`, `puesto`, `telefono`, `sueldo_diario`, `fecha_ingreso`, `estado`, `experiencia_laboral`, `id_usuario`)
    VALUES (
      1000 + i,
      CONCAT(ELT(1 + (i % 10), 'Carlos', 'Brenda', 'Javier', 'Sofía', 'Mateo', 'Valeria', 'Diego', 'Camila', 'Alejandro', 'Fernanda'), ' ', ELT(1 + (i % 10), 'Mendoza', 'Morales', 'Ortiz', 'Ramírez', 'Flores', 'García', 'López', 'Castillo', 'Torres', 'Vargas'), ' #', 1000 + i),
      ELT(1 + (i % 5), 'Cocinero Principal', 'Cajera', 'Parrillero Especialista', 'Mesero de Sala', 'Ayudante de Cocina'),
      CONCAT('55-', LPAD(2000 + i, 8, '0')),
      300.00 + ((i % 6) * 50.00),
      v_fecha,
      'Activo',
      'Personal capacitado con experiencia en área gastronómica.',
      4
    );

    -- TABLA 5: Compras de Materia Prima (1,500)
    INSERT INTO `compras_materia_prima` (`id_compra`, `id_materia_prima`, `fecha_compra`, `cantidad`, `costo_total`, `id_usuario`)
    VALUES (1000 + i, 1000 + i, v_fecha, 10 + (i % 30), 200.00 + ((i % 50) * 45.00), 4);

    -- TABLA 6: Desperdicios / Mermas (1,500)
    INSERT INTO `desperdicios` (`id_desperdicio`, `id_materia_prima`, `fecha`, `cantidad_desperdiciada`, `porcentaje_desperdicio`, `motivo`, `id_usuario`)
    VALUES (
      1000 + i, 
      1000 + i, 
      v_fecha, 
      0.5 + ((i % 20) * 0.1), 
      2.0 + ((i % 15) * 0.3), 
      ELT(1 + (i % 5), 'Recorte de grasa y limpieza', 'Exceso de cocción', 'Verdura sobremadura', 'Pan aplastado', 'Lote caducado'),
      4
    );

    -- TABLA 7: Gastos Operativos (1,500)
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

    -- TABLA 8: Pagos Empleados / Nómina (1,500)
    INSERT INTO `pagos_empleados` (`id_pago`, `id_empleado`, `fecha_pago`, `periodo`, `dias_trabajados`, `sueldo_diario`, `total_pagado`, `metodo_pago`, `bonos`, `deducciones`, `notas`, `id_usuario`)
    VALUES (
      1000 + i,
      1000 + i,
      v_fecha,
      CONCAT('Quincena ', DATE_FORMAT(v_fecha, '%Y-%m')),
      15,
      350.00 + ((i % 5) * 50.00),
      5250.00 + ((i % 5) * 750.00),
      v_metodo,
      IF(i % 7 = 0, 300.00, 0.00),
      IF(i % 13 = 0, 150.00, 0.00),
      'Pago quincenal ordinario de nómina',
      4
    );

    -- TABLAS 9 y 10: Ventas y Detalle de Venta vinculados (1,500 en cada una)
    SET v_prod_id = 1000 + i;
    SET v_cant = 1 + (i % 5);
    SET v_precio = 45.00 + ((i % 30) * 5.00);
    SET v_subtotal = v_cant * v_precio;

    INSERT INTO `ventas` (`id_venta`, `fecha_venta`, `total`, `metodo_pago`, `id_usuario`)
    VALUES (1000 + i, v_fecha, v_subtotal, v_metodo, 4);

    INSERT INTO `detalle_venta` (`id_detalle`, `id_venta`, `id_producto`, `cantidad`, `precio_unitario`, `subtotal`)
    VALUES (1000 + i, 1000 + i, v_prod_id, v_cant, v_precio, v_subtotal);

    SET i = i + 1;
  END WHILE;
END $$

DELIMITER ;

-- 3. Ejecutar el procedimiento para generar los datos en todas las tablas
CALL PoblarTodasLasTablasERP();

-- 4. Eliminar el procedimiento temporal
DROP PROCEDURE PoblarTodasLasTablasERP;

SET FOREIGN_KEY_CHECKS = 1;

-- 5. Consulta de verificación inmediata: Comprobar las 10 tablas del ERP
SELECT '1. materia_prima' AS tabla, COUNT(*) AS total_registros FROM materia_prima WHERE id_usuario = 4
UNION ALL SELECT '2. productos (menú)', COUNT(*) FROM productos WHERE id_usuario = 4
UNION ALL SELECT '3. proveedores', COUNT(*) FROM proveedores WHERE id_usuario = 4
UNION ALL SELECT '4. empleados', COUNT(*) FROM empleados WHERE id_usuario = 4
UNION ALL SELECT '5. compras_materia_prima', COUNT(*) FROM compras_materia_prima WHERE id_usuario = 4
UNION ALL SELECT '6. desperdicios (mermas)', COUNT(*) FROM desperdicios WHERE id_usuario = 4
UNION ALL SELECT '7. gastos_operativos', COUNT(*) FROM gastos_operativos WHERE id_usuario = 4
UNION ALL SELECT '8. pagos_empleados (nómina)', COUNT(*) FROM pagos_empleados WHERE id_usuario = 4
UNION ALL SELECT '9. ventas', COUNT(*) FROM ventas WHERE id_usuario = 4
UNION ALL SELECT '10. detalle_venta', COUNT(*) FROM detalle_venta dv JOIN ventas v ON v.id_venta = dv.id_venta WHERE v.id_usuario = 4;
