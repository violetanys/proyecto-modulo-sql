-- ==============================================================================
-- 02_DATA.SQL: INGRESO DE DATOS Y CORRECCIÓN DE ERRORES 
-- ==============================================================================

-- CAPA DE ARQUITECTURA: CONTROL DE TRANSACCIONES (
-- Iniciamos una transacción atómica para asegurar la integridad de la carga.
BEGIN TRANSACTION;

-- 1. INGESTA INMEDIATA DE LOS DATOS (Población de Dimensiones)
INSERT INTO dim_calendario VALUES 
('2026-05-10', 2026, 5, 10, 2),
('2026-05-11', 2026, 5, 11, 2),
('2026-06-01', 2026, 6, 1, 2),
('2026-06-15', 2026, 6, 15, 2);

INSERT INTO dim_tiendas (nombre_tienda, ciudad) VALUES 
('Pixel Madrid Central', 'Madrid'),
('Pixel Barcelona Diagonal', 'Barcelona'),
('Pixel Online E-Commerce', 'Cloud');

INSERT INTO dim_productos (nombre_producto, categoria, precio_base) VALUES 
('Zelda: Tears of the Kingdom', 'Videojuegos', 69.90),
('Elden Ring Shadow Edition', 'Videojuegos', 59.90),
('PlayStation 5 Pro', 'Consolas', 799.00),
('Figura Coleccionista Link', 'Merchandising', 39.90);

-- Ingesta con anomalías intencionales (Edad negativa para Laura)
INSERT INTO dim_clientes (nombre_completo, email, edad, fecha_registro) VALUES 
('Carlos Gómez', 'carlos@email.com', 28, '2026-01-10'),
('Ana López', 'ana@email.com', 34, '2026-02-15'),
('Laura Martínez', 'laura@email.com', -5, '2026-03-20');

-- 2. INGESTA EN LA TABLA DE HECHOS (Contiene un duplicado exacto y un nulo)
INSERT INTO fact_ventas (id_ticket, id_fecha, id_cliente, id_producto, id_tienda, cantidad, precio_unitario, total_linea) VALUES 
(1001, '2026-05-10', 1, 1, 1, 1, 69.90, 69.90),
(1002, '2026-05-11', 2, 2, 2, 2, 59.90, 119.80),
(1002, '2026-05-11', 2, 2, 2, 2, 59.90, 119.80), -- Fila duplicada
(1003, '2026-06-01', 1, 4, 3, 3, 39.90, 119.70),
(1004, '2026-06-15', 3, 1, 1, 1, 69.90, NULL);   -- Valor total nulo

-- ==============================================================================
-- 3. CONTROL DE CALIDAD Y LIMPIEZA SÍNCRONA (Sección 4 de la rúbrica)
-- ==============================================================================

-- Corrección de Outliers: Modificamos las edades negativas inconsistentes
UPDATE dim_clientes SET edad = 30 WHERE edad < 0;

-- Corrección de Valores Nulos mediante cálculo aritmético dinámico
UPDATE fact_ventas SET total_linea = cantidad * precio_unitario WHERE total_linea IS NULL;

-- Eliminación de Registros Duplicados usando filtrado por ID mínimo (Subquery)
DELETE FROM fact_ventas 
WHERE id_venta NOT IN (
    SELECT MIN(id_venta) 
    FROM fact_ventas 
    GROUP BY id_ticket, id_fecha, id_cliente, id_producto, id_tienda, cantidad, precio_unitario
);

-- Confirmamos que todos los datos se consoliden limpios en el disco duro
COMMIT;







