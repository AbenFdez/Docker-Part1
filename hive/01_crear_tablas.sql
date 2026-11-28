-- ============================================================
--  Prácticas de Hive (HiveQL) — se ejecuta con:
--  docker compose exec hive beeline -u jdbc:hive2://localhost:10000/ -f /scripts/01_crear_tablas.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS tienda;
USE tienda;

-- 1) TABLA EXTERNA: Hive solo "apunta" a los CSV de la carpeta datos/ventas.
--    Si borras la tabla, los ficheros NO se borran.
DROP TABLE IF EXISTS ventas_csv;
CREATE EXTERNAL TABLE ventas_csv (
  id_venta        INT,
  fecha           DATE,
  id_tienda       STRING,
  ciudad          STRING,
  producto        STRING,
  categoria       STRING,
  unidades        INT,
  precio_unitario DECIMAL(10,2),
  canal           STRING
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 'file:///datos/ventas'
TBLPROPERTIES ("skip.header.line.count"="1");

DROP TABLE IF EXISTS tiendas_csv;
CREATE EXTERNAL TABLE tiendas_csv (
  id_tienda STRING,
  ciudad    STRING,
  m2        INT,
  apertura  INT
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 'file:///datos/tiendas'
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2) TABLA GESTIONADA en formato ORC (columnar, comprimido; lo habitual en Cloudera)
--    particionada por año: cada año queda en su propia carpeta.
DROP TABLE IF EXISTS ventas;
CREATE TABLE ventas (
  id_venta        INT,
  fecha           DATE,
  id_tienda       STRING,
  ciudad          STRING,
  producto        STRING,
  categoria       STRING,
  unidades        INT,
  precio_unitario DECIMAL(10,2),
  canal           STRING
)
PARTITIONED BY (anio INT)
STORED AS ORC;

SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE ventas PARTITION (anio)
SELECT id_venta, fecha, id_tienda, ciudad, producto, categoria,
       unidades, precio_unitario, canal, YEAR(fecha) AS anio
FROM ventas_csv;

-- 3) Comprobaciones
SHOW PARTITIONS ventas;

SELECT anio, COUNT(*) AS num_ventas,
       ROUND(SUM(unidades * precio_unitario), 2) AS facturacion
FROM ventas
GROUP BY anio
ORDER BY anio;
