-- ============================================================
--  Ejercicios de HiveQL (ejecuta 01_crear_tablas.sql antes)
--  Abre una consola interactiva con:
--  docker compose exec hive beeline -u jdbc:hive2://localhost:10000/tienda
--  y prueba las consultas una a una. Las soluciones están al final.
-- ============================================================

-- E1. Facturación total por ciudad, de mayor a menor.
-- E2. Los 5 productos con más unidades vendidas en 2026.
-- E3. Ticket medio (unidades * precio) por canal (tienda / online / app).
-- E4. Facturación por m2 de cada tienda (JOIN con tiendas_csv).
-- E5. Para cada ciudad, el producto más vendido (pista: ROW_NUMBER() OVER (PARTITION BY ...)).
-- E6. Evolución mensual de la facturación online (pista: DATE_FORMAT(fecha, 'yyyy-MM')).
-- E7. Ejecuta EXPLAIN sobre E1 y compara leer de ventas (ORC) frente a ventas_csv.



-- ---------------------- SOLUCIONES ----------------------

-- E1
SELECT ciudad, ROUND(SUM(unidades * precio_unitario), 2) AS facturacion
FROM ventas GROUP BY ciudad ORDER BY facturacion DESC;

-- E2
SELECT producto, SUM(unidades) AS uds
FROM ventas WHERE anio = 2026
GROUP BY producto ORDER BY uds DESC LIMIT 5;

-- E3
SELECT canal, ROUND(AVG(unidades * precio_unitario), 2) AS ticket_medio
FROM ventas GROUP BY canal;

-- E4
SELECT t.id_tienda, t.ciudad, t.m2,
       ROUND(SUM(v.unidades * v.precio_unitario) / t.m2, 2) AS fact_por_m2
FROM ventas v JOIN tiendas_csv t ON v.id_tienda = t.id_tienda
GROUP BY t.id_tienda, t.ciudad, t.m2
ORDER BY fact_por_m2 DESC;

-- E5
SELECT ciudad, producto, uds FROM (
  SELECT ciudad, producto, SUM(unidades) AS uds,
         ROW_NUMBER() OVER (PARTITION BY ciudad ORDER BY SUM(unidades) DESC) AS rn
  FROM ventas GROUP BY ciudad, producto
) x WHERE rn = 1;

-- E6
SELECT DATE_FORMAT(fecha, 'yyyy-MM') AS mes,
       ROUND(SUM(unidades * precio_unitario), 2) AS facturacion
FROM ventas WHERE canal = 'online'
GROUP BY DATE_FORMAT(fecha, 'yyyy-MM') ORDER BY mes;

-- E7
EXPLAIN SELECT ciudad, SUM(unidades * precio_unitario) FROM ventas GROUP BY ciudad;
