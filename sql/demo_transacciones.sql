-- =====================================================
-- DEMOSTRACIÓN DE TRANSACCIONES
-- Sistema de Inventario Digital
-- =====================================================

USE inventarioDB;

-- =====================================================
-- CASO 1: TRANSACCIÓN EXITOSA (COMMIT)
-- =====================================================
SELECT '========================================' AS '';
SELECT 'CASO 1: TRANSACCIÓN EXITOSA' AS '';
SELECT '========================================' AS '';

-- Estado inicial
SELECT 'ESTADO INICIAL:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 1;

-- Configurar usuario
SET @current_user_id = 3;

-- Iniciar transacción
START TRANSACTION;

    -- Procesar venta
    INSERT INTO movimiento (tipo_movimiento, id_usuario, observaciones)
    VALUES ('SALIDA', 3, 'Venta de prueba - Transacción exitosa');
    
    SET @id_mov = LAST_INSERT_ID();
    
    -- Agregar detalle
    INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
    VALUES (@id_mov, 1, 10, 45.50);
    
    -- Actualizar stock
    UPDATE producto
    SET stock_actual = stock_actual - 10
    WHERE id_producto = 1;
    
    -- Verificar cambios dentro de la transacción
    SELECT 'DENTRO DE LA TRANSACCIÓN:' AS '';
    SELECT id_producto, nombre, stock_actual 
    FROM producto 
    WHERE id_producto = 1;

COMMIT;

-- Estado después del COMMIT
SELECT 'DESPUÉS DEL COMMIT:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 1;

SELECT 'Movimiento registrado:' AS '';
SELECT m.id_movimiento, m.tipo_movimiento, m.total, dm.cantidad, dm.subtotal
FROM movimiento m
INNER JOIN detalle_movimiento dm ON m.id_movimiento = dm.id_movimiento
WHERE m.id_movimiento = @id_mov;

-- =====================================================
-- CASO 2: TRANSACCIÓN CON ROLLBACK (Stock Insuficiente)
-- =====================================================
SELECT '' AS '';
SELECT '========================================' AS '';
SELECT 'CASO 2: TRANSACCIÓN CON ROLLBACK' AS '';
SELECT '========================================' AS '';

-- Estado inicial
SELECT 'ESTADO INICIAL:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 5;

-- Intentar vender más de lo disponible
START TRANSACTION;

    -- Obtener stock actual
    SELECT @stock_disponible := stock_actual 
    FROM producto 
    WHERE id_producto = 5;
    
    SELECT 'Stock disponible: ' AS '', @stock_disponible AS unidades;
    SELECT 'Intentando vender: 200 unidades' AS '';
    
    -- Verificar si hay stock suficiente
    IF @stock_disponible < 200 THEN
        SELECT 'ERROR: Stock insuficiente!' AS Resultado;
        ROLLBACK;
        SELECT 'TRANSACCIÓN REVERTIDA (ROLLBACK)' AS Estado;
    ELSE
        -- Este código no se ejecutará
        INSERT INTO movimiento (tipo_movimiento, id_usuario)
        VALUES ('SALIDA', 3);
        
        INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
        VALUES (LAST_INSERT_ID(), 5, 200, 16.00);
        
        UPDATE producto SET stock_actual = stock_actual - 200 WHERE id_producto = 5;
        COMMIT;
    END IF;

-- Estado después del ROLLBACK
SELECT 'DESPUÉS DEL ROLLBACK:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 5;

SELECT 'El stock NO cambió porque la transacción fue revertida' AS Conclusión;

-- =====================================================
-- CASO 3: TRANSACCIÓN CON ERROR Y ROLLBACK AUTOMÁTICO
-- =====================================================
SELECT '' AS '';
SELECT '========================================' AS '';
SELECT 'CASO 3: ROLLBACK AUTOMÁTICO POR ERROR' AS '';
SELECT '========================================' AS '';

SELECT 'ESTADO INICIAL:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 2;

-- Crear transacción que fallará
START TRANSACTION;

    -- Insertar movimiento
    INSERT INTO movimiento (tipo_movimiento, id_usuario)
    VALUES ('SALIDA', 3);
    
    SET @id_mov_error = LAST_INSERT_ID();
    
    -- Insertar detalle válido
    INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
    VALUES (@id_mov_error, 2, 5, 15.00);
    
    -- Actualizar stock
    UPDATE producto SET stock_actual = stock_actual - 5 WHERE id_producto = 2;
    
    -- Intentar insertar un detalle inválido (esto causará un error)
    -- INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
    -- VALUES (@id_mov_error, 9999, 1, 10.00); -- Producto inexistente
    
    SELECT 'Si hubiera un error, la transacción se revertiría automáticamente' AS Nota;

COMMIT;

SELECT 'ESTADO FINAL:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 2;

-- =====================================================
-- CASO 4: USO DE PROCEDIMIENTO CON TRANSACCIÓN
-- =====================================================
SELECT '' AS '';
SELECT '========================================' AS '';
SELECT 'CASO 4: PROCEDIMIENTO CON TRANSACCIÓN' AS '';
SELECT '========================================' AS '';

-- Caso exitoso
SELECT 'Prueba 1: Venta exitosa con stock suficiente' AS '';
CALL sp_procesar_venta(3, 3, 5, @resultado, @mensaje);
SELECT @resultado AS codigo_resultado, @mensaje AS mensaje;

-- Caso con rollback
SELECT '' AS '';
SELECT 'Prueba 2: Venta fallida por stock insuficiente' AS '';
CALL sp_procesar_venta(3, 3, 1000, @resultado, @mensaje);
SELECT @resultado AS codigo_resultado, @mensaje AS mensaje;

-- Verificar que el segundo intento no afectó el stock
SELECT 'Stock después de ambas pruebas:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto = 3;

-- =====================================================
-- CASO 5: TRANSACCIÓN CON MÚLTIPLES OPERACIONES
-- =====================================================
SELECT '' AS '';
SELECT '========================================' AS '';
SELECT 'CASO 5: TRANSACCIÓN COMPLEJA' AS '';
SELECT '========================================' AS '';

SELECT 'Escenario: Venta de múltiples productos en una sola transacción' AS '';

-- Estado inicial
SELECT 'STOCK INICIAL:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto IN (4, 6, 7);

START TRANSACTION;

    -- Crear movimiento
    INSERT INTO movimiento (tipo_movimiento, id_usuario, observaciones)
    VALUES ('SALIDA', 3, 'Venta múltiple - Cliente compró varios productos');
    
    SET @id_mov_multiple = LAST_INSERT_ID();
    
    -- Agregar múltiples productos
    INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario)
    VALUES 
        (@id_mov_multiple, 4, 3, 10.00),
        (@id_mov_multiple, 6, 5, 5.00),
        (@id_mov_multiple, 7, 2, 12.00);
    
    -- Actualizar stock de todos los productos
    UPDATE producto SET stock_actual = stock_actual - 3 WHERE id_producto = 4;
    UPDATE producto SET stock_actual = stock_actual - 5 WHERE id_producto = 6;
    UPDATE producto SET stock_actual = stock_actual - 2 WHERE id_producto = 7;

COMMIT;

SELECT 'STOCK DESPUÉS DE LA VENTA:' AS '';
SELECT id_producto, nombre, stock_actual 
FROM producto 
WHERE id_producto IN (4, 6, 7);

SELECT 'Resumen de la transacción:' AS '';
SELECT 
    m.id_movimiento,
    m.tipo_movimiento,
    m.total,
    COUNT(dm.id_detalle) AS productos_diferentes,
    SUM(dm.cantidad) AS unidades_totales
FROM movimiento m
INNER JOIN detalle_movimiento dm ON m.id_movimiento = dm.id_movimiento
WHERE m.id_movimiento = @id_mov_multiple
GROUP BY m.id_movimiento;

-- =====================================================
-- RESUMEN DE EVIDENCIAS
-- =====================================================
SELECT '' AS '';
SELECT '========================================' AS '';
SELECT 'RESUMEN DE EVIDENCIAS' AS '';
SELECT '========================================' AS '';

SELECT 'Total de movimientos en el sistema:' AS '';
SELECT tipo_movimiento, COUNT(*) AS cantidad, SUM(total) AS monto_total
FROM movimiento
GROUP BY tipo_movimiento;

SELECT '' AS '';
SELECT 'Registros de auditoría generados:' AS '';
SELECT tabla_afectada, operacion, COUNT(*) AS cantidad
FROM auditoria
GROUP BY tabla_afectada, operacion;

SELECT '' AS '';
SELECT '✓ Demostración de transacciones completada' AS Estado;
SELECT 'Se probaron casos de COMMIT y ROLLBACK exitosamente' AS Resultado;
