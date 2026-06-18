-- ==============================================================================
-- 03_EDA.SQL: PREGUNTAS CLAVE Y RESULTADOS DE NEGOCIO
-- ==============================================================================

-- REQUERIMIENTO 1: Cruce completo de tablas (Análisis Transaccional)
-- Validamos que los IDs coincidan perfectamente mediante INNER y LEFT JOINs.
SELECT 
    f.id_ticket,
    c.nombre_completo AS cliente,
    p.nombre_producto AS producto,
    p.categoria,
    f.cantidad,
    f.total_linea AS importe_neto
FROM fact_ventas f
INNER JOIN dim_clientes c ON f.id_cliente = c.id_cliente
LEFT JOIN dim_productos p ON f.id_producto = p.id_producto;

-- ==============================================================================

-- REQUERIMIENTO 2: Análisis Temporal y Formateo de Fechas
-- Extraemos partes de la fecha de texto para poder agrupar cronológicamente.
SELECT 
    id_ticket,
    id_fecha,
    CAST(strftime('%Y', id_fecha) AS INTEGER) AS anio_fiscal,
    strftime('%m', id_fecha) AS mes_comercial,
    strftime('%d', id_fecha) AS dia_compra
FROM fact_ventas;

-- ==============================================================================

-- REQUERIMIENTO 3: Segmentación Estratégica (Clasificación por Edad)
-- Usamos CASE WHEN para agrupar clientes y calcular el ticket promedio por grupo.
SELECT 
    CASE 
        WHEN c.edad BETWEEN 18 AND 30 THEN '1. Generación Z / Joven'
        WHEN c.edad BETWEEN 31 AND 45 THEN '2. Millennials / Adulto'
        ELSE '3. Senior'
    END AS segmento_edad,
    COUNT(f.id_venta) AS volumen_compras,
    ROUND(SUM(f.total_linea), 2) AS ingresos_totales,
    ROUND(AVG(f.total_linea), 2) AS ticket_medio_segmento
FROM fact_ventas f
INNER JOIN dim_clientes c ON f.id_cliente = c.id_cliente
GROUP BY segmento_edad
ORDER BY segmento_edad;

-- ==============================================================================

-- REQUERIMIENTO 4: Subconsultas de Filtrado (Identificación de Clientes VIP)
-- Buscamos clientes que hayan superado el umbral crítico de gasto de 100€.
SELECT nombre_completo, email, fecha_registro
FROM dim_clientes 
WHERE id_cliente IN (
    SELECT id_cliente 
    FROM fact_ventas 
    GROUP BY id_cliente 
    HAVING SUM(total_linea) > 100
);

-- ==============================================================================

-- REQUERIMIENTO 5: CTEs Encadenadas (Common Table Expressions)
-- Estructuramos el análisis en pasos limpios: primero sumamos por mes y luego evaluamos el rendimiento.
WITH VentasMensuales AS (
    SELECT 
        strftime('%m', id_fecha) AS mes,
        SUM(total_linea) AS facturacion,
        COUNT(DISTINCT id_ticket) AS tickets
    FROM fact_ventas
    GROUP BY mes
),
EvaluacionObjetivos AS (
    SELECT 
        mes,
        facturacion,
        tickets,
        CASE 
            WHEN facturacion > 200 THEN 'Objetivo Superado'
            ELSE 'Dentro del Presupuesto'
        END AS estatus_comercial
    FROM VentasMensuales
)
SELECT * FROM EvaluacionObjetivos;

-- ==============================================================================

-- REQUERIMIENTO 6: Funciones de Ventana (Window Functions)
-- Calculamos el ranking de los productos más vendidos dentro de cada categoría de negocio.
SELECT 
    p.categoria,
    p.nombre_producto,
    SUM(f.cantidad) AS unidades_vendidas,
    RANK() OVER (PARTITION BY p.categoria ORDER BY SUM(f.cantidad) DESC) AS ranking_en_categoria
FROM fact_ventas f
INNER JOIN dim_productos p ON f.id_producto = p.id_producto
GROUP BY p.id_producto;

-- ==============================================================================

-- REQUERIMIENTO 7: Consumo de la Capa Semántica (Vistas de Negocio)
-- Explotamos las vistas creadas en el schema para comprobar la velocidad de respuesta.
SELECT * FROM view_kpi_tiendas ORDER BY facturacion_total DESC;

SELECT * FROM view_ranking_productos ORDER BY ingresos_totales DESC;
-- ==============================================================================

-- ==============================================================================

-- REQUERIMIENTO 8: Métricas Macro del Negocio (KPIs Globales)
-- Insight de negocio: Almacena el rendimiento general para reportes ejecutivos rápidos (Volumen y ticket promedio global).
SELECT 
    COUNT(DISTINCT id_ticket) AS total_pedidos_historicos,
    SUM(cantidad) AS total_unidades_despachadas,
    ROUND(AVG(total_linea), 2) AS valor_ticket_medio_global
FROM fact_ventas;

-- ==============================================================================

-- REQUERIMIENTO 9: Script de Validación de Calidad (Auditoría Post-Limpieza)
-- Insight de negocio: Comprobamos que las reglas aplicadas en el archivo 02 funcionaron. 
-- Ambos conteos deben dar 0, demostrando que la base de datos está 100% limpia.
SELECT 
    (SELECT COUNT(*) FROM dim_clientes WHERE edad < 0) AS clientes_con_edad_erronea,
    (SELECT COUNT(*) FROM fact_ventas WHERE total_linea IS NULL) AS ventas_con_totales_nulos;
-- ==============================================================================

-- REQUERIMIENTO 9: Script de Validación de Calidad (Auditoría Post-Limpieza)
-- Insight de negocio: Comprobamos que las reglas aplicadas en el archivo 02 funcionaron. 
-- Ambos conteos deben dar 0, demostrando que la base de datos está 100% limpia.
SELECT 
    (SELECT COUNT(*) FROM dim_clientes WHERE edad < 0) AS clientes_con_edad_erronea,
    (SELECT COUNT(*) FROM fact_ventas WHERE total_linea IS NULL) AS ventas_con_totales_nulos;