-- =====================================================
-- SISTEMA DE INVENTARIO DIGITAL
-- Script de Creación de Base de Datos y Esquema
-- =====================================================

-- Crear base de datos
DROP DATABASE IF EXISTS inventarioDB;
CREATE DATABASE inventarioDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE inventarioDB;

-- =====================================================
-- TABLAS PRINCIPALES
-- =====================================================

-- Tabla de Usuarios
CREATE TABLE usuario (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    nombre_completo VARCHAR(200) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    rol ENUM('administrador', 'gerente', 'vendedor', 'almacenista') NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_usuario_username (username),
    INDEX idx_usuario_rol (rol)
) ENGINE=InnoDB;

-- Tabla de Proveedores
CREATE TABLE proveedor (
    id_proveedor INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(200) NOT NULL,
    contacto VARCHAR(200),
    telefono VARCHAR(20),
    email VARCHAR(100),
    direccion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_proveedor_nombre (nombre)
) ENGINE=InnoDB;

-- Tabla de Productos
CREATE TABLE producto (
    id_producto INT PRIMARY KEY AUTO_INCREMENT,
    codigo_barras VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT,
    categoria VARCHAR(100) NOT NULL,
    precio_venta DECIMAL(10,2) NOT NULL CHECK (precio_venta > 0),
    precio_compra DECIMAL(10,2) NOT NULL CHECK (precio_compra > 0),
    stock_actual INT NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    stock_minimo INT NOT NULL DEFAULT 0 CHECK (stock_minimo >= 0),
    unidad_medida VARCHAR(20) NOT NULL,
    fecha_vencimiento DATE,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_producto_codigo (codigo_barras),
    INDEX idx_producto_categoria (categoria),
    INDEX idx_producto_stock (stock_actual)
) ENGINE=InnoDB;

-- Tabla de relación Producto-Proveedor (N:M)
CREATE TABLE producto_proveedor (
    id_producto INT NOT NULL,
    id_proveedor INT NOT NULL,
    precio_compra_proveedor DECIMAL(10,2),
    es_principal BOOLEAN DEFAULT FALSE,
    fecha_asociacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_producto, id_proveedor),
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Tabla de Movimientos
CREATE TABLE movimiento (
    id_movimiento INT PRIMARY KEY AUTO_INCREMENT,
    tipo_movimiento ENUM('ENTRADA', 'SALIDA', 'AJUSTE') NOT NULL,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_usuario INT NOT NULL,
    observaciones TEXT,
    total DECIMAL(10,2) DEFAULT 0.00,
    INDEX idx_movimiento_fecha (fecha_hora),
    INDEX idx_movimiento_tipo (tipo_movimiento),
    INDEX idx_movimiento_usuario (id_usuario),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- Tabla de Detalle de Movimientos
CREATE TABLE detalle_movimiento (
    id_detalle INT PRIMARY KEY AUTO_INCREMENT,
    id_movimiento INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    INDEX idx_detalle_movimiento (id_movimiento),
    INDEX idx_detalle_producto (id_producto),
    FOREIGN KEY (id_movimiento) REFERENCES movimiento(id_movimiento) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
) ENGINE=InnoDB;

-- Tabla de Auditoría
CREATE TABLE auditoria (
    id_auditoria INT PRIMARY KEY AUTO_INCREMENT,
    tabla_afectada VARCHAR(100) NOT NULL,
    operacion ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    id_registro INT NOT NULL,
    valores_anteriores JSON,
    valores_nuevos JSON,
    id_usuario INT,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_auditoria_tabla (tabla_afectada),
    INDEX idx_auditoria_fecha (fecha_hora),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
) ENGINE=InnoDB;

-- =====================================================
-- DATOS INICIALES
-- =====================================================

-- Insertar usuarios de prueba
INSERT INTO usuario (username, password_hash, nombre_completo, email, rol) VALUES
('admin', SHA2('admin123', 256), 'Administrador Sistema', 'admin@inventario.com', 'administrador'),
('jhenriquez', SHA2('pass123', 256), 'Joshua Henríquez', 'jhenriquez@empresa.com', 'gerente'),
('wmartinez', SHA2('pass123', 256), 'William Martínez', 'wmartinez@empresa.com', 'vendedor'),
('acruz', SHA2('pass123', 256), 'Aleyda Cruz', 'acruz@empresa.com', 'almacenista'),
('cblanco', SHA2('pass123', 256), 'Christian Blanco', 'cblanco@empresa.com', 'vendedor');

-- Insertar proveedores
INSERT INTO proveedor (nombre, contacto, telefono, email, direccion) VALUES
('Distribuidora Central', 'Juan Pérez', '2222-3333', 'ventas@distcentral.com', 'Col. Centro, San Salvador'),
('Abarrotes del Norte', 'María López', '2444-5555', 'info@abanotre.com', 'Santa Tecla'),
('Suministros Industriales', 'Carlos Gómez', '2666-7777', 'contacto@sumindustrial.com', 'San Miguel'),
('Importadora Global', 'Ana Martínez', '2888-9999', 'ventas@impglobal.com', 'Soyapango');

-- Insertar productos de ejemplo
INSERT INTO producto (codigo_barras, nombre, descripcion, categoria, precio_venta, precio_compra, stock_actual, stock_minimo, unidad_medida) VALUES
('7501234567890', 'Aceite de Cocina 1L', 'Aceite vegetal para cocinar', 'Abarrotes', 45.50, 35.00, 120, 20, 'pieza'),
('7501234567891', 'Arroz Blanco 1kg', 'Arroz de primera calidad', 'Abarrotes', 15.00, 10.50, 200, 30, 'pieza'),
('7501234567892', 'Frijoles Rojos 1kg', 'Frijoles rojos de primera', 'Abarrotes', 12.50, 8.00, 150, 25, 'pieza'),
('7501234567893', 'Azúcar Blanca 1kg', 'Azúcar refinada', 'Abarrotes', 10.00, 7.00, 180, 30, 'pieza'),
('7501234567894', 'Leche Entera 1L', 'Leche pasteurizada', 'Bebidas', 16.00, 12.00, 80, 15, 'pieza'),
('7501234567895', 'Agua Purificada 1 galón', 'Agua purificada en galón', 'Bebidas', 5.00, 3.00, 250, 40, 'pieza'),
('7501234567896', 'Refresco Cola 2L', 'Refresco de cola', 'Bebidas', 12.00, 8.50, 100, 20, 'pieza'),
('7501234567897', 'Detergente en Polvo 500g', 'Detergente para ropa', 'Limpieza', 25.00, 18.00, 60, 15, 'pieza'),
('7501234567898', 'Jabón de Tocador', 'Jabón antibacterial', 'Cuidado Personal', 8.00, 5.50, 90, 20, 'pieza'),
('7501234567899', 'Papel Higiénico 4 rollos', 'Papel suave doble hoja', 'Cuidado Personal', 18.00, 13.00, 75, 15, 'paquete');

-- Relacionar productos con proveedores
INSERT INTO producto_proveedor (id_producto, id_proveedor, precio_compra_proveedor, es_principal) VALUES
(1, 1, 35.00, TRUE),
(2, 1, 10.50, TRUE),
(3, 2, 8.00, TRUE),
(4, 2, 7.00, TRUE),
(5, 1, 12.00, TRUE),
(6, 3, 3.00, TRUE),
(7, 4, 8.50, TRUE),
(8, 3, 18.00, TRUE),
(9, 2, 5.50, TRUE),
(10, 3, 13.00, TRUE);

-- Insertar algunos movimientos de ejemplo
INSERT INTO movimiento (tipo_movimiento, id_usuario, observaciones) VALUES
('ENTRADA', 4, 'Compra inicial de inventario'),
('SALIDA', 3, 'Venta del día'),
('ENTRADA', 4, 'Reposición de stock'),
('SALIDA', 5, 'Venta matutina');

-- Insertar detalles de movimientos
INSERT INTO detalle_movimiento (id_movimiento, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 50, 35.00),
(1, 2, 100, 10.50),
(1, 5, 40, 12.00),
(2, 1, 5, 45.50),
(2, 2, 10, 15.00),
(3, 3, 50, 8.00),
(4, 5, 8, 16.00);

SELECT '✓ Base de datos creada y poblada exitosamente' AS Estado;
