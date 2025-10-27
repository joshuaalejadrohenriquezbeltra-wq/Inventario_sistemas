-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS
-- Sistema de Inventario Digital
-- =====================================================

USE inventarioDB;

DELIMITER //

-- =====================================================
-- SP 1: Registrar Entrada de Mercancía
-- =====================================================
DROP PROCEDURE IF EXISTS sp_registrar_entrada//
CREATE PROCEDURE sp_registrar_entrada(
    IN p_id_usuario INT,
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_precio_compra DECIMAL(10,2),
    OUT p_resultado INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_stock_actual INT;
    DECLARE v_id_movimiento INT;
    
    -- Manejo de errores
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error: No se pudo registrar la entrada';
    END;
    
    START TRANSACTION;
    
    -- Verificar que el producto existe
    SELECT stock_actual INTO v_stock_actual
    FROM producto 
    WHERE id_producto = p_id_producto;
    
    IF v_stock_actual IS NULL THEN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error: Producto no existe';
    ELSE
        -- Crear movimiento de entrada
        INSERT INTO movimiento (tipo_movimiento, id_usuario, observaciones)
        VALUES ('ENTRADA', p_id_usuario, CONCAT('Entrada producto ID:', p_id_producto));
        
        SET v_id_movimiento = LAST_INSERT_ID();
        
        -- Crear detalle del movimiento
        INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
        VALUES (v_id_movimiento, p_id_producto, p_cantidad, p_precio_compra);
        
        -- Actualizar stock y precio de compra
        UPDATE producto
        SET stock_actual = stock_actual + p_cantidad,
            precio_compra = p_precio_compra
        WHERE id_producto = p_id_producto;
        
        COMMIT;
        SET p_resultado = 1;
        SET p_mensaje = CONCAT('Entrada registrada exitosamente. ID Movimiento: ', v_id_movimiento);
    END IF;
END//

-- =====================================================
-- SP 2: Procesar Venta
-- =====================================================
DROP PROCEDURE IF EXISTS sp_procesar_venta//
CREATE PROCEDURE sp_procesar_venta(
    IN p_id_usuario INT,
    IN p_id_producto INT,
    IN p_cantidad INT,
    OUT p_resultado INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_stock_actual INT;
    DECLARE v_precio_venta DECIMAL(10,2);
    DECLARE v_id_movimiento INT;
    
    -- Manejo de errores
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error en la transacción de venta';
    END;
    
    START TRANSACTION;
    
    -- Verificar stock disponible con bloqueo
    SELECT stock_actual, precio_venta 
    INTO v_stock_actual, v_precio_venta
    FROM producto 
    WHERE id_producto = p_id_producto 
    FOR UPDATE;
    
    IF v_stock_actual IS NULL THEN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error: Producto no existe';
    ELSEIF v_stock_actual < p_cantidad THEN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = CONCAT('Stock insuficiente. Disponible: ', v_stock_actual, ' unidades');
    ELSE
        -- Crear movimiento de salida
        INSERT INTO movimiento (tipo_movimiento, id_usuario, total)
        VALUES ('SALIDA', p_id_usuario, v_precio_venta * p_cantidad);
        
        SET v_id_movimiento = LAST_INSERT_ID();
        
        -- Crear detalle del movimiento
        INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
        VALUES (v_id_movimiento, p_id_producto, p_cantidad, v_precio_venta);
        
        -- Reducir stock
        UPDATE producto
        SET stock_actual = stock_actual - p_cantidad
        WHERE id_producto = p_id_producto;
        
        COMMIT;
        SET p_resultado = 1;
        SET p_mensaje = CONCAT('Venta procesada exitosamente. ID Movimiento: ', v_id_movimiento, ', Total: $', v_precio_venta * p_cantidad);
    END IF;
END//

-- =====================================================
-- SP 3: Generar Alerta de Stock Bajo
-- =====================================================
DROP PROCEDURE IF EXISTS sp_generar_alerta_stock//
CREATE PROCEDURE sp_generar_alerta_stock()
BEGIN
    SELECT 
        p.id_producto,
        p.codigo_barras,
        p.nombre,
        p.categoria,
        p.stock_actual,
        p.stock_minimo,
        p.precio_compra,
        (p.stock_minimo - p.stock_actual) AS unidades_faltantes,
        ((p.stock_minimo - p.stock_actual) * p.precio_compra) AS valor_reposicion,
        pr.nombre AS proveedor_principal,
        pr.telefono AS telefono_proveedor,
        CASE 
            WHEN p.stock_actual = 0 THEN 'AGOTADO'
            WHEN p.stock_actual <= (p.stock_minimo * 0.5) THEN 'CRÍTICO'
            ELSE 'BAJO'
        END AS nivel_criticidad
    FROM producto p
    LEFT JOIN producto_proveedor pp ON p.id_producto = pp.id_producto AND pp.es_principal = TRUE
    LEFT JOIN proveedor pr ON pp.id_proveedor = pr.id_proveedor
    WHERE p.stock_actual <= p.stock_minimo
        AND p.activo = TRUE
    ORDER BY 
        CASE 
            WHEN p.stock_actual = 0 THEN 1
            WHEN p.stock_actual <= (p.stock_minimo * 0.5) THEN 2
            ELSE 3
        END,
        p.stock_actual ASC;
END//

-- =====================================================
-- SP 4: Reporte de Ventas por Período
-- =====================================================
DROP PROCEDURE IF EXISTS sp_reporte_ventas_periodo//
CREATE PROCEDURE sp_reporte_ventas_periodo(
    IN p_fecha_inicio DATE,
    IN p_fecha_fin DATE
)
BEGIN
    SELECT 
        p.nombre AS producto,
        p.categoria,
        SUM(dm.cantidad) AS unidades_vendidas,
        SUM(dm.subtotal) AS ingreso_total,
        AVG(dm.precio_unitario) AS precio_promedio,
        COUNT(DISTINCT m.id_movimiento) AS num_transacciones
    FROM detalle_movimiento dm
    INNER JOIN movimiento m ON dm.id_movimiento = m.id_movimiento
    INNER JOIN producto p ON dm.id_producto = p.id_producto
    WHERE m.tipo_movimiento = 'SALIDA'
        AND DATE(m.fecha_hora) BETWEEN p_fecha_inicio AND p_fecha_fin
    GROUP BY p.id_producto, p.nombre, p.categoria
    ORDER BY ingreso_total DESC;
END//

-- =====================================================
-- SP 5: Ajuste de Inventario
-- =====================================================
DROP PROCEDURE IF EXISTS sp_ajuste_inventario//
CREATE PROCEDURE sp_ajuste_inventario(
    IN p_id_usuario INT,
    IN p_id_producto INT,
    IN p_cantidad_ajuste INT,
    IN p_motivo VARCHAR(255),
    OUT p_resultado INT,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_stock_actual INT;
    DECLARE v_id_movimiento INT;
    
    -- Manejo de errores
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error al realizar ajuste de inventario';
    END;
    
    START TRANSACTION;
    
    -- Verificar producto
    SELECT stock_actual INTO v_stock_actual
    FROM producto WHERE id_producto = p_id_producto FOR UPDATE;
    
    IF v_stock_actual IS NULL THEN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error: Producto no existe';
    ELSEIF (v_stock_actual + p_cantidad_ajuste) < 0 THEN
        ROLLBACK;
        SET p_resultado = 0;
        SET p_mensaje = 'Error: El ajuste resultaría en stock negativo';
    ELSE
        -- Crear movimiento de ajuste
        INSERT INTO movimiento (tipo_movimiento, id_usuario, observaciones)
        VALUES ('AJUSTE', p_id_usuario, p_motivo);
        
        SET v_id_movimiento = LAST_INSERT_ID();
        
        -- Crear detalle (usando precio actual del producto)
        INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
        SELECT v_id_movimiento, p_id_producto, ABS(p_cantidad_ajuste), precio_compra
        FROM producto WHERE id_producto = p_id_producto;
        
        -- Ajustar stock
        UPDATE producto
        SET stock_actual = stock_actual + p_cantidad_ajuste
        WHERE id_producto = p_id_producto;
        
        COMMIT;
        SET p_resultado = 1;
        SET p_mensaje = CONCAT('Ajuste realizado. ID Movimiento: ', v_id_movimiento, ', Nuevo stock: ', v_stock_actual + p_cantidad_ajuste);
    END IF;
END//

DELIMITER ;

-- =====================================================
-- PRUEBAS DE LOS PROCEDIMIENTOS
-- =====================================================

-- Prueba SP1: Registrar entrada
CALL sp_registrar_entrada(4, 1, 30, 35.00, @res, @msg);
SELECT @res AS resultado, @msg AS mensaje;

-- Prueba SP2: Procesar venta exitosa
CALL sp_procesar_venta(3, 2, 5, @res, @msg);
SELECT @res AS resultado, @msg AS mensaje;

-- Prueba SP2: Procesar venta con stock insuficiente
CALL sp_procesar_venta(3, 2, 1000, @res, @msg);
SELECT @res AS resultado, @msg AS mensaje;

-- Prueba SP3: Generar alerta de stock
CALL sp_generar_alerta_stock();

-- Prueba SP4: Reporte de ventas
CALL sp_reporte_ventas_periodo('2025-01-01', '2025-12-31');

-- Prueba SP5: Ajuste de inventario
CALL sp_ajuste_inventario(2, 1, -10, 'Producto dañado por humedad', @res, @msg);
SELECT @res AS resultado, @msg AS mensaje;

SELECT '✓ Procedimientos almacenados creados y probados exitosamente' AS Estado;
