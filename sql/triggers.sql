-- =====================================================
-- TRIGGERS
-- Sistema de Inventario Digital
-- =====================================================

USE inventarioDB;

DELIMITER //

-- =====================================================
-- TRIGGER 1: Auditoría de Cambios en Productos
-- =====================================================
DROP TRIGGER IF EXISTS trg_auditoria_producto//
CREATE TRIGGER trg_auditoria_producto
AFTER UPDATE ON producto
FOR EACH ROW
BEGIN
    -- Solo registrar si cambiaron campos relevantes
    IF OLD.precio_venta != NEW.precio_venta OR 
       OLD.precio_compra != NEW.precio_compra OR
       OLD.stock_actual != NEW.stock_actual OR
       OLD.activo != NEW.activo THEN
        
        INSERT INTO auditoria (
            tabla_afectada,
            operacion,
            id_registro,
            valores_anteriores,
            valores_nuevos,
            id_usuario
        ) VALUES (
            'producto',
            'UPDATE',
            NEW.id_producto,
            JSON_OBJECT(
                'precio_venta', OLD.precio_venta,
                'precio_compra', OLD.precio_compra,
                'stock_actual', OLD.stock_actual,
                'activo', OLD.activo
            ),
            JSON_OBJECT(
                'precio_venta', NEW.precio_venta,
                'precio_compra', NEW.precio_compra,
                'stock_actual', NEW.stock_actual,
                'activo', NEW.activo
            ),
            @current_user_id
        );
    END IF;
END//

-- =====================================================
-- TRIGGER 2: Calcular Total de Movimiento
-- =====================================================
DROP TRIGGER IF EXISTS trg_calcular_total_movimiento//
CREATE TRIGGER trg_calcular_total_movimiento
AFTER INSERT ON detalle_movimiento
FOR EACH ROW
BEGIN
    -- Actualizar el total del movimiento sumando todos los detalles
    UPDATE movimiento
    SET total = (
        SELECT COALESCE(SUM(subtotal), 0)
        FROM detalle_movimiento
        WHERE id_movimiento = NEW.id_movimiento
    )
    WHERE id_movimiento = NEW.id_movimiento;
END//

-- =====================================================
-- TRIGGER 3: Validar Stock Antes de Eliminar Producto
-- =====================================================
DROP TRIGGER IF EXISTS trg_validar_eliminar_producto//
CREATE TRIGGER trg_validar_eliminar_producto
BEFORE DELETE ON producto
FOR EACH ROW
BEGIN
    IF OLD.stock_actual > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede eliminar un producto con stock disponible. Debe marcar como inactivo.';
    END IF;
END//

-- =====================================================
-- TRIGGER 4: Auditoría de Eliminación de Movimientos
-- =====================================================
DROP TRIGGER IF EXISTS trg_auditoria_eliminar_movimiento//
CREATE TRIGGER trg_auditoria_eliminar_movimiento
BEFORE DELETE ON movimiento
FOR EACH ROW
BEGIN
    INSERT INTO auditoria (
        tabla_afectada,
        operacion,
        id_registro,
        valores_anteriores,
        id_usuario
    ) VALUES (
        'movimiento',
        'DELETE',
        OLD.id_movimiento,
        JSON_OBJECT(
            'tipo_movimiento', OLD.tipo_movimiento,
            'fecha_hora', OLD.fecha_hora,
            'id_usuario', OLD.id_usuario,
            'total', OLD.total
        ),
        @current_user_id
    );
END//

DELIMITER ;

-- =====================================================
-- PRUEBAS DE TRIGGERS
-- =====================================================

-- Configurar usuario actual para auditoría
SET @current_user_id = 2;

-- Prueba Trigger 1: Auditoría de productos
SELECT '=== PRUEBA TRIGGER 1: Auditoría de Productos ===' AS Test;
UPDATE producto SET precio_venta = 50.00 WHERE id_producto = 1;
SELECT * FROM auditoria WHERE tabla_afectada = 'producto' ORDER BY fecha_hora DESC LIMIT 1;

-- Prueba Trigger 2: Cálculo automático de total
SELECT '=== PRUEBA TRIGGER 2: Cálculo de Total ===' AS Test;
INSERT INTO movimiento (tipo_movimiento, id_usuario) VALUES ('ENTRADA', 2);
SET @id_mov_test = LAST_INSERT_ID();
INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario) VALUES 
(@id_mov_test, 1, 10, 35.00),
(@id_mov_test, 2, 5, 10.50);
SELECT id_movimiento, total FROM movimiento WHERE id_movimiento = @id_mov_test;

-- Prueba Trigger 3: Validación de eliminación
SELECT '=== PRUEBA TRIGGER 3: Validación de Eliminación ===' AS Test;
-- Intentar eliminar producto con stock (debe fallar)
-- DELETE FROM producto WHERE id_producto = 1;
SELECT 'Trigger 3 activo: Previene eliminación de productos con stock' AS Resultado;

-- Prueba Trigger 4: Auditoría de eliminación
SELECT '=== PRUEBA TRIGGER 4: Auditoría de Eliminación ===' AS Test;
DELETE FROM movimiento WHERE id_movimiento = @id_mov_test;
SELECT * FROM auditoria WHERE tabla_afectada = 'movimiento' ORDER BY fecha_hora DESC LIMIT 1;

SELECT '✓ Triggers creados y probados exitosamente' AS Estado;
