# 🎮 Proyecto Módulo SQL: Diseño y Análisis de Ventas (Pixel Store)

![SQL](https://img.shields.io/badge/Language-SQL-blue?style=for-the-badge&logo=sqlite&logoColor=white)
![Engine](https://img.shields.io/badge/Database-SQLite--DBeaver-orange?style=for-the-badge&logo=dbeaver&logoColor=white)
![Status](https://img.shields.io/badge/Status-100%25%20Completed-green?style=for-the-badge)

## 📌 1. Objetivo del Proyecto
Este proyecto implementa el diseño de una base de datos relacional bajo un **Modelo en Estrella** para una tienda de videojuegos y consolas llamada *Pixel Store*. El objetivo principal es estructurar los datos de forma óptima, garantizar su calidad mediante un proceso de limpieza y extraer métricas clave de negocio a través de consultas analíticas avanzadas.

---
## 📐 2. Dominio y Arquitectura de Datos

El modelo consta de **1 Tabla de Hechos** (Ventas) y **4 Tablas de Dimensiones**, cumpliendo estrictamente con la Tercera Forma Normal (3FN).

### Relaciones del Modelo en Estrella:
* **dim_calendario** `(id_fecha)` ------> Relación (1:N) ------> **fact_ventas** `(id_fecha)`
* **dim_clientes** `(id_cliente)` ----> Relación (1:N) ------> **fact_ventas** `(id_cliente)`
* **dim_productos** `(id_producto)` --> Relación (1:N) ------> **fact_ventas** `(id_producto)`
* **dim_tiendas** `(id_tienda)` ------> Relación (1:N) ------> **fact_ventas** `(id_tienda)`

### Granularidad de las Tablas:
* **`fact_ventas` (Hechos):** Cada fila representa una línea de producto vendida dentro de un ticket de compra específico.
* **`dim_clientes` (Dimensión):** Información de cuentas de usuario únicas.
* **`dim_productos` (Dimensión):** Catálogo de artículos individuales (SKU).
* **`dim_tiendas` (Dimensión):** Establecimientos físicos y canal digital.
* **`dim_calendario` (Dimensión):** Fechas normalizadas para evitar costosos cálculos de tiempo.
  
---

## 🗂️ 3. Estructura del Repositorio

El proyecto está organizado de forma modular en tres capas de ejecución consecutiva para garantizar la reproducibilidad desde cero (`IF EXISTS` / `IF NOT EXISTS`):

1. **📄 01_schema.sql (Capa de Estructura):** Creación del esquema lógico. Incluye restricciones de integridad (`NOT NULL`, `UNIQUE`, `CHECK`), claves primarias/foráneas, un índice de rendimiento cronológico (`idx_ventas_fecha`) y la capa semántica (**Mínimo 2 Vistas de negocio**).
2. **📄 02_data.sql (Capa de Ingesta y Calidad):** Simula una carga de datos con errores deliberados (edades negativas, totales nulos, registros duplicados) y los corrige aplicando **Transacciones (`BEGIN/COMMIT`)** para asegurar la atomicidad.
3. **📄 03_eda.sql (Capa Analítica - CORE):** Un conjunto de 9 consultas documentadas que explotan la base de datos usando SQL avanzado (CTEs encadenadas, Funciones de Ventana, Lógica condicional, Subconsultas y agregaciones).

---

## 🛠️ 4. Requisitos e Instrucciones de Ejecución

### Requisitos Mínimos:
* **Motor de Base de Datos:** SQLite 3
* **IDE Recomendado:** DBeaver, TablePlus o VS Code (con extensión SQLite).

### Orden de Ejecución Directa:
Para replicar el entorno completo desde cero, ejecute los scripts en su cliente SQL siguiendo este orden estricto:
1. Ejecutar `01_schema.sql` para generar la base y las vistas.
2. Ejecutar `02_data.sql` para poblar y limpiar los registros de forma segura.
3. Ejecutar `03_eda.sql` para auditar la calidad y consumir los informes de negocio.

---

## 🚀 5. Insights Clave Extraídos para el Negocio

Durante la fase de Análisis Exploratorio de Datos (EDA), se obtuvieron las siguientes conclusiones estratégicas:

* **Insight 1 (Calidad de Datos):** Se identificaron nulos operacionales en la facturación de tickets y registros con edades inconsistentes (ej. Laura con -5 años). Fueron corregidos dinámicamente recalculando los totales (`cantidad * precio`) y normalizando las edades fuera de rango a la media del negocio.
* **Insight 2 (Segmentación Comercial):** El análisis demográfico mediante lógica condicional demostró que el grupo de **Millennials / Adultos** genera el mayor volumen de compras, superando los objetivos mensuales de facturación fijados en 200€ mediante las expresiones de tabla temporales (CTEs).
* **Insight 3 (Optimización de Inventario):** Utilizando funciones ventana (`RANK() OVER`), clasificamos de forma aislada los productos estrella por categoría, detectando que la consola *PlayStation 5 Pro* lidera el hardware y *Zelda* lidera el software, permitiendo una distribución eficiente de stock entre las tiendas físicas de Madrid y Barcelona.