// =====================================================
// CONSULTAS MONGODB
// Sistema de Inventario Digital
// =====================================================

use inventarioDB;

print("=== CONSULTAS NOSQL - SISTEMA DE INVENTARIO ===\n");

// =====================================================
// CONSULTA 1: Dashboard de productos con alertas
// =====================================================

print("--- CONSULTA 1: Dashboard de Productos con Alertas ---");
print("Propósito: Identificar productos con stock bajo y calcular criticidad\n");

db.inventario_productos.aggregate([
  {
    $match: {
      $expr: { $lte: ["$stock_actual", "$stock_minimo"] },
      activo: true
    }
  },
  {
    $addFields: {
      criticidad: {
        $switch: {
          branches: [
            { case: { $eq: ["$stock_actual", 0] }, then: "AGOTADO" },
            { case: { $lte: ["$stock_actual", { $multiply: ["$stock_minimo", 0.5] }] }, then: "CRÍTICO" },
            { case: { $lte: ["$stock_actual", "$stock_minimo"] }, then: "BAJO" }
          ],
          default: "NORMAL"
        }
      },
      unidades_faltantes: {
        $subtract: ["$stock_minimo", "$stock_actual"]
      },
      valor_faltante: {
        $multiply: [
          { $subtract: ["$stock_minimo", "$stock_actual"] },
          "$precio_compra"
        ]
      }
    }
  },
  {
    $project: {
      codigo_barras: 1,
      nombre: 1,
      categoria: 1,
      stock_actual: 1,
      stock_minimo: 1,
      unidades_faltantes: 1,
      valor_faltante: { $round: ["$valor_faltante", 2] },
      proveedor_principal: 1,
      criticidad: 1
    }
  },
  { $sort: { stock_actual: 1 } }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

// =====================================================
// CONSULTA 2: Análisis de ventas por periodo
// =====================================================

print("--- CONSULTA 2: Análisis de Ventas por Período ---");
print("Propósito: Analizar ventas agrupadas por fecha y categoría\n");

db.transacciones.aggregate([
  {
    $match: {
      tipo_transaccion: "venta",
      fecha_hora: {
        $gte: new Date("2025-10-01T00:00:00Z"),
        $lt: new Date("2025-11-01T00:00:00Z")
      },
      estado: "completada"
    }
  },
  { $unwind: "$items" },
  {
    $group: {
      _id: {
        fecha: { $dateToString: { format: "%Y-%m-%d", date: "$fecha_hora" } },
        categoria: "$items.categoria"
      },
      total_ventas: { $sum: "$items.subtotal" },
      cantidad_transacciones: { $sum: 1 },
      unidades_vendidas: { $sum: "$items.cantidad" },
      ticket_promedio: { $avg: "$total" }
    }
  },
  {
    $project: {
      fecha: "$_id.fecha",
      categoria: "$_id.categoria",
      total_ventas: { $round: ["$total_ventas", 2] },
      cantidad_transacciones: 1,
      unidades_vendidas: 1,
      ticket_promedio: { $round: ["$ticket_promedio", 2] }
    }
  },
  {
    $sort: { "_id.fecha": 1, total_ventas: -1 }
  },
  {
    $group: {
      _id: "$_id.fecha",
      categorias: {
        $push: {
          categoria: "$_id.categoria",
          ventas: "$total_ventas",
          transacciones: "$cantidad_transacciones",
          unidades: "$unidades_vendidas"
        }
      },
      total_dia: { $sum: "$total_ventas" }
    }
  },
  {
    $project: {
      _id: 0,
      fecha: "$_id",
      categorias: 1,
      total_dia: { $round: ["$total_dia", 2] }
    }
  },
  { $sort: { fecha: -1 } }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

// =====================================================
// CONSULTA 3: Productos sin movimiento reciente
// =====================================================

print("--- CONSULTA 3: Productos sin Movimiento Reciente ---");
print("Propósito: Identificar productos con más de 30 días sin movimiento\n");

db.inventario_productos.aggregate([
  {
    $addFields: {
      ultimo_movimiento_fecha: {
        $max: "$ultimos_movimientos.fecha"
      }
    }
  },
  {
    $addFields: {
      dias_sin_movimiento: {
        $cond: {
          if: { $eq: ["$ultimo_movimiento_fecha", null] },
          then: 999,
          else: {
            $divide: [
              { $subtract: [new Date(), "$ultimo_movimiento_fecha"] },
              1000 * 60 * 60 * 24
            ]
          }
        }
      }
    }
  },
  {
    $match: {
      dias_sin_movimiento: { $gte: 30 },
      activo: true
    }
  },
  {
    $project: {
      codigo_barras: 1,
      nombre: 1,
      categoria: 1,
      stock_actual: 1,
      precio_venta: 1,
      precio_compra: 1,
      valor_inventario: { 
        $round: [{ $multiply: ["$stock_actual", "$precio_compra"] }, 2] 
      },
      ultimo_movimiento_fecha: 1,
      dias_sin_movimiento: { $round: ["$dias_sin_movimiento", 0] }
    }
  },
  { $sort: { dias_sin_movimiento: -1 } },
  { $limit: 20 }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

// =====================================================
// CONSULTAS ADICIONALES
// =====================================================

print("--- CONSULTA 4: Top 5 Productos Más Vendidos ---\n");

db.transacciones.aggregate([
  { $match: { tipo_transaccion: "venta", estado: "completada" } },
  { $unwind: "$items" },
  {
    $group: {
      _id: {
        producto_id: "$items.producto_id",
        nombre: "$items.nombre",
        categoria: "$items.categoria"
      },
      total_unidades: { $sum: "$items.cantidad" },
      total_ingresos: { $sum: "$items.subtotal" },
      num_transacciones: { $sum: 1 }
    }
  },
  {
    $project: {
      _id: 0,
      producto_id: "$_id.producto_id",
      nombre: "$_id.nombre",
      categoria: "$_id.categoria",
      total_unidades: 1,
      total_ingresos: { $round: ["$total_ingresos", 2] },
      num_transacciones: 1
    }
  },
  { $sort: { total_unidades: -1 } },
  { $limit: 5 }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

print("--- CONSULTA 5: Resumen de Ventas por Categoría ---\n");

db.transacciones.aggregate([
  { $match: { tipo_transaccion: "venta", estado: "completada" } },
  { $unwind: "$items" },
  {
    $group: {
      _id: "$items.categoria",
      total_ventas: { $sum: "$items.subtotal" },
      total_unidades: { $sum: "$items.cantidad" },
      productos_diferentes: { $addToSet: "$items.producto_id" }
    }
  },
  {
    $project: {
      _id: 0,
      categoria: "$_id",
      total_ventas: { $round: ["$total_ventas", 2] },
      total_unidades: 1,
      productos_diferentes: { $size: "$productos_diferentes" }
    }
  },
  { $sort: { total_ventas: -1 } }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

print("--- CONSULTA 6: Historial de Movimientos de un Producto ---\n");

db.inventario_productos.aggregate([
  { $match: { codigo_barras: "7501234567890" } },
  { $unwind: "$ultimos_movimientos" },
  {
    $project: {
      _id: 0,
      codigo_barras: 1,
      nombre: 1,
      movimiento: {
        tipo: "$ultimos_movimientos.tipo",
        cantidad: "$ultimos_movimientos.cantidad",
        fecha: "$ultimos_movimientos.fecha",
        usuario: "$ultimos_movimientos.usuario"
      }
    }
  },
  { $sort: { "movimiento.fecha": -1 } }
]).forEach(function(doc) {
  printjson(doc);
});

print("\n" + "=".repeat(60) + "\n");

// =====================================================
// ESTADÍSTICAS GENERALES
// =====================================================

print("--- ESTADÍSTICAS GENERALES DEL SISTEMA ---\n");

print("Total de productos activos:");
print(db.inventario_productos.countDocuments({ activo: true }));

print("\nTotal de transacciones completadas:");
print(db.transacciones.countDocuments({ estado: "completada" }));

print("\nValor total del inventario:");
db.inventario_productos.aggregate([
  { $match: { activo: true } },
  {
    $group: {
      _id: null,
      valor_total: { 
        $sum: { $multiply: ["$stock_actual", "$precio_compra"] } 
      }
    }
  },
  {
    $project: {
      _id: 0,
      valor_total: { $round: ["$valor_total", 2] }
    }
  }
]).forEach(function(doc) {
  print("$" + doc.valor_total);
});

print("\nIngresos totales por ventas:");
db.transacciones.aggregate([
  { $match: { tipo_transaccion: "venta", estado: "completada" } },
  {
    $group: {
      _id: null,
      ingresos_totales: { $sum: "$total" }
    }
  },
  {
    $project: {
      _id: 0,
      ingresos_totales: { $round: ["$ingresos_totales", 2] }
    }
  }
]).forEach(function(doc) {
  print("$" + doc.ingresos_totales);
});

print("\n✓ Todas las consultas ejecutadas exitosamente");
