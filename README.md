# ⚽ DataProject: Proyecto Final - FOOTBALL ANALYTICS (De la Carga al Dashboard)

## 📌 Objetivo del proyecto
El objetivo de este Trabajo Final de Máster es diseñar e implementar un flujo de trabajo de datos completo de todos los modulos realizados, aplicado a la analítica deportiva. Utilizando datos detallados de las 5 grandes ligas europeas, resultados de equipos y jugadores internacionales, el proyecto abarca la extracción, limpieza, modelado relacional y visualización interactiva.

Resumen:
* Construir una base de datos limpia y optimizada para consultas analíticas. (DataProject Proyecto Final.ipynb)
* Desarrollar un modelo relacional y que permita gestionar querys en PostgreSQL (Backup_Proyecto_Final.sql) (Script de Creación.sql)
* Calcular e interpretar métricas avanzadas. (Proyecto_Final.pbix)
* Desarrollar una herramienta de Business Intelligence que permita hacer scouting de jugadores y evaluar la eficiencia goleadora real vs. esperada de los equipos. (Proyecto_Final.pbix)

---

#
#
## 📁 Estructura del repositorio

```text
📁 Proyecto_Final/
├── 📁 data/
│   ├── 📁 raw/               # Datasets originales sin procesar
│   │   ├── appearances.csv
│   │   ├── games.csv
│   │   ├── leagues.csv
│   │   ├── players.csv
│   │   ├── results.csv
│   │   ├── shots.csv
│   │   ├── teams.csv
│   │   └── teamstats.csv
│   └── 📁 processed/         # Datasets limpios listos para SQL
│       ├── appearances_clean.csv
│       ├── games_clean.csv
│       ├── leagues_clean.csv
│       ├── players_clean.csv
│       ├── results_clean.csv
│       ├── shots_clean.csv
│       ├── teams_clean.csv
│       └── teamstats_clean.csv
├── 📁 notebooks/             # Scripts de limpieza (Python/Pandas)
    └── DataProject Proyecto Final.ipynb
    └──📜 Script de Creación.sql # Script para crear el modelo relacional
    └──🗄️ Backup_Proyecto_Final.sql # Backup de la BBDD en PostgreSQL
    └──📊 Proyecto_Final.pbix    # Dashboard interactivo con el modelo semántico
    └──📖 README.md              # Documentación del proyecto
```

---

#
#
## 📊 Conjuntos de datos utilizados

El proyecto integra múltiples fuentes de datos estructurados para crear un modelo relacional:

* **Tablas Maestras (Catálogos):** `leagues.csv`, `teams.csv`, `players.csv`. Contienen la información descriptiva y los identificadores únicos (IDs).
* **`games.csv`:** Registro a nivel de partido (equipos, fechas, probabilidades de victoria).
* **`teamstats.csv`:** Estadísticas agregadas por equipo en cada partido (Goles, xG, Tiros, Tarjetas, PPDA).
* **`appearances.csv`:** Rendimiento individual de cada jugador por partido (Minutos jugados, Asistencias, xGChain).
* **`shots.csv`:** La tabla de mayor granularidad. Registra cada tiro realizado, sus coordenadas (X, Y), la parte del cuerpo utilizada y el resultado final (Gol, Parada, Fuera, Etc..)
* **`results.csv`:** Dataset independiente con el registro histórico de partidos.

---

#
#
## 🛠️ Herramientas utilizadas
* **Python:** Pandas, NumPy, Matplotlib, Seaborn (Procesamiento y EDA).
* **Base de Datos:** PostgreSQL y DBeaver (Almacenamiento y creación de esquemas).
* **Business Intelligence:** Power BI (Modelado de datos, DAX y Visualización).

---

#
#
## 🚀 Fases y Desarrollo del Proyecto

### Fase 1: Análisis Exploratorio y Limpieza de Datos (Python)
A través de un cuaderno de Jupyter, realicé un procesamiento profundo de los datos crudos para garantizar la calidad antes de la ingesta en la base de datos:

1. **Tratamiento de Nulos basado en Negocio:**
   * En `shots.csv`, se imputaron los valores nulos de `assisterID` con `0` (indicando tiros sin asistencia previa) para mantener la consistencia numérica.
   * En `teamstats.csv`, se corrigieron los valores nulos en columnas de conteo como `yellowCards`, rellenándolos con `0`.

2. **Gestión de campos date - fechas:**
   * Extracción de `year`, `month` y `day_of_week` a partir de las columnas de fechas para facilitar los filtros de estacionalidad en Power BI.

3. **Optimización y Reducción de Dimensionalidad:**
   * Eliminación masiva de columnas correspondientes a cuotas de casas de apuestas (Bet365, Bwin, Etc..) en la tabla `games`, reduciendo el peso del dataset a la mitad y enfocando el modelo puramente en el rendimiento deportivo.

4. **Normalización de Textos (Prevención de errores de codificación):**
   * Desarrollo de la función `sanear_dataframe` para aplicar normalización NFD, eliminando tildes y caracteres no ASCII de todos los campos de texto. Esto garantizó una migración a PostgreSQL sin fallos de código.

5. **Integridad de referencias:**
   * Deduplicación de tablas de catálogos y generación de índices únicos (`resultID`) para la tabla de resultados históricos.

#
#
### Fase 2: Modelado de Datos (PostgreSQL)
Los datos limpios se cargaron en un motor relacional siguiendo las buenas practica etructuración de datos:

* **Diseño de Modelo:** * Se crearon tablas dimensionales sin dependencias (`leagues`, `players`, `teams`).
  * Se crearon tablas de hechos con niveles de granularidad descendente (`games` -> `teamstats`/`appearances` -> `shots`).
* **Script SQL:** Generación de un script SQL automatizado con cláusulas `DROP TABLE IF EXISTS CASCADE` para asegurar ejecuciones limpias, definiendo estrictamente las `PRIMARY KEY` y `FOREIGN KEY` para garantizar que no existan registros huérfanos.

#
#
### Fase 3: Business Intelligence e Insights (Power BI)
La base de datos se conectó mediante el conector nativo de PostgreSQL en Power BI, donde se desarrolló la capa semántica y visual:

1. **Modelado en Power Query y Vista de Modelo:** * Limpieza de consultas residuales y establecimiento manual de relaciones activas e inactivas.
   * Corrección de contextos de filtro (conectando correctamente la tabla dimensional de jugadores con la tabla de hechos de tiros mediante el `shooterID`).

2. **Desarrollo de Medidas DAX para los datos de Jugadores desde `appearances` y equipos desde `teamstats` :**
   * **Rendimiento Ofensivo:** Creación de medidas como `Diferencia xG` (`[Total Goles] - [Total xG]`) para evaluar el rendimiento frente a la estadística esperada.

Diferencia xG = [Total Goles] - [Total xG]

Total Goles = SUM('public teamstats'[goals])

Total xG = SUM('public teamstats'[xGoals])

   * **Cálculos condicionales:** Uso de `CALCULATE` y `COUNTROWS` para aislar métricas específicas, como contar únicamente los tiros del filtro en el "Campo posicional" para obtener el % de datos.
  
 % Resultado Tiro = 
VAR TirosSeleccionados = COUNTROWS('public shots')
VAR TotalTiros = CALCULATE(
    COUNTROWS('public shots'), 
    REMOVEFILTERS('public shots'[shotResult])
)
RETURN
DIVIDE(TirosSeleccionados, TotalTiros, 0)

   * **Tasa de conversión:** Creación de Índices de eficiencia para evaluar la estadistica de precisión en Tiros y Pases Clave.

Tasa Conversion % = DIVIDE([Total Goles], SUM('public teamstats'[shots]), 0)

Tasa Conversion Pases Clave = 
VAR TotalAsistencias = SUM('public appearances'[assists])
VAR TotalPasesClave = SUM('public appearances'[keyPasses])
RETURN
DIVIDE(TotalAsistencias, TotalPasesClave, 0)

1. **Diseño de Interacciones Visuales:**
   * Configuración personalizada de la interacción entre gráficos, modificando el comportamiento por defecto de "Resaltado cruzado" a "Filtrado cruzado" para permitir un análisis tipo radiografía perfecto en los perfiles individuales de cada jugador.

   * 

---

#
#
## 📌 Conclusiones
Este pipeline demuestra que el tratamiento de los datos en Python y un modelo relacional bien estructurado en SQL son fundamentales antes de intentar extraer valor en Power BI. 

El cuadro de mando resultante no es un simple resumen estadístico, sino una **herramienta funcional de scouting** donde podemos explorar lo datos desde diferentes niveles Ligas, Equipos, hasta llegar a Jugadores destacados, y que permite identificar los siguientes KPI, entre otros:

* **Qué equipos / jugadores superan sus expectativas matemáticas (xG) y tienen una mayor efectividad en sus diparos y pases, rendimiento crucial para obtener resultados ganadores.
* **Evaluar su estilo de juego basandonos en las evoluciones temporales y volumen de sanciones recibidas como Tarjetas y Faltas.
* **Identificar tendencias destacables en rendimientos que nos permita hacer un ejercicio predictivo en ventanas de fichajes. Que permita reforzar los puntos de mejora de un plantilla.
* **Desde qué zonas del campo son más efectivos y donde menos. Para cubrir las necesidad actuales de nuestro equipo.
* **Cuales son sus principales herramientas para hacer gol, RightFoot, LeftFoot, Head y OtherPart. Sirve para concretar que tipo de goleador estamos en dissposición de fichar, un jugador de remate, zurdo, diestro, aereo, Etc..

#
#

## 📊 Análisis Ejecutivo de Rendimiento

**Fase 1: Análisis Macro (Ligas y Equipos)**
Basándonos en las 2 temporadas más recientes cargadas en la base de datos, en la primera capa de análisis (correspondiente al año natural completo) encontramos un despunte significativo en la **Bundesliga, Serie A y Ligue 1** en cuanto a la Diferencia de Goles vs. *Expected Goals* (xG) y eficiencia goleadora. 

Al profundizar en la siguiente capa del informe por competiciones, extraemos las siguientes conclusiones:
* **Bundesliga:** Destacan el **Bayern Múnich** y el **Borussia Dortmund**, ambos con un acumulado de xG superior a 100, una diferencia de xG positiva y una eficiencia *Top* en su respectivo cuadro.
* **Serie A:** Resaltan el **Atalanta** y el **Inter de Milán**, situándose en el *Top 5* de xG acumulado. De este *Top 5*, descartamos en primera instancia a la Juventus, AC Milan y Roma, ya que su diferencia entre goles reales y esperados es negativa o marginal. Por tanto, es poco probable encontrar en ellos perfiles con una definición diferencial en el juego. Estos equipos quedan relegados a un segundo plano (como *back-up* para un posible filtrado posterior), al presentar un porcentaje de eficiencia inferior a los clubes en los que pondremos el foco.
* **Ligue 1:** Encontramos al **PSG** como dominador indiscutible. Sin embargo, al analizar con más detalle, observamos que el **Lille** presenta una diferencia destacable entre goles materializados vs. esperados, mostrando una clara tendencia al alza en su eficiencia, por lo que lo tendremos en estricta consideración.

**Fase 2: Análisis Micro (*Scouting* de Jugadores)**
En la vista de detalle de jugadores, pondremos el foco en los 6 equipos previamente identificados. Nos centraremos en la última temporada disponible (2020) para evaluar su volumen goleador y su nivel de diferenciación en el *scatter plot* (gráfico de dispersión) que relaciona xG y Goles.


### 🇩🇪 Bayern Múnich
* **Robert Lewandowski (FW):** Se sitúa ligeramente por encima de la línea de tendencia. Perfil de rematador de área (30% de sus goles). Tasa de conversión de pases clave en asistencias del 22%. Distribución de golpeo: diestra (78%), zurda (10%) y cabeza (12%). Disciplina: 4 amarillas, 0 rojas.
* **Jamal Musiala (AMC):** Muestra la mayor destacabilidad en la gráfica respecto a lo esperado. Goleador desde el balcón del área (23%). Tasa de conversión de pases clave del 11%. Distribución de golpeo: diestra (67%), zurda (17%) y cabeza (17%). Disciplina: 0 amarillas, 0 rojas.

### 🇩🇪 Borussia Dortmund
* **Erling Haaland (FW):** Altamente destacable en la gráfica de dispersión en relación con su equipo. Goleador de área interior (29%). Tasa de conversión de pases clave del 22%. Distribución de golpeo: dominante con la zurda (89%), diestra (7%) y cabeza (4%). Disciplina: 2 amarillas, 0 rojas.
* **Jadon Sancho (AMC):** Goleador de área interior (15%). Tasa de conversión de pases clave del 16%. Distribución de golpeo: 100% diestro. Disciplina: 0 amarillas, 0 rojas.

### 🇮🇹 Atalanta
* **Luis Muriel (AMC):** Perfil altamente destacable en el gráfico de su equipo. Goleador de área interior (26%). Tasa de conversión de pases clave del 17%. Distribución de golpeo: diestra (68%), zurda (32%). Disciplina: 0 amarillas, 0 rojas.
* **Ruslan Malinovskyi (AMC):** Altamente destacable en la métrica. Especialista desde larga distancia/área exterior (12%). Tasa de conversión de pases clave del 15%. Distribución de golpeo: 100% zurdo cerrado. Disciplina: 3 amarillas, 0 rojas.

### 🇮🇹 Inter de Milán
* **Achraf Hakimi (DMR):** Rendimiento excepcional en la gráfica para su posición. Goleador desde el balcón del área (18%). Tasa de conversión de pases clave altísima (22%). Distribución de golpeo: bidiestro con preferencia en finalización zurda (71%) sobre la diestra (29%). Disciplina: 6 amarillas, 0 rojas.

### 🇫🇷 Lille
* **Burak Yılmaz (FW):** Altamente destacable en la comparativa de su plantilla. Goleador desde el balcón del área (24%). Tasa de conversión de pases clave del 17%. Distribución de golpeo: diestra (81%), zurda (13%) y cabeza (6%). Disciplina: 6 amarillas, 0 rojas.
* **Yusuf Yazıcı (AMC):** Rendimiento destacable. Goleador de área interior (16%). Tasa de conversión de pases clave del 11%. Distribución de golpeo muy equilibrada: zurda (57%), diestra (43%). Disciplina: 1 amarilla, 0 rojas.

### 🇫🇷 Paris Saint-Germain (PSG)
* **Kylian Mbappé (AMC):** Perfil altamente destacable. Goleador letal desde el balcón del área (27%). Gran generador con una tasa de conversión de pases clave del 21%. Distribución de golpeo: diestra (69%), zurda (31%). Disciplina: 5 amarillas, 0 rojas.
* **Moise Kean (AML):** Destacable en relación xG/Goles. Goleador puramente interior de área (28%). Perfil exclusivamente finalizador (tasa de pases clave del 0%). Distribución de golpeo: diestra (80%), cabeza (13%) y zurda (7%). Disciplina: 4 amarillas, 0 rojas.


### 📋 Resumen de Datos Micro: Scouting de Jugadores (Temp. 2020)

| Jugador | Equipo | Pos. | Zona Finalización (Goles) | Tasa Conv. Pases Clave | Perfil de Golpeo (D / Z / C) | Disciplina (TA / TR) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Robert Lewandowski** | Bayern Múnich | FW | Remate área (30%) | 22% | 78% D / 10% Z / 12% C | 4 🟨 / 0 🟥 |
| **Jamal Musiala** | Bayern Múnich | AMC | Balcón área (23%) | 11% | 67% D / 17% Z / 17% C | 0 🟨 / 0 🟥 |
| **Erling Haaland** | Bor. Dortmund | FW | Área interior (29%) | 22% | 7% D / 89% Z / 4% C | 2 🟨 / 0 🟥 |
| **Jadon Sancho** | Bor. Dortmund | AMC | Área interior (15%) | 16% | 100% D / 0% Z / 0% C | 0 🟨 / 0 🟥 |
| **Luis Muriel** | Atalanta | AMC | Área interior (26%) | 17% | 68% D / 32% Z / 0% C | 0 🟨 / 0 🟥 |
| **Ruslan Malinovskyi**| Atalanta | AMC | Larga dist. / Ext. (12%) | 15% | 0% D / 100% Z / 0% C | 3 🟨 / 0 🟥 |
| **Achraf Hakimi** | Inter Milán | DMR | Balcón área (18%) | 22% | 29% D / 71% Z / 0% C | 6 🟨 / 0 🟥 |
| **Burak Yılmaz** | Lille | FW | Balcón área (24%) | 17% | 81% D / 13% Z / 6% C | 6 🟨 / 0 🟥 |
| **Yusuf Yazıcı** | Lille | AMC | Área interior (16%) | 11% | 43% D / 57% Z / 0% C | 1 🟨 / 0 🟥 |
| **Kylian Mbappé** | PSG | AMC | Balcón área (27%) | 21% | 69% D / 31% Z / 0% C | 5 🟨 / 0 🟥 |
| **Moise Kean** | PSG | AML | Interior área (28%) | 0% | 80% D / 7% Z / 13% C | 4 🟨 / 0 🟥 |

*(Notas: D = Diestra, Z = Zurda, C = Cabeza. TA = Tarjetas Amarillas, TR = Tarjetas Rojas)*

### 📌 Nota Metodológica: Ausencia de Lionel Messi y Cristiano Ronaldo
Es importante destacar que la ausencia de perfiles históricamente dominantes como Lionel Messi (FC Barcelona) o Cristiano Ronaldo (Juventus) en este scouting final no es casual, sino el resultado directo de la metodología de embudo aplicada en el análisis:

1. **El caso de Lionel Messi (FC Barcelona):** En la Fase 1 del análisis macro, el foco se redujo a las tres competiciones que mostraron un despunte colectivo más significativo en el diferencial de xG y eficiencia (Bundesliga, Serie A y Ligue 1). Al no destacar La Liga globalmente bajo estos parámetros específicos en la temporada 2020, sus equipos y jugadores quedaron fuera del embudo principal de este caso de estudio.
2. **El caso de Cristiano Ronaldo (Juventus):** Aunque la Serie A sí pasó el primer corte, en el filtrado por equipos se descartó explícitamente a la Juventus. Como se menciona en el informe, el equipo turinés presentó un diferencial negativo o marginal entre goles reales y esperados colectivos, situándose por debajo del umbral de eficiencia requerido para que sus jugadores formaran parte de la fase micro de este *scouting*.

*Conclusión:* El modelo premia la eficiencia contextual y el sobredesempeño colectivo antes de evaluar las individualidades, garantizando que los hallazgos estén respaldados por un entorno de equipo óptimo.

#
#

## 🎯 Conclusiones Finales y Propuesta de Perfiles Tácticos

La aplicación de este modelo de Scouting de Datos demuestra que cruzar métricas avanzadas (Diferencial de xG, Tasa de Conversión y Zonas de Tiro) permite identificar talento con mucha más precisión analítica que la simple tabla de goleadores. 

Como aplicación práctica para la Dirección, proponemos la siguiente clasificación de perfiles:

### 1. Atacantes Totales (Alto Volumen y Generación)
Perfiles que combinan una finalización de élite con una alta capacidad para generar ocasiones (pases clave) para sus compañeros.
* **Kylian Mbappé (PSG):** Atacante letal desde el balcón del área (27%) con una altísima tasa de conversión de pases clave (21%). Genera y finaliza con la misma eficiencia.
* **Erling Haaland (Bor. Dortmund):** Dominio abrumador con la pierna zurda (89%) y máxima letalidad en el área interior (29%). Volumen goleador y creación (22% en pases clave) sobresalientes.

### 2. Finalizadores de Alta Eficiencia (Sobredesempeño xG)
Jugadores que destacan por materializar ocasiones por encima de la expectativa matemática (*Expected Goals*) generada.
* **Jamal Musiala (Bayern Múnich):** Presenta la mayor desviación estadística positiva sobre su xG esperado de todo el informe. Perfil altamente eficiente y disciplinado (0 tarjetas).
* **Robert Lewandowski (Bayern Múnich) y Luis Muriel (Atalanta):** Rematadores de área interior implacables. Lewandowski se posiciona sistemáticamente por encima de la línea de tendencia de xG, mientras que Muriel muestra una altísima efectividad bidiestra (68% D / 32% Z).

### 3. Creadores y Anomalías Posicionales
Perfiles con un rol clave en la distribución y definición desde posiciones teóricamente menos ofensivas.
* **Achraf Hakimi (Inter Milán):** Anomalía estadística absoluta en el *dashboard*. Un perfil exterior (DMR) que finaliza con métricas de mediapunta (18% de goles desde el balcón del área, 22% de conversión de pases clave y 71% de finalización zurda).
* **Jadon Sancho (Bor. Dortmund) y Yusuf Yazıcı (Lille):** Destacan como generadores. Sancho como un creador de área interior 100% diestro, y Yazıcı con un perfil de golpeo muy equilibrado y difícil de predecir para las defensas (57% Z / 43% D).

### 4. Especialistas de Zona y Golpeo
Perfiles tácticos muy específicos, ideales para atacar estructuras defensivas concretas en función de la zona de tiro.
* **Ruslan Malinovskyi (Atalanta):** El especialista exterior. Solución basada en datos contra bloques bajos defensivos gracias a su eficiencia desde larga distancia (12%) y dominio total del golpeo zurdo (100%).
* **Moise Kean (PSG) y Burak Yılmaz (Lille):** Kean aporta una fortísima presencia en el interior del área (28%) y juego aéreo (13%) como finalizador puro (0% pases clave). Yılmaz, en contraste, domina el balcón del área con un perfil altamente diestro (81%).

### 💡 Cierre Analítico
El modelo desarrollado confirma que basar las decisiones de scouting en métricas paramétricas (rendimiento sobre el xG, zonas de tiro, tasa de conversión y perfil de golpeo) permite a los clubes encontrar la pieza táctica exacta que requiere su sistema, eliminando sesgos subjetivos en el análisis de jugadores.

#
#
---
 Autor y Agradecimientos

Rodrigo Higuera Brito | ThePower student | Data analyst | Team leader of reporting
#
•	GitHub - https://github.com/Rodrax13

•	LinkedIn - https://www.linkedin.com/in/rodrigo-higuera-brito/

#
#
## ¡MUCHA GRACIAS!