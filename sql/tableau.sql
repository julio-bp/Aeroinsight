
#num de vuelos por hora

SELECT
HOUR(first_seen) AS hora,
COUNT(*) AS vuelos
FROM iberia_flights
GROUP BY HOUR(first_seen)
ORDER BY hora;


#donde opera más iberia

SELECT
a.country,
COUNT(*) AS vuelos
FROM iberia_flights f
JOIN airports a
ON f.destination = a.ICAO
GROUP BY a.country
ORDER BY vuelos DESC
LIMIT 6;


#frecuencia de rutas

SELECT
origin,
destination,
COUNT(*) AS frecuencia
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin,destination
ORDER BY frecuencia DESC
LIMIT 10;


#bases operativas

SELECT
origin,
COUNT(*) AS vuelos
FROM iberia_flights
WHERE origin IS NOT NULL
GROUP BY origin
ORDER BY vuelos DESC;



#numero de vuelos por mes (numero de mes)

SELECT 
MONTH(dof) AS mes,
COUNT(*) AS vuelos_iberia
FROM iberia_flights
GROUP BY mes
ORDER BY mes;

#rutas por pais descendiente de más a menos.

SELECT 
a.country,
COUNT(*) AS vuelos
FROM iberia_flights f
JOIN airports a 
ON f.destination = a.ICAO
GROUP BY a.country
ORDER BY vuelos DESC
LIMIT 5;


#distribución de vuelos por temporada

SELECT
CASE
WHEN MONTH(dof) IN (12,1,2) THEN 'Winter'
WHEN MONTH(dof) IN (3,4,5) THEN 'Spring'
WHEN MONTH(dof) IN (6,7,8) THEN 'Summer'
ELSE 'Autumn'
END AS temporada,
COUNT(*) AS vuelos
FROM iberia_flights
GROUP BY temporada
ORDER BY vuelos DESC;


#top5 aeropuertos con. más retrasosOK

SELECT
APT_ICAO,
SUM(DLY_APT_ARR_1) AS minutos_retraso
FROM airport_delays
WHERE APT_ICAO IN (
    SELECT DISTINCT origin
    FROM iberia_flights
    WHERE origin IS NOT NULL
    AND origin != '')
GROUP BY APT_ICAO
ORDER BY minutos_retraso DESC
LIMIT 5;



#Porcentaje de retrasos en los aeropuertos del TOP 5. OK



SELECT
APT_ICAO,
SUM(FLT_ARR_1_DLY) AS vuelos_retrasados,
SUM(FLT_ARR_1) AS vuelos_totales,
ROUND(SUM(FLT_ARR_1_DLY) / SUM(FLT_ARR_1) * 100,2) AS porcentaje_retraso
FROM airport_delays
WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
GROUP BY APT_ICAO
ORDER BY porcentaje_retraso DESC;


#Causas de retrasos en esos aeropuertos. OK


SELECT
APT_ICAO,
ROUND(SUM(DLY_APT_ARR_A_1)/SUM(DLY_APT_ARR_1)*100,2) AS ATC,
ROUND(SUM(DLY_APT_ARR_C_1)/SUM(DLY_APT_ARR_1)*100,2) AS Aerolinea,
ROUND(SUM(DLY_APT_ARR_E_1)/SUM(DLY_APT_ARR_1)*100,2) AS Clima,
ROUND(SUM(DLY_APT_ARR_G_1)/SUM(DLY_APT_ARR_1)*100,2) AS Aeropuerto,
ROUND(SUM(DLY_APT_ARR_W_1)/SUM(DLY_APT_ARR_1)*100,2) AS Network
FROM airport_delays
WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
GROUP BY APT_ICAO;



#estacionalidad del retraso


SELECT
CASE
WHEN MONTH(FLT_DATE) IN (12,1,2) THEN 'Invierno'
WHEN MONTH(FLT_DATE) IN (3,4,5) THEN 'Primavera'
WHEN MONTH(FLT_DATE) IN (6,7,8) THEN 'Verano'
ELSE 'Otoño'
END AS season,
ROUND(SUM(DLY_APT_ARR_1)/60,2) AS retraso_total_horas
FROM airport_delays
WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
GROUP BY season
ORDER BY retraso_total_horas DESC;



#porcentaje de vuelos de iberia en el top 5 de aerpuertos con rutas a optimizar. OK

SELECT
d.APT_ICAO,
SUM(f.vuelos_iberia) AS vuelos_iberia,
SUM(d.vuelos_totales) AS vuelos_totales,
ROUND(SUM(f.vuelos_iberia)/SUM(d.vuelos_totales)*100,2) AS porcentaje_iberia
FROM
(
SELECT destination AS aeropuerto, COUNT(*) AS vuelos_iberia
FROM iberia_flights
GROUP BY destination
) f
JOIN
(
SELECT APT_ICAO, SUM(FLT_ARR_1) AS vuelos_totales
FROM airport_delays
GROUP BY APT_ICAO
) d
ON f.aeropuerto = d.APT_ICAO
WHERE d.APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
GROUP BY d.APT_ICAO;

    
#clasificacion de rutas 

WITH rutas AS (
    SELECT
        -- LEAST/GREATEST agrupa ida y vuelta como una sola ruta
        LEAST(
            COALESCE(NULLIF(origin, ''), adep),
            COALESCE(NULLIF(destination, ''), ades)
        ) AS aeropuerto_a,
        GREATEST(
            COALESCE(NULLIF(origin, ''), adep),
            COALESCE(NULLIF(destination, ''), ades)
        ) AS aeropuerto_b,
        COUNT(*) AS num_vuelos
    FROM iberia_flights
    WHERE
        (
            COALESCE(NULLIF(origin, ''), adep)      IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
            OR
            COALESCE(NULLIF(destination, ''), ades) IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
        )
        AND COALESCE(NULLIF(origin, ''), adep)      != ''
        AND COALESCE(NULLIF(destination, ''), ades) != ''
    GROUP BY aeropuerto_a, aeropuerto_b
),
retrasos AS (
    SELECT
        APT_ICAO,
        AVG(DLY_APT_ARR_1) AS retraso_medio
    FROM airport_delays
    WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
    GROUP BY APT_ICAO
),
rutas_clasificadas AS (
    SELECT
        CASE
            WHEN r.num_vuelos > 500 AND COALESCE(d.retraso_medio, 0) > 1200 THEN 'OPTIMIZAR'
            WHEN r.num_vuelos > 500 AND COALESCE(d.retraso_medio, 0) <= 1200 THEN 'MANTENER'
            WHEN r.num_vuelos <= 500 AND COALESCE(d.retraso_medio, 0) > 1200 THEN 'REVISAR'
            ELSE 'SECUNDARIA'
        END AS clasificacion
    FROM rutas r
    LEFT JOIN retrasos d
        ON d.APT_ICAO = r.aeropuerto_a
        OR d.APT_ICAO = r.aeropuerto_b
)
SELECT
    clasificacion,
    COUNT(*) AS num_rutas
FROM rutas_clasificadas
GROUP BY clasificacion
ORDER BY num_rutas DESC;



#rutas a optimizar


WITH rutas AS (
    SELECT
        COALESCE(NULLIF(origin, ''), adep)      AS aeropuerto_origen,
        COALESCE(NULLIF(destination, ''), ades) AS aeropuerto_destino,
        COUNT(*) AS num_vuelos
    FROM iberia_flights
    WHERE
        COALESCE(NULLIF(origin, ''), adep) IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
        AND COALESCE(NULLIF(origin, ''), adep)      != ''
        AND COALESCE(NULLIF(destination, ''), ades) != ''
    GROUP BY aeropuerto_origen, aeropuerto_destino
),
retrasos AS (
    SELECT
        APT_ICAO,
        AVG(DLY_APT_ARR_1) AS retraso_medio
    FROM airport_delays
    WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
    GROUP BY APT_ICAO
)
SELECT
    r.aeropuerto_origen,
    r.aeropuerto_destino,
    r.num_vuelos
FROM rutas r
LEFT JOIN retrasos d ON d.APT_ICAO = r.aeropuerto_origen
WHERE d.retraso_medio > 1200
AND r.num_vuelos > 500
ORDER BY r.num_vuelos DESC
LIMIT 5;

# tabla coordenadas para visualización

CREATE TABLE coordenadas_aeropuertos (
    icao VARCHAR(4) PRIMARY KEY,
    nombre VARCHAR(50),
    latitud DECIMAL(6,4),
    longitud DECIMAL(7,4)
);

INSERT INTO coordenadas_aeropuertos VALUES
('EGLL', 'Londres Heathrow', 51.4775, -0.4614),
('LPPT', 'Lisboa',           38.7813, -9.1359),
('LEMD', 'Madrid Barajas',   40.4719, -3.5626);


#adaptado optimizadas

WITH rutas AS (
    SELECT
        COALESCE(NULLIF(origin, ''), adep)      AS aeropuerto_origen,
        COALESCE(NULLIF(destination, ''), ades) AS aeropuerto_destino,
        COUNT(*) AS num_vuelos
    FROM iberia_flights
    WHERE
        COALESCE(NULLIF(origin, ''), adep) IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
        AND COALESCE(NULLIF(origin, ''), adep)      != ''
        AND COALESCE(NULLIF(destination, ''), ades) != ''
    GROUP BY aeropuerto_origen, aeropuerto_destino
),
retrasos AS (
    SELECT
        APT_ICAO,
        AVG(DLY_APT_ARR_1) AS retraso_medio
    FROM airport_delays
    WHERE APT_ICAO IN ('EHAM','EGLL','LPPT','EGKK','LGAV')
    GROUP BY APT_ICAO
)
SELECT
    r.aeropuerto_origen,
    r.aeropuerto_destino,
    r.num_vuelos,
    co.latitud   AS lat_origen,
    co.longitud  AS lon_origen,
    cd.latitud   AS lat_destino,
    cd.longitud  AS lon_destino
FROM rutas r
LEFT JOIN retrasos d  ON d.APT_ICAO  = r.aeropuerto_origen
LEFT JOIN coordenadas_aeropuertos co ON co.icao = r.aeropuerto_origen
LEFT JOIN coordenadas_aeropuertos cd ON cd.icao = r.aeropuerto_destino
WHERE d.retraso_medio > 1200
AND r.num_vuelos > 500
ORDER BY r.num_vuelos DESC
LIMIT 5;



#query mapa

SELECT 
'EGLL' AS aeropuerto, 
51.4775 AS latitud, 
-0.4614 AS longitud, 
1 AS orden, 
3359 AS num_vuelos, 
'EGLL-LEMD' AS ruta
UNION ALL
SELECT 
'LEMD', 
40.4719, 
-3.5626, 
2, 
3359, 
'EGLL-LEMD'
UNION ALL
SELECT 
'LPPT', 
38.7813, 
-9.1359, 
1, 
1073, 
'LPPT-LEMD'
UNION ALL
SELECT 
'LEMD', 
40.4719, 
-3.5626, 
2, 
1073, 
'LPPT-LEMD';