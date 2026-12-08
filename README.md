<p align="center"><img src="img/logo.png" width="300" alt="Primeros pasos con Docker"></p>

<h1 align="center">Primeros pasos con Docker</h1>

<p align="center">
Mi primer paso con Docker: un entorno de Big Data en local (Spark + Jupyter, Hive y Kafka) para practicar tecnologías del ecosistema Cloudera.
</p>

<p align="center">
<img src="https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white">
<img src="https://img.shields.io/badge/Apache%20Spark-4.x-E25A1C?logo=apachespark&logoColor=white">
<img src="https://img.shields.io/badge/Apache%20Hive-4.0-FDEE21?logo=apachehive&logoColor=black">
<img src="https://img.shields.io/badge/Apache%20Kafka-3.9-231F20?logo=apachekafka&logoColor=white">
<img src="https://img.shields.io/badge/Jupyter-Lab-F37626?logo=jupyter&logoColor=white">
</p>

---

## Índice
1. [Por qué este repo](#1-por-qué-este-repo)
2. [Qué incluye el entorno](#2-qué-incluye-el-entorno)
3. [Instalar Docker Desktop](#3-instalar-docker-desktop)
4. [Arrancar el entorno](#4-arrancar-el-entorno)
5. [Spark con Jupyter](#5-spark-con-jupyter)
6. [Hive](#6-hive)
7. [Kafka](#7-kafka)
8. [Problemas que me encontré (y cómo los resolví)](#8-problemas-que-me-encontré-y-cómo-los-resolví)
9. [Parar y limpiar](#9-parar-y-limpiar)
10. [Cómo encaja esto con Cloudera](#10-cómo-encaja-esto-con-cloudera)

---

## 1. Por qué este repo

Quería aprender las tecnologías que usa **Cloudera** (Spark, Hive, Kafka), pero no hay una licencia de estudiante que se pueda pedir directamente, y la prueba gratuita dura solo 60 días.

La solución: **Docker**. Cloudera está construido sobre herramientas open source, así que puedo montar esas mismas piezas en mi ordenador, gratis y sin fecha de caducidad. Este repo documenta el proceso completo, incluidos los errores que fui encontrando.

## 2. Qué incluye el entorno

| Servicio | Para qué sirve | Dirección |
|---|---|---|
| **Spark + JupyterLab** | Procesar datos con PySpark y Spark SQL | http://localhost:8888 |
| Spark UI | Ver jobs, stages y planes de ejecución | http://localhost:4040 (con una sesión activa) |
| **Hive** (HiveServer2) | SQL sobre ficheros, tablas ORC y particiones | `jdbc:hive2://localhost:10000/` |
| **Kafka** (opcional) | Mensajería y streaming en tiempo real | `localhost:9092` |

```
docker-compose.yml          definición de los servicios
datos/ventas/ventas.csv     20.000 ventas de ejemplo (2025-2026, 8 tiendas)
datos/tiendas/tiendas.csv   datos de las tiendas
notebooks/                  01_spark_basico · 02_kafka_streaming
hive/                       01_crear_tablas.sql · 02_ejercicios.sql
img/                        capturas de este README
```

## 3. Instalar Docker Desktop

1. Descargar **Docker Desktop** desde [docker.com](https://www.docker.com/products/docker-desktop/) (en Mac: versión *Apple Silicon* o *Intel* según el chip).
2. Instalarlo y abrirlo. No hace falta crear cuenta.
3. En **Settings → Resources** ajustar la memoria. Por defecto venía con 8 GB; con 32 GB de RAM en el Mac la subí a **12 GB** (con 6 GB ya funciona, sin Kafka).

![Recursos en Docker Desktop](img/01-docker-desktop-recursos.png)

4. **Solo en Mac con chip M1–M4:** en **Settings → General** activar *Use Rosetta for x86/amd64 emulation* (Hive lo necesita).
5. Comprobar desde la terminal que todo está instalado:

```bash
docker --version
docker compose version
```

![Docker instalado](img/02-docker-version.png)

## 4. Arrancar el entorno

```bash
git clone https://github.com/AbenFdez/primeros-pasos-docker.git
cd primeros-pasos-docker
docker compose --profile kafka up -d     # sin "--profile kafka" arranca solo Spark y Hive
```

La primera vez descarga unos 3 GB de imágenes (a mí me tardó unos 2-3 minutos):

![docker compose up](img/05-docker-compose-up.png)

Para comprobar que los contenedores están en marcha: `docker compose ps`.

## 5. Spark con Jupyter

Abrir http://localhost:8888 y el notebook `01_spark_basico.ipynb`. Se ejecuta celda a celda con **Shift + Enter**.

**Sesión de Spark** (con soporte de tablas tipo Hive):

![Sesión Spark](img/06-jupyter-sesion-spark.png)

**Leer el CSV con un esquema definido a mano** (ver [problema 4](#4-spark-confundía-t01-con-una-hora)):

![Leer CSV](img/07-spark-leer-csv.png)
![Primeras filas](img/08-spark-primeras-filas.png)

**Transformaciones con DataFrames**: facturación por ciudad.

![Agregación por ciudad](img/09-spark-agregacion-ciudad.png)

**JOIN con la tabla de tiendas**: Logroño es la tienda más pequeña (400 m²) y la que más factura por metro cuadrado; Madrid, la más grande, la que menos.

![JOIN](img/10-spark-join-tiendas.png)

**Guardar en Parquet particionado por año**: una carpeta por partición, como en un data lake real (HDFS, S3, Ozone). Al filtrar por año, Spark solo lee esa carpeta.

![Parquet particionado](img/11-spark-parquet-particionado.png)

**Tablas en el catálogo**: `tienda.ventas` es una tabla permanente; `v_ventas` es una vista temporal que desaparece al cerrar la sesión.

![Tablas en el catálogo](img/12-spark-tablas-catalogo.png)

**Ejercicios**: top productos, ticket medio por canal, facturación mensual y producto más vendido por ciudad con funciones de ventana (`Window` + `row_number`).

![Ejercicios](img/13-spark-ejercicios-codigo.png)
![Resultados](img/14-spark-ejercicios-resultados.png)
![Producto más vendido por ciudad](img/15-spark-producto-por-ciudad.png)

## 6. Hive

```bash
# Crear las tablas y cargar los datos
docker compose exec hive beeline -u jdbc:hive2://localhost:10000/ -f /scripts/01_crear_tablas.sql

# Consola interactiva
docker compose exec hive beeline -u jdbc:hive2://localhost:10000/tienda
```

El script crea una **tabla externa** sobre los CSV y una **tabla gestionada en ORC particionada por año**. Los ejercicios (con soluciones) están en `hive/02_ejercicios.sql`. Para salir de beeline: `!quit`.

Como alternativa gráfica: **DBeaver** → Nueva conexión → *Apache Hive* → `localhost:10000`.

## 7. Kafka

Con Kafka arrancado (`--profile kafka`), abrir `02_kafka_streaming.ipynb`: crea un *topic*, envía ventas simuladas como mensajes JSON y las lee con **Spark Structured Streaming**.

## 8. Problemas que me encontré (y cómo los resolví)

### 1. "no such file or directory"
Lancé los comandos de arranque sin tener todavía la carpeta del proyecto:

![Carpeta no encontrada](img/03-error-carpeta-no-encontrada.png)

Al buscarlo, el zip ni siquiera estaba en Descargas: no se había llegado a descargar.

![Zip no descargado](img/04-zip-no-descargado.png)

**Solución:** comprobar siempre dónde está la carpeta con `ls` antes de hacer `cd`.

### 2. No trabajar desde carpetas sincronizadas (OneDrive / iCloud)
Primero tenía el proyecto en OneDrive y luego en el Escritorio, que está sincronizado con iCloud. Spark y Hive generan muchos archivos temporales que el servicio de sincronización intenta subir, y con los archivos "solo en la nube" Docker a veces no puede leerlos.

**Solución:** copiar el proyecto a una carpeta local, por ejemplo la carpeta personal (`~/primeros-pasos-docker`).

### 3. Escribir los comandos de uno en uno
Al pegar varias líneas a la vez en la terminal, si una falla las siguientes se ejecutan igual y es difícil saber cuál dio el error. Mejor una línea, Enter, y comprobar.

### 4. Spark confundía "T01" con una hora
Al leer el CSV con `inferSchema`, Spark 4 interpretaba el código de tienda `T01` como una **hora** (`2026-11-28 01:00:00`) en lugar de texto.

**Solución:** definir el esquema a mano. Además de evitar sorpresas, es más rápido porque Spark no tiene que leer los datos dos veces:

```python
esquema = "id_venta INT, fecha DATE, id_tienda STRING, ..."
spark.read.option("header", True).schema(esquema).csv(ruta)
```

### 5. `git remote set-url` → "No such remote 'origin'"
Ese comando solo sirve en una carpeta que ya es un repositorio clonado de GitHub. En una carpeta normal no hay ningún `origin` que cambiar.

## 9. Parar y limpiar

```bash
docker compose --profile kafka stop    # parar sin borrar nada
docker compose --profile kafka down    # borrar contenedores (notebooks y datos se conservan)
```

- Los notebooks y los resultados de Spark se guardan en `notebooks/`.
- Las tablas de Hive viven dentro del contenedor: tras un `down`, basta con volver a ejecutar `01_crear_tablas.sql`.
- Si Hive no arranca tras reiniciar: `docker compose rm -sf hive && docker compose up -d hive`.

## 10. Cómo encaja esto con Cloudera

| En este entorno | En Cloudera |
|---|---|
| Spark + Jupyter | Cloudera Data Engineering / Cloudera AI |
| Hive + tablas ORC/Parquet | Cloudera Data Warehouse (Hive / Impala) |
| Kafka | Cloudera Streams Messaging |
| Carpeta `datos/` | HDFS / Ozone / S3 |

Lo que **no** cubre este entorno y es propio de Cloudera: Cloudera Manager (administración del clúster), Ranger y Atlas (seguridad y gobierno del dato), Impala y NiFi.

## 11. Para seguir aprendiendo en Microsoft Learn

Lo básico de Docker y el equivalente de este entorno en Microsoft Fabric:

| Tema | Recurso |
| --- | --- |
| Docker | [Módulo: introducción a los contenedores Docker](https://learn.microsoft.com/training/modules/intro-to-docker-containers?wt.mc_id=studentamb_637257) |
| Spark | [Módulo: usar Apache Spark en Microsoft Fabric](https://learn.microsoft.com/training/modules/use-apache-spark-work-files-lakehouse?wt.mc_id=studentamb_637257) |
| Delta | [Módulo: trabajar con tablas Delta en Fabric](https://learn.microsoft.com/training/modules/work-delta-lake-tables-fabric?wt.mc_id=studentamb_637257) |
| Streaming | [Módulo: eventstreams en tiempo real en Fabric](https://learn.microsoft.com/training/modules/explore-event-streams-microsoft-fabric?wt.mc_id=studentamb_637257) |
| Fabric | [Ruta: implementar un lakehouse con Microsoft Fabric](https://learn.microsoft.com/training/paths/implement-lakehouse-microsoft-fabric?wt.mc_id=studentamb_637257) |

<sub>Enlaces compartidos como Microsoft Learn Student Ambassador.</sub>

---

<sub>Proyecto de aprendizaje personal. Docker, Apache Spark, Hive, Kafka y Cloudera son marcas de sus respectivos propietarios.</sub>
