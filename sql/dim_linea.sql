DROP TABLE IF EXISTS dw.fact_afluencia;
---*****aux_fact
DROP TABLE IF EXISTS stg_fact;

CREATE TABLE stg_fact(
	dia DATE,
	linea_servicio TEXT,
	hora TIME,
	pasajeros INTEGER
);

COPY stg_fact
FROM 'C:\proyectos-ti\afluencia_metro_medellin\data\final\final_data.csv'
DELIMITER ','
CSV HEADER ;

-- linea (subway line)
DROP TABLE IF EXISTS dw.dim_linea;
CREATE TABLE dw.dim_linea (
    linea_servicio TEXT PRIMARY KEY
);

INSERT INTO dw.dim_linea (linea_servicio)
SELECT DISTINCT linea_servicio
FROM stg_fact
ORDER BY linea_servicio ASC;


