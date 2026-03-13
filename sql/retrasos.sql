
#top5 aeropuertos con. más retrasos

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


#retrasos por causa identificadas (meteorológicas, capacidad, gestión ATC)

SELECT
SUM(DLY_APT_ARR_W_1) AS meteo,
SUM(DLY_APT_ARR_C_1) AS capacidad,
SUM(DLY_APT_ARR_G_1) AS gestion_ATC
FROM airport_delays;


#retrasos por mes

SELECT
MONTH_NUM,
AVG(DLY_APT_ARR_1) AS retraso_promedio
FROM airport_delays
GROUP BY MONTH_NUM
ORDER BY MONTH_NUM;


#Coste estimado retrasos: Eurocontrol usa aprox 102€/minuto

SELECT
APT_ICAO,
SUM(DLY_APT_ARR_1) * 102 AS coste_estimado
FROM airport_delays
GROUP BY APT_ICAO
ORDER BY coste_estimado DESC
LIMIT 5;



