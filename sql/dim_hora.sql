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


---***dim_hora
DROP TABLE IF EXISTS dw.dim_hora;

CREATE TABLE dw.dim_hora (
    hora int PRIMARY KEY,
    franja varchar(20)
);

INSERT INTO dw.dim_hora (hora, franja)
SELECT DISTINCT
    EXTRACT(HOUR FROM hora)::int AS hora,
    CASE
        WHEN EXTRACT(HOUR FROM hora) BETWEEN 4 AND 11 THEN 'Mañana'
        WHEN EXTRACT(HOUR FROM hora) BETWEEN 12 AND 17 THEN 'Tarde'
        ELSE 'Noche'
    END AS franja
FROM stg_fact
ORDER BY hora;
DROP TABLE stg_fact;
