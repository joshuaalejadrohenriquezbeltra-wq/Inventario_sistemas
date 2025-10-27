// =====================================================
// CREACIÓN DE COLECCIONES MONGODB
// Sistema de Inventario Digital
// =====================================================

// Conectar a la base de datos
use inventarioDB;

print("=== Creando Base de Datos y Colecciones ===");

// =====================================================
// USUARIOS Y ROLES
// =====================================================

// Crear usuario administrador
db.createUser({
  user: "admin_inventario",
  pwd: "Admin123!",
  roles: [
    { role: "readWrite", db: "inventarioDB" },
    { role: "dbAdmin", db: "inventarioDB" }
  ]
});

print("✓ Usuario admin_inventario creado");

// Crear usuario de solo lectura para reportes
db.createUser({
  user: "lector_reportes",
  pwd: "Reportes123!",
  roles: [
    { role: "read", db: "inventarioDB" }
  ]
});

print("✓ Usuario lector_reportes creado");

// =====================================================
// COLECCIÓN 1: inventario_productos
// =====================================================

db.createCollection("inventario_productos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["codigo_barras", "nombre", "categoria", "precio_venta", "precio_compra", "stock_actual", "stock_minimo", "unidad_medida", "activo"],
      properties: {
        codigo_barras: {
          bsonType: "string",
          description: "Código de barras único del producto - requerido"
        },
        nombre: {
          bsonType: "string",
          minLength: 3,
          maxLength: 200,
          description: "Nombre del producto entre 3 y 200 caracteres"
        },
        descripcion: {
          bsonType: "string",
          description: "Descripción detallada del producto"
        },
        categoria: {
          enum: ["Abarrotes", "Bebidas", "Limpieza", "Papelería", "Ferretería", "Alimentos", "Cuidado Personal", "Otros"],
          description: "Categoría del producto - debe ser una de las enumeradas"
        },
        precio_venta: {
          bsonType: "double",
          minimum: 0.01,
          description: "Precio de venta debe ser mayor a 0"
        },
        precio_compra: {
          bsonType: "double",
          minimum: 0.01,
          description: "Precio de compra debe ser mayor a 0"
        },
        stock_actual: {
          bsonType: "int",
          minimum: 0,
          description: "Stock actual no puede ser negativo"
        },
        stock_minimo: {
          bsonType: "int",
          minimum: 0,
          description: "Stock mínimo no puede ser negativo"
        },
        unidad_medida: {
          bsonType: "string",
          enum: ["pieza", "paquete", "caja", "kg", "litro", "galón", "metro"],
          description: "Unidad de medida del producto"
        },
        fecha_vencimiento: {
          bsonType: ["date", "null"],
          description: "Fecha de vencimiento (opcional)"
        },
        proveedor_principal: {
          bsonType: "object",
          properties: {
            id: { bsonType: "int" },
            nombre: { bsonType: "string" },
            telefono: { bsonType: "string" }
          }
        },
        ultimos_movimientos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["tipo", "cantidad", "fecha"],
            properties: {
              tipo: { enum: ["entrada", "salida", "ajuste"] },
              cantidad: { bsonType: "int" },
              fecha: { bsonType: "date" },
              usuario: { bsonType: "string" }
            }
          }
        },
        activo: {
          bsonType: "bool",
          description: "Indica si el producto está activo"
        },
        fecha_actualizacion: {
          bsonType: "date",
          description: "Fecha de última actualización"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

print("✓ Colección inventario_productos creada con validador");

// Crear índices para inventario_productos
db.inventario_productos.createIndex(
  { codigo_barras: 1 },
  { unique: true, name: "idx_codigo_barras_unique" }
);

db.inventario_productos.createIndex(
  { categoria: 1, stock_actual: 1 },
  { name: "idx_categoria_stock" }
);

db.inventario_productos.createIndex(
  { stock_actual: 1 },
  { name: "idx_stock_actual" }
);

db.inventario_productos.createIndex(
  { "proveedor_principal.id": 1 },
  { name: "idx_proveedor" }
);

print("✓ Índices creados para inventario_productos");

// =====================================================
// COLECCIÓN 2: transacciones
// =====================================================

db.createCollection("transacciones", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["tipo_transaccion", "fecha_hora", "usuario", "items", "total", "estado"],
      properties: {
        tipo_transaccion: {
          enum: ["venta", "compra", "ajuste"],
          description: "Tipo de transacción"
        },
        fecha_hora: {
          bsonType: "date",
          description: "Fecha y hora de la transacción"
        },
        usuario: {
          bsonType: "object",
          required: ["id", "username", "nombre", "rol"],
          properties: {
            id: { 
              bsonType: "int",
              description: "ID del usuario en sistema SQL"
            },
            username: { 
              bsonType: "string",
              description: "Nombre de usuario"
            },
            nombre: { 
              bsonType: "string",
              description: "Nombre completo"
            },
            rol: { 
              enum: ["administrador", "gerente", "vendedor", "almacenista"],
              description: "Rol del usuario"
            }
          }
        },
        items: {
          bsonType: "array",
          minItems: 1,
          items: {
            bsonType: "object",
            required: ["producto_id", "codigo_barras", "nombre", "cantidad", "precio_unitario", "subtotal"],
            properties: {
              producto_id: { bsonType: "int" },
              codigo_barras: { bsonType: "string" },
              nombre: { bsonType: "string" },
              categoria: { bsonType: "string" },
              cantidad: { 
                bsonType: "int",
                minimum: 1
              },
              precio_unitario: { 
                bsonType: "double",
                minimum: 0.01
              },
              subtotal: { 
                bsonType: "double",
                minimum: 0.01
              }
            }
          }
        },
        total: {
          bsonType: "double",
          minimum: 0.01,
          description: "Total de la transacción"
        },
        metodo_pago: {
          enum: ["efectivo", "tarjeta", "transferencia", "credito"],
          description: "Método de pago utilizado"
        },
        estado: {
          enum: ["pendiente", "completada", "cancelada"],
          description: "Estado de la transacción"
        },
        observaciones: {
          bsonType: "string",
          description: "Observaciones adicionales"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

print("✓ Colección transacciones creada con validador");

// Crear índices para transacciones
db.transacciones.createIndex(
  { fecha_hora: -1 },
  { name: "idx_fecha_hora_desc" }
);

db.transacciones.createIndex(
  { "usuario.id": 1, fecha_hora: -1 },
  { name: "idx_usuario_fecha" }
);

db.transacciones.createIndex(
  { "items.producto_id": 1 },
  { name: "idx_items_producto" }
);

db.transacciones.createIndex(
  { estado: 1, fecha_hora: -1 },
  { name: "idx_estado_fecha" }
);

db.transacciones.createIndex(
  { tipo_transaccion: 1, fecha_hora: -1 },
  { name: "idx_tipo_fecha" }
);

print("✓ Índices creados para transacciones");

// =====================================================
// COLECCIÓN 3: reportes_diarios
// =====================================================

db.createCollection("reportes_diarios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["fecha", "resumen_ventas", "fecha_generacion"],
      properties: {
        fecha: {
          bsonType: "date",
          description: "Fecha del reporte"
        },
        resumen_ventas: {
          bsonType: "object",
          required: ["total_transacciones", "monto_total", "ticket_promedio"],
          properties: {
            total_transacciones: {
              bsonType: "int",
              minimum: 0
            },
            monto_total: {
              bsonType: "double",
              minimum: 0
            },
            ticket_promedio: {
              bsonType: "double",
              minimum: 0
            },
            productos_vendidos: {
              bsonType: "int",
              minimum: 0
            }
          }
        },
        productos_mas_vendidos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["producto_id", "nombre", "unidades_vendidas", "ingreso_generado"],
            properties: {
              producto_id: { bsonType: "int" },
              nombre: { bsonType: "string" },
              categoria: { bsonType: "string" },
              unidades_vendidas: { bsonType: "int" },
              ingreso_generado: { bsonType: "double" }
            }
          }
        },
        alertas_stock_bajo: {
          bsonType: "array",
          items: {
            bsonType: "object",
            properties: {
              producto_id: { bsonType: "int" },
              nombre: { bsonType: "string" },
              stock_actual: { bsonType: "int" },
              stock_minimo: { bsonType: "int" }
            }
          }
        },
        categoria_mas_vendida: {
          bsonType: "string"
        },
        generado_por: {
          bsonType: "string",
          description: "Usuario o sistema que generó el reporte"
        },
        fecha_generacion: {
          bsonType: "date",
          description: "Fecha y hora de generación del reporte"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

print("✓ Colección reportes_diarios creada con validador");

// Crear índices para reportes_diarios
db.reportes_diarios.createIndex(
  { fecha: -1 },
  { unique: true, name: "idx_fecha_unique" }
);

db.reportes_diarios.createIndex(
  { "resumen_ventas.monto_total": -1 },
  { name: "idx_monto_total" }
);

print("✓ Índices creados para reportes_diarios");

// =====================================================
// VERIFICACIÓN
// =====================================================

print("\n=== Verificación de Colecciones ===");
db.getCollectionNames().forEach(function(collection) {
  print("✓ " + collection);
});

print("\n=== Verificación de Validadores ===");
print("Validador de inventario_productos:");
printjson(db.getCollectionInfos({name: "inventario_productos"})[0].options.validator);

print("\n=== CONFIGURACIÓN COMPLETADA ===");
print("Base de datos: inventarioDB");
print("Colecciones creadas: 3");
print("Índices totales: 14");
print("Usuarios creados: 2");
