DROP TABLE IF EXISTS dw.stg_fact;

CREATE TABLE dw.stg_fact(
	dia DATE,
	linea_servicio TEXT,
	hora TIME,
	pasajeros INTEGER
);

COPY dw.stg_fact
FROM 'C:\proyectos-ti\afluencia_metro_medellin\data\final\final_data.csv'
DELIMITER ','
CSV HEADER ;

DROP TABLE IF EXISTS dw.fact_afluencia;
CREATE TABLE dw.fact_afluencia (
    fecha date REFERENCES dw.dim_calendar(fecha),
    id_linea text REFERENCES dw.dim_linea(linea_servicio),
    hora int REFERENCES dw.dim_hora(hora),
    pasajeros int
);

INSERT INTO dw.fact_afluencia (fecha, id_linea, hora, pasajeros)
SELECT 
	dia,
	linea_servicio,
	EXTRACT(HOUR FROM hora)::int AS hora,
	pasajeros
FROM dw.stg_fact;
DROP TABLE dw.stg_fact;

CREATE INDEX idx_fact_fecha ON dw.fact_afluencia(fecha);
CREATE INDEX idx_fact_linea ON dw.fact_afluencia(id_linea);
CREATE INDEX idx_fact_hora  ON dw.fact_afluencia(hora);

select
* FROM dw.fact_afluencia
