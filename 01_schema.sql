-- ==============================================================================
-- 01_SCHEMA.SQL
-- ==============================================================================
PRAGMA foreign_keys = OFF;

--  Eliminación de las vistas primero para liberar las columnas
DROP VIEW IF EXISTS view_kpi_tiendas;
DROP VIEW IF EXISTS view_ranking_productos;

-- Eliminación de las tablas
DROP TABLE IF EXISTS fact_ventas;
DROP TABLE IF EXISTS dim_clientes;
DROP TABLE IF EXISTS dim_productos;
DROP TABLE IF EXISTS dim_tiendas;
DROP TABLE IF EXISTS dim_calendario;

PRAGMA foreign_keys = ON;

-- 1. CREACIÓN DE TABLAS DE DIMENSIONES
CREATE TABLE dim_calendario (
    id_fecha TEXT PRIMARY KEY,
    anio INTEGER NOT NULL,
    mes INTEGER NOT NULL,
    dia INTEGER NOT NULL,
 trimestre INTEGER NOT NULL CHECK (trimestre BETWEEN 1 AND 4) --  Valida trimestres lógicos
);

CREATE TABLE dim_tiendas (
    id_tienda INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_tienda TEXT NOT NULL UNIQUE,
    ciudad TEXT NOT NULL,
    pais TEXT DEFAULT 'España'
);

CREATE TABLE dim_productos (
    id_producto INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_producto TEXT NOT NULL UNIQUE,
    categoria TEXT NOT NULL,
  precio_base REAL NOT NULL CHECK (precio_base >= 0) --  Evita precios base negativos por error
);

CREATE TABLE dim_clientes (
    id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_completo TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    edad INTEGER,
    fecha_registro TEXT NOT NULL
);

-- 2. CREACIÓN DE LA TABLA DE HECHOS 
CREATE TABLE fact_ventas (
    id_venta INTEGER PRIMARY KEY AUTOINCREMENT,
    id_ticket INTEGER NOT NULL,
    id_fecha TEXT NOT NULL, 
    id_cliente INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    id_tienda INTEGER NOT NULL,
    cantidad INTcantidad INTEGER NOT NULL CHECK (cantidad > 0), -- Valida que no se vendan 0 o menos unidadesEGER NOT NULL, 
    precio_unitario REAL NOT NULL,
    total_linea REAL,
    FOREIGN KEY (id_fecha) REFERENCES dim_calendario(id_fecha),
    FOREIGN KEY (id_cliente) REFERENCES dim_clientes(id_cliente) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES dim_productos(id_producto),
    FOREIGN KEY (id_tienda) REFERENCES dim_tiendas(id_tienda)
);

-- 3. ÍNDICES Y VISTAS REHECHAS DESDE CERO
CREATE INDEX idx_ventas_fecha ON fact_ventas (id_fecha);

CREATE VIEW view_kpi_tiendas AS
SELECT t.nombre_tienda, t.ciudad, COUNT(DISTINCT f.id_ticket) AS total_transacciones, SUM(f.cantidad) AS unidades_vendidas, ROUND(SUM(f.total_linea), 2) AS facturacion_total, ROUND(AVG(f.total_linea), 2) AS ticket_medio
FROM fact_ventas f INNER JOIN dim_tiendas t ON f.id_tienda = t.id_tienda GROUP BY t.id_tienda;

CREATE VIEW view_ranking_productos AS
SELECT p.nombre_producto, p.categoria, SUM(f.cantidad) AS unidades_totales, ROUND(SUM(f.total_linea), 2) AS ingresos_totales
FROM fact_ventas f LEFT JOIN dim_productos p ON f.id_producto = p.id_producto GROUP BY p.id_producto;