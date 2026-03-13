

#Top15 aeropuertos origen

SELECT 
origin,
COUNT(*) AS vuelos_salida
FROM iberia_flights
GROUP BY origin
ORDER BY vuelos_salida DESC
LIMIT 15;


#Top15 aeropuertos destino

SELECT 
destination,
COUNT(*) AS vuelos_llegada
FROM iberia_flights
GROUP BY destination
ORDER BY vuelos_llegada DESC
LIMIT 15;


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


#numero de vuelos por mes (numero de mes)

SELECT 
MONTH(dof) AS mes,
COUNT(*) AS vuelos_iberia
FROM iberia_flights
GROUP BY mes
ORDER BY mes;

