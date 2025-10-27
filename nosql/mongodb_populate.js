// =====================================================
// POBLACIÓN DE DATOS MONGODB
// Sistema de Inventario Digital
// =====================================================

use inventarioDB;

print("=== Poblando Colecciones con Datos de Ejemplo ===");

// =====================================================
// COLECCIÓN: inventario_productos
// =====================================================

print("\n--- Insertando productos en inventario_productos ---");

db.inventario_productos.insertMany([
  {
    codigo_barras: "7501234567890",
    nombre: "Aceite de Cocina 1L",
    descripcion: "Aceite vegetal para cocinar de primera calidad",
    categoria: "Abarrotes",
    precio_venta: 45.50,
    precio_compra: 35.00,
    stock_actual: 120,
    stock_minimo: 20,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 1,
      nombre: "Distribuidora Central",
      telefono: "2222-3333"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 50,
        fecha: new Date("2025-10-20T14:30:00Z"),
        usuario: "jhenriquez"
      },
      {
        tipo: "salida",
        cantidad: 30,
        fecha: new Date("2025-10-22T10:15:00Z"),
        usuario: "acruz"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567891",
    nombre: "Arroz Blanco 1kg",
    descripcion: "Arroz de grano largo, primera calidad",
    categoria: "Abarrotes",
    precio_venta: 15.00,
    precio_compra: 10.50,
    stock_actual: 200,
    stock_minimo: 30,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 1,
      nombre: "Distribuidora Central",
      telefono: "2222-3333"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 100,
        fecha: new Date("2025-10-18T09:00:00Z"),
        usuario: "acruz"
      },
      {
        tipo: "salida",
        cantidad: 50,
        fecha: new Date("2025-10-21T16:45:00Z"),
        usuario: "wmartinez"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567892",
    nombre: "Frijoles Rojos 1kg",
    descripcion: "Frijoles rojos seleccionados",
    categoria: "Abarrotes",
    precio_venta: 12.50,
    precio_compra: 8.00,
    stock_actual: 150,
    stock_minimo: 25,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 2,
      nombre: "Abarrotes del Norte",
      telefono: "2444-5555"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 80,
        fecha: new Date("2025-10-19T11:20:00Z"),
        usuario: "acruz"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567893",
    nombre: "Azúcar Blanca 1kg",
    descripcion: "Azúcar refinada",
    categoria: "Abarrotes",
    precio_venta: 10.00,
    precio_compra: 7.00,
    stock_actual: 180,
    stock_minimo: 30,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 2,
      nombre: "Abarrotes del Norte",
      telefono: "2444-5555"
    },
    ultimos_movimientos: [],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567894",
    nombre: "Leche Entera 1L",
    descripcion: "Leche pasteurizada entera",
    categoria: "Bebidas",
    precio_venta: 16.00,
    precio_compra: 12.00,
    stock_actual: 80,
    stock_minimo: 15,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 1,
      nombre: "Distribuidora Central",
      telefono: "2222-3333"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 40,
        fecha: new Date("2025-10-23T08:00:00Z"),
        usuario: "acruz"
      },
      {
        tipo: "salida",
        cantidad: 20,
        fecha: new Date("2025-10-24T12:30:00Z"),
        usuario: "cblanco"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567895",
    nombre: "Agua Purificada 1 galón",
    descripcion: "Agua purificada en galón",
    categoria: "Bebidas",
    precio_venta: 5.00,
    precio_compra: 3.00,
    stock_actual: 250,
    stock_minimo: 40,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 3,
      nombre: "Suministros Industriales",
      telefono: "2666-7777"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 150,
        fecha: new Date("2025-10-20T13:00:00Z"),
        usuario: "acruz"
      },
      {
        tipo: "salida",
        cantidad: 80,
        fecha: new Date("2025-10-23T17:00:00Z"),
        usuario: "wmartinez"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567896",
    nombre: "Refresco Cola 2L",
    descripcion: "Refresco de cola carbonatado",
    categoria: "Bebidas",
    precio_venta: 12.00,
    precio_compra: 8.50,
    stock_actual: 100,
    stock_minimo: 20,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 4,
      nombre: "Importadora Global",
      telefono: "2888-9999"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 60,
        fecha: new Date("2025-10-21T10:00:00Z"),
        usuario: "acruz"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567897",
    nombre: "Detergente en Polvo 500g",
    descripcion: "Detergente para ropa con fragancia",
    categoria: "Limpieza",
    precio_venta: 25.00,
    precio_compra: 18.00,
    stock_actual: 8,
    stock_minimo: 15,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 3,
      nombre: "Suministros Industriales",
      telefono: "2666-7777"
    },
    ultimos_movimientos: [
      {
        tipo: "salida",
        cantidad: 10,
        fecha: new Date("2025-10-24T15:00:00Z"),
        usuario: "wmartinez"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567898",
    nombre: "Jabón de Tocador",
    descripcion: "Jabón antibacterial",
    categoria: "Cuidado Personal",
    precio_venta: 8.00,
    precio_compra: 5.50,
    stock_actual: 90,
    stock_minimo: 20,
    unidad_medida: "pieza",
    proveedor_principal: {
      id: 2,
      nombre: "Abarrotes del Norte",
      telefono: "2444-5555"
    },
    ultimos_movimientos: [],
    fecha_actualizacion: new Date(),
    activo: true
  },
  {
    codigo_barras: "7501234567899",
    nombre: "Papel Higiénico 4 rollos",
    descripcion: "Papel higiénico suave doble hoja",
    categoria: "Cuidado Personal",
    precio_venta: 18.00,
    precio_compra: 13.00,
    stock_actual: 75,
    stock_minimo: 15,
    unidad_medida: "paquete",
    proveedor_principal: {
      id: 3,
      nombre: "Suministros Industriales",
      telefono: "2666-7777"
    },
    ultimos_movimientos: [
      {
        tipo: "entrada",
        cantidad: 40,
        fecha: new Date("2025-10-22T14:00:00Z"),
        usuario: "acruz"
      }
    ],
    fecha_actualizacion: new Date(),
    activo: true
  }
]);

print("✓ " + db.inventario_productos.countDocuments() + " productos insertados");

// =====================================================
// COLECCIÓN: transacciones
// =====================================================

print("\n--- Insertando transacciones ---");

db.transacciones.insertMany([
  {
    tipo_transaccion: "venta",
    fecha_hora: new Date("2025-10-24T16:45:00Z"),
    usuario: {
      id: 3,
      username: "wmartinez",
      nombre: "William Martínez",
      rol: "vendedor"
    },
    items: [
      {
        producto_id: 1,
        codigo_barras: "7501234567890",
        nombre: "Aceite de Cocina 1L",
        categoria: "Abarrotes",
        cantidad: 2,
        precio_unitario: 45.50,
        subtotal: 91.00
      },
      {
        producto_id: 2,
        codigo_barras: "7501234567891",
        nombre: "Arroz Blanco 1kg",
        categoria: "Abarrotes",
        cantidad: 1,
        precio_unitario: 15.00,
        subtotal: 15.00
      }
    ],
    total: 106.00,
    metodo_pago: "efectivo",
    estado: "completada",
    observaciones: "Cliente pagó con $150, cambio: $44"
  },
  {
    tipo_transaccion: "venta",
    fecha_hora: new Date("2025-10-24T10:30:00Z"),
    usuario: {
      id: 5,
      username: "cblanco",
      nombre: "Christian Blanco",
      rol: "vendedor"
    },
    items: [
      {
        producto_id: 5,
        codigo_barras: "7501234567894",
        nombre: "Leche Entera 1L",
        categoria: "Bebidas",
        cantidad: 3,
        precio_unitario: 16.00,
        subtotal: 48.00
      },
      {
        producto_id: 6,
        codigo_barras: "7501234567895",
        nombre: "Agua Purificada 1 galón",
        categoria: "Bebidas",
        cantidad: 5,
        precio_unitario: 5.00,
        subtotal: 25.00
      },
      {
        producto_id: 9,
        codigo_barras: "7501234567898",
        nombre: "Jabón de Tocador",
        categoria: "Cuidado Personal",
        cantidad: 2,
        precio_unitario: 8.00,
        subtotal: 16.00
      }
    ],
    total: 89.00,
    metodo_pago: "tarjeta",
    estado: "completada",
    observaciones: ""
  },
  {
    tipo_transaccion: "venta",
    fecha_hora: new Date("2025-10-23T14:20:00Z"),
    usuario: {
      id: 3,
      username: "wmartinez",
      nombre: "William Martínez",
      rol: "vendedor"
    },
    items: [
      {
        producto_id: 3,
        codigo_barras: "7501234567892",
        nombre: "Frijoles Rojos 1kg",
        categoria: "Abarrotes",
        cantidad: 2,
        precio_unitario: 12.50,
        subtotal: 25.00
      },
      {
        producto_id: 4,
        codigo_barras: "7501234567893",
        nombre: "Azúcar Blanca 1kg",
        categoria: "Abarrotes",
        cantidad: 3,
        precio_unitario: 10.00,
        subtotal: 30.00
      },
      {
        producto_id: 7,
        codigo_barras: "7501234567896",
        nombre: "Refresco Cola 2L",
        categoria: "Bebidas",
        cantidad: 2,
        precio_unitario: 12.00,
        subtotal: 24.00
      }
    ],
    total: 79.00,
    metodo_pago: "efectivo",
    estado: "completada",
    observaciones: ""
  },
  {
    tipo_transaccion: "compra",
    fecha_hora: new Date("2025-10-23T08:00:00Z"),
    usuario: {
      id: 4,
      username: "acruz",
      nombre: "Aleyda Cruz",
      rol: "almacenista"
    },
    items: [
      {
        producto_id: 5,
        codigo_barras: "7501234567894",
        nombre: "Leche Entera 1L",
        categoria: "Bebidas",
        cantidad: 40,
        precio_unitario: 12.00,
        subtotal: 480.00
      }
    ],
    total: 480.00,
    metodo_pago: "transferencia",
    estado: "completada",
    observaciones: "Compra a proveedor Distribuidora Central"
  },
  {
    tipo_transaccion: "venta",
    fecha_hora: new Date("2025-10-22T11:15:00Z"),
    usuario: {
      id: 5,
      username: "cblanco",
      nombre: "Christian Blanco",
      rol: "vendedor"
    },
    items: [
      {
        producto_id: 8,
        codigo_barras: "7501234567897",
        nombre: "Detergente en Polvo 500g",
        categoria: "Limpieza",
        cantidad: 4,
        precio_unitario: 25.00,
        subtotal: 100.00
      },
      {
        producto_id: 10,
        codigo_barras: "7501234567899",
        nombre: "Papel Higiénico 4 rollos",
        categoria: "Cuidado Personal",
        cantidad: 3,
        precio_unitario: 18.00,
        subtotal: 54.00
      }
    ],
    total: 154.00,
    metodo_pago: "efectivo",
    estado: "completada",
    observaciones: ""
  }
]);

print("✓ " + db.transacciones.countDocuments() + " transacciones insertadas");

// =====================================================
// COLECCIÓN: reportes_diarios
// =====================================================

print("\n--- Insertando reportes diarios ---");

db.reportes_diarios.insertMany([
  {
    fecha: new Date("2025-10-24T00:00:00Z"),
    resumen_ventas: {
      total_transacciones: 2,
      monto_total: 195.00,
      ticket_promedio: 97.50,
      productos_vendidos: 13
    },
    productos_mas_vendidos: [
      {
        producto_id: 5,
        nombre: "Leche Entera 1L",
        categoria: "Bebidas",
        unidades_vendidas: 3,
        ingreso_generado: 48.00
      },
      {
        producto_id: 1,
        nombre: "Aceite de Cocina 1L",
        categoria: "Abarrotes",
        unidades_vendidas: 2,
        ingreso_generado: 91.00
      }
    ],
    alertas_stock_bajo: [
      {
        producto_id: 8,
        nombre: "Detergente en Polvo 500g",
        stock_actual: 8,
        stock_minimo: 15
      }
    ],
    categoria_mas_vendida: "Bebidas",
    generado_por: "sistema",
    fecha_generacion: new Date("2025-10-25T00:05:00Z")
  },
  {
    fecha: new Date("2025-10-23T00:00:00Z"),
    resumen_ventas: {
      total_transacciones: 2,
      monto_total: 559.00,
      ticket_promedio: 279.50,
      productos_vendidos: 47
    },
    productos_mas_vendidos: [
      {
        producto_id: 5,
        nombre: "Leche Entera 1L",
        categoria: "Bebidas",
        unidades_vendidas: 40,
        ingreso_generado: 480.00
      },
      {
        producto_id: 4,
        nombre: "Azúcar Blanca 1kg",
        categoria: "Abarrotes",
        unidades_vendidas: 3,
        ingreso_generado: 30.00
      }
    ],
    alertas_stock_bajo: [],
    categoria_mas_vendida: "Bebidas",
    generado_por: "sistema",
    fecha_generacion: new Date("2025-10-24T00:05:00Z")
  },
  {
    fecha: new Date("2025-10-22T00:00:00Z"),
    resumen_ventas: {
      total_transacciones: 1,
      monto_total: 154.00,
      ticket_promedio: 154.00,
      productos_vendidos: 7
    },
    productos_mas_vendidos: [
      {
        producto_id: 8,
        nombre: "Detergente en Polvo 500g",
        categoria: "Limpieza",
        unidades_vendidas: 4,
        ingreso_generado: 100.00
      },
      {
        producto_id: 10,
        nombre: "Papel Higiénico 4 rollos",
        categoria: "Cuidado Personal",
        unidades_vendidas: 3,
        ingreso_generado: 54.00
      }
    ],
    alertas_stock_bajo: [],
    categoria_mas_vendida: "Limpieza",
    generado_por: "sistema",
    fecha_generacion: new Date("2025-10-23T00:05:00Z")
  }
]);

print("✓ " + db.reportes_diarios.countDocuments() + " reportes insertados");

// =====================================================
// VERIFICACIÓN
// =====================================================

print("\n=== Verificación de Datos ===");

print("\nProductos en inventario:");
db.inventario_productos.aggregate([
  { $group: { _id: "$categoria", total: { $sum: 1 } } },
  { $sort: { total: -1 } }
]).forEach(function(doc) {
  print("  " + doc._id + ": " + doc.total + " productos");
});

print("\nTransacciones por tipo:");
db.transacciones.aggregate([
  { $group: { _id: "$tipo_transaccion", total: { $sum: 1 }, monto: { $sum: "$total" } } }
]).forEach(function(doc) {
  print("  " + doc._id + ": " + doc.total + " transacciones, Total: $" + doc.monto.toFixed(2));
});

print("\nReportes generados: " + db.reportes_diarios.countDocuments());

print("\n✓ Datos insertados correctamente en todas las colecciones");
