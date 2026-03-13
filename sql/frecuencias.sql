
#num de vuelos por origen/base operativa

SELECT
origin AS base_operativa,
COUNT(*) AS vuelos_salida
FROM iberia_flights
WHERE origin IS NOT NULL
GROUP BY origin
ORDER BY vuelos_salida DESC;alter


#frecuencia por destino

SELECT
origin,
destination,
COUNT(*) AS frecuencia
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin, destination
ORDER BY frecuencia DESC
LIMIT 20;


#num de vuelos por hora

SELECT
HOUR(first_seen) AS hora,
COUNT(*) AS vuelos
FROM iberia_flights
GROUP BY HOUR(first_seen)
ORDER BY hora;



#rutas con menos frecuencia (menor de 10)

SELECT
origin,
destination,
COUNT(*) AS frecuencia
FROM iberia_flights
WHERE origin IS NOT NULL
AND destination IS NOT NULL
GROUP BY origin, destination
HAVING frecuencia < 10
ORDER BY frecuencia ASC;



