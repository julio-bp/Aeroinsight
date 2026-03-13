
# rutas iberia

SELECT
`Source airport` AS origin,
`Destination airport` AS destination
FROM iberia_routes
WHERE `Source airport` IS NOT NULL
AND `Destination airport` IS NOT NULL
AND `Source airport` != ''
AND `Destination airport` != '';


#rutas totales incluso con el histórico

SELECT
COUNT(*) AS total_rutas
FROM iberia_routes
WHERE `Source airport` IS NOT NULL
AND `Destination airport` IS NOT NULL;


#num total de rutas reales operadas en el flights de 2024

SELECT
COUNT(DISTINCT origin, destination) AS total_rutas
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
AND origin != ''
AND destination != '';


#num vuelos operados por ruta

SELECT
r.`Source airport` AS origin_iata,
r.`Destination airport` AS destination_iata,
COUNT(f.id) AS vuelos_operados
FROM iberia_routes r
JOIN airports a1
ON r.`Source airport` = a1.IATA
JOIN airports a2
ON r.`Destination airport` = a2.IATA
LEFT JOIN iberia_flights f
ON a1.ICAO = f.origin
AND a2.ICAO = f.destination
GROUP BY
r.`Source airport`,
r.`Destination airport`
ORDER BY vuelos_operados DESC;



#duración media por ruta

SELECT
origin,
destination,
AVG(duracion_min) AS duracion_media,
COUNT(*) AS vuelos
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin, destination
ORDER BY duracion_media DESC;




#duración media por mes y ruta

SELECT
origin,
destination,
MONTH(dof) AS mes,
AVG(duracion_min) AS duracion_media
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin, destination, mes
ORDER BY origin, destination, mes;


#duración por modelo de avión

SELECT
model,
AVG(duracion_min) AS duracion_media,
COUNT(*) AS vuelos
FROM iberia_flights
GROUP BY model
ORDER BY duracion_media DESC;


#frecuencia por rutas

SELECT
origin,
destination,
COUNT(*) AS frecuencia
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin, destination
ORDER BY frecuencia DESC;

