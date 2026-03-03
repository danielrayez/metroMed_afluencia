
SET lc_time = 'es_ES.UTF-8';
DROP TABLE IF EXISTS dw.fact_afluencia;

--****auxiliar festivos
DROP TABLE IF EXISTS aux_fest;
CREATE TABLE aux_fest (
	f_fest DATE,
	Celebracion TEXT
);

COPY aux_fest
FROM 'C:/proyectos-ti/afluencia_metro_medellin/data/raw/festivos_col.csv'
DELIMITER ','
CSV HEADER;

---*****aux_fact
DROP TABLE IF EXISTS stg_fact;

CREATE TABLE stg_fact(
	dia DATE,
	linea_servicio TEXT,
	hora TIME,
	pasajeros INTEGER
);

--cargar datos
COPY stg_fact
FROM 'C:\proyectos-ti\afluencia_metro_medellin\data\final\final_data.csv'
DELIMITER ','
CSV HEADER ;

----******Calendar
DROP TABLE IF EXISTS dw.calendar_1;
CREATE TABLE dw.calendar_1 AS
SELECT DISTINCT
    dia::date                                   AS fecha,
    EXTRACT(YEAR  FROM dia)::int                AS anio,
    EXTRACT(MONTH FROM dia)::int               AS mes,
    INITCAP(TRIM(TO_CHAR(dia, 'TMMonth')))     AS mes_nombre,
    EXTRACT(DAY FROM dia)::int                 AS dia,
    INITCAP(TRIM(TO_CHAR(dia, 'TMDay')))       AS dia_nombre
FROM stg_fact;


DROP TABLE IF EXISTS dw.calendar_2;
CREATE TABLE dw.calendar_2 AS
SELECT
   	c.fecha,
    c.anio,
    c.mes,
    c.mes_nombre,
    c.dia,
    c.dia_nombre,
	f.celebracion
FROM dw.calendar_1 c
LEFT JOIN aux_fest f ON c.fecha = f.f_fest;
DROP TABLE dw.calendar_1;


DROP TABLE IF EXISTS dw.calendar_3;
CREATE TABLE dw.calendar_3 AS
SELECT *,
	CASE 
		WHEN celebracion IS NULL THEN 'No Festivo'
		ELSE 'Festivo'
	END as tipo_dia
FROM dw.calendar_2;
DROP TABLE dw.calendar_2;

DROP TABLE IF EXISTS dw.dim_calendar;
CREATE TABLE dw.dim_calendar (
    fecha date PRIMARY KEY,
    anio int,
    mes int,
    mes_nombre varchar(20),
    dia int,
    dia_nombre varchar(20),
    tipo_dia varchar(20)
);

INSERT INTO dw.dim_calendar
SELECT DISTINCT
    fecha,
    anio,
    mes,
    mes_nombre,
    dia,
    dia_nombre,
    tipo_dia
FROM dw.calendar_3
ORDER BY fecha;
DROP TABLE dw.calendar_3;
DROP TABLE stg_fact;
DROP TABLE aux_fest;

CREATE INDEX idx_dim_calendar_anio_mes
ON dw.dim_calendar (anio, mes);



