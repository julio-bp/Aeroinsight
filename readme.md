
# Auditoria de Rutas Iberia
 
Proyecto de analisis de datos desarrollado en el bootcamp. El objetivo es identificar que rutas de Iberia tienen mayor exposicion al riesgo operacional por retrasos en aeropuertos europeos, y clasificarlas en categorias de accion prioritaria.
 
---
 
## Objetivo
 
Transformar datos de vuelos en decisiones concretas sobre que rutas **optimizar, mantener o revisar**, aplicando una metodologia de auditoria basada en **volumen operativo** y **retraso acumulado por aeropuerto**.
 
El analisis responde a cuatro preguntas:
 
- Como opera Iberia en el mercado espanol y europeo?
- Que rutas concentran mayor actividad?
- Donde se generan mas retrasos?
- Que rutas debe Iberia optimizar, mantener o revisar?
 
---
 
## Fuentes de datos
 
**iberia_flights.csv** — OpenSky Network via Kaggle. Vuelos operados por Iberia en 2024. Contiene origen, destino, aeropuerto de salida y llegada, duracion y timestamps.
https://www.kaggle.com/datasets/samithsachidanandan/european-flight-list-2022-to-2024
 
**airport_delays.csv** — Eurocontrol / ANS Performance. Retrasos por aeropuerto europeo, desglosados por tipo: network, aerolinea y aeropuerto. Datos diarios con minutos de retraso acumulados.
https://ansperformance.eu/data/
 
**Ministerio_Transportes_2024.xlsx** — Ministerio de Transportes de Espana. Ranking de aerolineas en el mercado espanol 2024 con cuota de mercado y pasajeros por mes.
https://www.transportes.gob.es/aviacion-civil/estudios-y-publicaciones/estadisticas-del-sector/informes-del-transporte-aereo-en-espana-2024
 
**routes.csv** — Kaggle. Catalogo de rutas registradas por aerolinea. Incluye rutas historicas, estacionales y codeshare.
https://www.kaggle.com/datasets/ahmadrafiee/airports-airlines-planes-and-routes-update-2024
 
---
 
## Nota sobre los datos
 
El dataset `iberia_flights` presenta **nulos en los campos de origen y destino, nunca en ambos a la vez**. Para recuperar el valor cuando uno de los dos esta vacio se usa el campo alternativo del plan de vuelo. Tras la limpieza, **267 vuelos fueron descartados** por no poder recuperar ninguno de los dos extremos de la ruta.
 
La diferencia entre las **800 rutas registradas** en `routes` y las **268 rutas operadas** en `iberia_flights` se debe a que el primer dataset incluye rutas historicas, estacionales y codeshare que no se operaron en el periodo analizado.
 
---
 
## Tecnologias utilizadas
 
- **Python** — limpieza y preparacion inicial de los datos
- **MySQL / MySQL Workbench** — estructuracion de tablas, consultas y generacion de metricas de negocio
- **Tableau Public** — visualizacion y dashboard interactivo
 
---
 
## Estructura del proyecto
 
El analisis sigue el mismo orden que la presentacion:
 
**01 - Contexto del proyecto**
Definicion del objetivo, herramientas utilizadas y datasets empleados.
 
**02 - Contexto de mercado**
Posicion de Iberia en el mercado aereo espanol segun datos del Ministerio de Transportes 2024. Iberia ocupa el **tercer puesto** con un **6,9% de cuota de mercado** y mas de **11 millones de pasajeros** en el periodo analizado.
 
**03 - Operativa diaria de Iberia**
Analisis de como opera Iberia cada dia: hubs principales (Madrid y Barcelona), top 3 paises (Espana, Italia, Francia), distribucion horaria de vuelos con pico entre las 10 y las 12 horas, y estacionalidad mensual.
 
**04 - Analisis de rutas y frecuencias**
Volumen total de rutas operadas y ranking de rutas por frecuencia de vuelos. Las rutas con mayor actividad son las que conectan Madrid con Barcelona, Paris y Londres.
 
**05 - Aeropuertos y retrasos**
Identificacion de los **5 aeropuertos europeos** donde opera Iberia con mayor retraso acumulado. Se incluye una clasificacion de las causas de retraso por aeropuerto: **network, aerolinea y aeropuerto**.
 
**05 - Matriz de rutas: metodologia**
Explicacion del proceso de clasificacion en cuatro pasos: universo total de rutas, filtro de riesgo por aeropuertos criticos, doble criterio de evaluacion y clasificacion final.
 
**05 - Matriz de rutas: clasificacion**
Resultado de la clasificacion con las cuatro categorias de accion y las rutas asignadas a cada una.
 
**06 - Rutas a optimizar**
Detalle de las dos rutas identificadas como prioritarias con su causa principal de retraso y mapa de ubicacion.
 
**07 - Conclusiones y recomendaciones**
Hallazgos principales y proximos pasos del analisis.
 
---
 
## Metodologia de clasificacion
 
El analisis filtra unicamente las rutas cuyo **aeropuerto de origen** es uno de los 5 aeropuertos con mayor retraso acumulado donde opera Iberia: EHAM (Amsterdam Schiphol), EGLL (Londres Heathrow), LPPT (Lisboa), EGKK (Londres Gatwick) y LGAV (Atenas).
 
La razon de filtrar por **origen y no por destino** es que los retrasos en el aeropuerto de salida afectan directamente a la operativa de Iberia: el avion no puede despegar a tiempo, lo que genera efecto domino en el resto de rotaciones de la flota. Los retrasos en destino son un problema del aeropuerto receptor, no de la ruta de salida de Iberia.
 
Cada ruta se evalua con dos variables. **Volumen**: numero de vuelos operados en la ruta, con umbral fijado en 500 vuelos. **Riesgo**: retraso medio acumulado del aeropuerto de origen, con umbral fijado en 1.200 minutos.
 
Las combinaciones de estos dos criterios dan lugar a cuatro categorias:
 
**OPTIMIZAR** — alto volumen y alto retraso. Accion inmediata prioritaria.
**REVISAR** — bajo volumen y alto retraso. Monitorizacion activa.
**MANTENER** — alto volumen y bajo retraso. Vigilancia periodica.
**SECUNDARIA** — bajo volumen y bajo retraso. Baja prioridad.
 
---
 
## Resultados
 
De las 268 rutas operadas por Iberia, **6 estan expuestas a los 5 aeropuertos criticos**. La clasificacion resultante es: 2 rutas a optimizar, 3 a revisar, 0 a mantener y 0 secundarias.
 
El resultado de 0 rutas en MANTENER y SECUNDARIA es coherente con la metodologia: al filtrar exclusivamente por los aeropuertos mas problematicos de Europa, es practicamente imposible encontrar rutas de bajo riesgo en ese subconjunto.
 
Las **dos rutas a optimizar** son EGLL-LEMD (Heathrow-Madrid, 3.359 vuelos, causa principal: network) y LPPT-LEMD (Lisboa-Madrid, 1.073 vuelos, causa principal: aeropuerto y network).
 
Las **tres rutas a revisar** son EHAM-LEMD (Amsterdam, 386 vuelos), EGKK-LEMD (Gatwick, 261 vuelos) y LGAV-LEMD (Atenas, 243 vuelos).
 
---
 
## Conclusiones
 
La red de Iberia tiene una **exposicion al riesgo concentrada y localizada**. Solo 6 de 268 rutas estan directamente expuestas a los 5 aeropuertos europeos mas problematicos. El problema es acotado y abordable.
 
**EGLL-LEMD (Heathrow-Barajas) es la ruta mas critica**. Con 3.359 vuelos y Heathrow como uno de los aeropuertos mas congestionados de Europa, cualquier minuto de retraso se multiplica por miles de operaciones y afecta a toda la cadena de rotaciones de la flota.
 
**LPPT-LEMD (Lisboa-Madrid)** tiene el peor ratio de retraso por vuelo (4,20 minutos de media) pero es la segunda ruta mas operada. Iberia esta absorbiendo el impacto correctamente, aunque conviene mantenerla bajo vigilancia si el volumen crece.
 
**Amsterdam y Gatwick representan un riesgo latente**. Poco volumen hoy, pero si Iberia incrementa frecuencias en estas rutas, el riesgo escalaria rapidamente dado el alto retraso acumulado en ambos aeropuertos.
 
---
 
## Proximos pasos
 
**Modelo de monitorizacion continua**
La metodologia construida es replicable. Si Iberia incorpora nuevas rutas, basta con actualizar los datos y ejecutar las mismas consultas para clasificarlas automaticamente. El modelo no cambia, solo cambian los datos de entrada.
 
**Umbrales estadisticos**
Los umbrales actuales se han fijado sobre los datos de 2024. Con datos historicos de 3 a 5 anos se podrian calcular umbrales basados en percentiles reales, lo que haria la clasificacion mas robusta y menos dependiente de decisiones manuales.
 
**Coste economico del retraso**
IATA estima un coste medio de 102 euros por minuto de retraso de una aeronave. Incorporar esta variable permitiria priorizar rutas por impacto economico real, no solo por volumen de vuelos.
 
**Datos de puntualidad por vuelo**
El dataset actual mide retrasos por aeropuerto, no por vuelo ni por aerolinea. Incorporar datos de puntualidad especificos de Iberia permitiria separar el retraso imputable a la aerolinea del retraso estructural del aeropuerto.
 
**Extension a toda la red**
El analisis cubre los 5 aeropuertos criticos europeos. El siguiente paso es aplicar la misma logica a los 268 destinos de Iberia, convirtiendo la auditoria puntual en una herramienta de gestion de red completa.
 
**Alertas tempranas en tiempo real**
Con acceso a datos ATFM en tiempo real, el modelo podria funcionar como sistema de alerta: si un aeropuerto supera su umbral historico de retraso, se activaria automaticamente una revision de las rutas afectadas. Es el salto de analisis descriptivo a analisis operativo.
 
---
 
## Como reproducir el analisis
 
### Requisitos previos
 
Para reproducir este proyecto es necesario tener instalado Python 3.8 o superior, MySQL Server 8.0 o superior con MySQL Workbench, y Tableau Public (version gratuita disponible en public.tableau.com).
 
### Paso 1 — Descarga de datos
 
Descarga los cuatro datasets desde las fuentes indicadas en la seccion de fuentes de datos. Coloca los archivos CSV y XLSX en una carpeta local del proyecto.
 
### Paso 2 — Limpieza de datos con Python
 
Abre el notebook de limpieza incluido en la carpeta `notebooks/` del repositorio. Ejecuta las celdas en orden. El script realiza la limpieza de nulos, normalizacion de campos y exporta los archivos limpios listos para importar en MySQL.
 
### Paso 3 — Carga en MySQL
 
Abre MySQL Workbench y conecta con tu servidor local. Ejecuta el script de creacion de tablas que encontraras en la carpeta `sql/01_crear_tablas.sql`. A continuacion importa cada CSV usando el asistente de importacion de Workbench (boton derecho sobre la tabla, opcion Table Data Import Wizard) o mediante el comando LOAD DATA. Una vez cargados los datos, ejecuta los scripts de consultas en el orden numerado que encontraras en la carpeta `sql/`.
 
### Paso 4 — Visualizacion en Tableau
 
Abre Tableau Public y conecta como fuente de datos cada CSV exportado desde MySQL (los resultados de las consultas principales). El dashboard esta organizado en hojas individuales, una por cada bloque de la presentacion. Para ver el dashboard publicado sin necesidad de instalar nada, accede directamente desde cualquier navegador en public.tableau.com buscando el perfil del autor.
 
### Estructura de carpetas del repositorio
 
`data/` contiene los datasets originales descargados de las fuentes.
`data/clean/` contiene los datasets tras la limpieza con Python.
`notebooks/` contiene el notebook de limpieza y exploracion inicial.
`sql/` contiene los scripts de creacion de tablas y las consultas del analisis.
`presentacion/` contiene el archivo de la presentacion en formato PPTX.
`README.md` es este archivo.


**Julio Beltrán Peirço (2026)**