CREATE TABLE    Motor_Crashes (
Crash_Date  Date,
Crash_time time,
BOROUGH text,
Zip_Code text, 
LATITUDE NUMERIC, 
LONGITUDE NUMERIC,
Locations text,
ON_STREET_NAME text,
CROSS_STREET_NAME text,
OFF_STREET_NAME text,
NUMBER_OF_PERSONS_INJURED integer,
NUMBER_OF_PERSONS_KILLED integer,
NUMBER_OF_PEDESTRIANS_INJURED integer,
NUMBER_OF_PEDESTRIANS_KILLED integer,
NUMBER_OF_CYCLIST_INJURED integer,
NUMBER_OF_CYCLIST_KILLED integer,
NUMBER_OF_MOTORIST_INJURED integer,
NUMBER_OF_MOTORIST_KILLED integer,
CONTRIBUTING_FACTOR_VEHICLE_1 text,
CONTRIBUTING_FACTOR_VEHICLE_2 text,
CONTRIBUTING_FACTOR_VEHICLE_3 text,
CONTRIBUTING_FACTOR_VEHICLE_4 text,
CONTRIBUTING_FACTOR_VEHICLE_5 text,
COLLISION_ID BIGINT,
VEHICLE_TYPE_CODE_1 text,
VEHICLE_TYPE_CODE_2 text,
VEHICLE_TYPE_CODE_3 text,
VEHICLE_TYPE_CODE_4 text,
VEHICLE_TYPE_CODE_5 text );
select * 
from Motor_Crashes;



CREATE INDEX idx_motor_crashes_COLLISION_ID
ON public.Motor_Crashes (COLLISION_ID);
CLUSTER public.Motor_Crashes
USING idx_motor_crashes_collision_id;


WITH total AS (
    SELECT 
        BOROUGH,
        LATITUDE,
        LONGITUDE,
        ON_STREET_NAME,
        CROSS_STREET_NAME,
        OFF_STREET_NAME
    FROM Motor_Crashes
),

total_2 AS (
    SELECT 
        NULLIF(TRIM(BOROUGH), '') AS BOROUGH,
        LATITUDE,
        LONGITUDE,
        ON_STREET_NAME,
        CROSS_STREET_NAME,
        OFF_STREET_NAME
    FROM total
),

total_3 AS (
    SELECT 
        BOROUGH,
        LATITUDE,
        LONGITUDE,
        NULLIF(TRIM(ON_STREET_NAME), '') AS ON_STREET_NAME,
        CROSS_STREET_NAME,
        OFF_STREET_NAME
    FROM total_2
),

total_4 AS (
    SELECT 
        BOROUGH,
        LATITUDE,
        LONGITUDE,
        ON_STREET_NAME,
        NULLIF(TRIM(CROSS_STREET_NAME), '') AS CROSS_STREET_NAME,
        OFF_STREET_NAME
    FROM total_3
),

total_5 AS (
    SELECT 
        BOROUGH,
        LATITUDE,
        LONGITUDE,
        ON_STREET_NAME,
        CROSS_STREET_NAME,
        NULLIF(TRIM(OFF_STREET_NAME), '') AS OFF_STREET_NAME
    FROM total_4
)

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE BOROUGH IS NULL) AS missing_borough,
    COUNT(*) FILTER (WHERE LATITUDE IS NULL) AS missing_latitude,
    COUNT(*) FILTER (WHERE LONGITUDE IS NULL) AS missing_longitude,
    COUNT(*) FILTER (WHERE ON_STREET_NAME IS NULL) AS missing_on_street,
    COUNT(*) FILTER (WHERE CROSS_STREET_NAME IS NULL) AS missing_cross_street,
    COUNT(*) FILTER (WHERE OFF_STREET_NAME IS NULL) AS missing_off_street
FROM total_5;

SELECT COUNT(*)
FROM Motor_Crashes
WHERE latitude IS NULL
   OR longitude IS NULL;

SELECT DISTINCT VEHICLE_TYPE_CODE_1 AS vehicle_type
FROM Motor_Crashes
WHERE VEHICLE_TYPE_CODE_1 IS NOT NULL

UNION

SELECT DISTINCT VEHICLE_TYPE_CODE_2
FROM Motor_Crashes
WHERE VEHICLE_TYPE_CODE_2 IS NOT NULL

UNION

SELECT DISTINCT VEHICLE_TYPE_CODE_3
FROM Motor_Crashes
WHERE VEHICLE_TYPE_CODE_3 IS NOT NULL

UNION

SELECT DISTINCT VEHICLE_TYPE_CODE_4
FROM Motor_Crashes
WHERE VEHICLE_TYPE_CODE_4 IS NOT NULL

UNION

SELECT DISTINCT VEHICLE_TYPE_CODE_5
FROM Motor_Crashes
WHERE VEHICLE_TYPE_CODE_5 IS NOT NULL

ORDER BY vehicle_type;




select VEHICLE_TYPE_CODE_1
from Motor_Crashes
group by VEHICLE_TYPE_CODE_1;


/*Рассчитайте общее количество аварий за год и посмотрите, 
увеличивается или уменьшается оно.*/

CREATE OR REPLACE VIEW количество_аварий_за_год AS

SELECT
    EXTRACT(YEAR FROM crash_date) AS years,
    COUNT(DISTINCT collision_id) AS accidents
FROM Motor_Crashes
GROUP BY years
ORDER BY years;

/* По данным видно, что количество ДТП в период с 2012 по 2025 год в целом снижается.
При этом с 2012 по 2013 год наблюдался резкий рост количества аварий. 
В период с 2013 по 2018 год показатель оставался примерно на одном уровне, 
после чего начал снижаться и продолжил снижаться до 2025 года.*/


/*Проанализируйте количество аварий по районам, чтобы определить, в каких районах 
наблюдается самый высокий уровень аварийности.*/

Create or replace view количество_аварий_по_районам as 

SELECT
    BOROUGH,
    COUNT(*) AS количество_аварий
FROM Motor_Crashes
where BOROUGH is not null
GROUP BY BOROUGH
ORDER BY количество_аварий DESC;


/* По количествой аварий по районам лидирует BROOKLYN, а самое низкое количестовй аварий 
STATEN ISLA...*/

/*Найдите 10 улиц или перекрестков с наибольшим количеством дорожно-транспортных происшествий.*/

drop view топ_10_перекрество_с_аварией

CREATE OR REPLACE VIEW топ_10_перекрестков AS

SELECT
    ON_STREET_NAME,
    CROSS_STREET_NAME,
    COUNT(DISTINCT COLLISION_ID) AS количество_ДТП
FROM Motor_Crashes
WHERE ON_STREET_NAME IS NOT NULL
  AND CROSS_STREET_NAME IS NOT NULL
  AND COLLISION_ID IS NOT NULL
GROUP BY
    ON_STREET_NAME,
    CROSS_STREET_NAME
ORDER BY количество_ДТП DESC
LIMIT 10;

CREATE OR REPLACE VIEW топ_10_улиц AS

SELECT
    ON_STREET_NAME AS улица,
    COUNT(DISTINCT COLLISION_ID) AS количество_ДТП
FROM Motor_Crashes
WHERE ON_STREET_NAME IS NOT NULL
  AND COLLISION_ID IS NOT NULL
GROUP BY ON_STREET_NAME
ORDER BY количество_ДТП DESC
LIMIT 10;

/*Подсчитайте, как часто встречается каждый из факторов, способствующих 
возникновению проблемы (например, «Невнимательность/отвлечение водителя», 
«Агрессивное вождение»).*/


Create or replace view факторы_дтп as 
  
WITH total AS (
    SELECT CONTRIBUTING_FACTOR_VEHICLE_1 AS фактор
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_2
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_3
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_4
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_5
    FROM Motor_Crashes
)

SELECT
    фактор,
    COUNT(*) AS количество
FROM total
WHERE фактор IS NOT NULL
GROUP BY фактор
ORDER BY количество DESC;


/* Определите 5 основных причин аварий.*/

  drop view 
 Create or replace view топ_5_причин_аварий as 

WITH total AS (
    SELECT CONTRIBUTING_FACTOR_VEHICLE_1 AS фактор
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_2
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_3
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_4
    FROM Motor_Crashes

    UNION ALL

    SELECT CONTRIBUTING_FACTOR_VEHICLE_5
    FROM Motor_Crashes
)
select 
    фактор,
    COUNT(*) AS количество
FROM total
WHERE фактор IS NOT NULL
GROUP BY фактор
ORDER BY количество DESC
limit 5; 

/* Сравнить факторы, влияющие на ситуацию в разных районах(например чаще, ли привышает скорость в 
Квинсу, чем на Матхэттене) */ 

 Create or replace view сравнение_фактор_в_раз_районов as 
 
 with total as (
    select BOROUGH as район, CONTRIBUTING_FACTOR_VEHICLE_1 as фактор
    from Motor_Crashes 
  
    union all 
	
    select BOROUGH, CONTRIBUTING_FACTOR_VEHICLE_2 
    from Motor_Crashes 
   
   union all 
   
   select BOROUGH, CONTRIBUTING_FACTOR_VEHICLE_3
   from Motor_Crashes 

   union all
   
   select BOROUGH, CONTRIBUTING_FACTOR_VEHICLE_4 
   from Motor_Crashes 
   
   union all
   
   select BOROUGH, CONTRIBUTING_FACTOR_VEHICLE_5
   from Motor_Crashes 
 )

 select район, фактор, count(*) as количество
 from total
 where район  is not null and фактор is not null
 group by фактор, район
 order by район, количество desc; 


/* Проанализируйте общее количесвто пострадавших и погибших по районам */ 

 drop view количество_постр_погибших

CREATE OR REPLACE VIEW количество_постр_погибших AS

SELECT
coalesce (nullif(trim(BOROUGH),''),'UNKNOW') AS Borough,
 SUM(COALESCE(NUMBER_OF_PERSONS_INJURED, 0)) AS раненый,
    SUM(COALESCE(NUMBER_OF_PERSONS_KILLED, 0)) AS убитый
from Motor_Crashes
group by 1
order by раненый desc 


/* Разделите пещеходов, велосипедистов и автомобилистов, чтобы определить, какие группы больше 
всего пострадают */

Create or replace view кто_поподает_чаще as 

select sum(NUMBER_OF_PEDESTRIANS_INJURED + NUMBER_OF_PEDESTRIANS_KILLED) as  пешеходы,
sum(NUMBER_OF_CYCLIST_INJURED + NUMBER_OF_CYCLIST_KILLED) as велосипедисты, 
sum(NUMBER_OF_MOTORIST_INJURED + NUMBER_OF_MOTORIST_KILLED) as автомобилисты
from Motor_Crashes;

/* Определить какие типы транспортных средств чаще всего поподают в 
дарожно-транспортные проишествия( например сиданы, грузовики, мопеды, внедорожники)*/

CREATE OR REPLACE VIEW vehicle_types AS

WITH vehicle_total AS (
    SELECT vehicle_type_code_1 AS vehicle_type
    FROM Motor_Crashes

    UNION ALL

    SELECT vehicle_type_code_2
    FROM Motor_Crashes

    UNION ALL

    SELECT vehicle_type_code_3
    FROM Motor_Crashes

    UNION ALL

    SELECT vehicle_type_code_4
    FROM Motor_Crashes

    UNION ALL

    SELECT vehicle_type_code_5
    FROM Motor_Crashes
),

vehicle_clean AS (
    SELECT
        CASE
            WHEN UPPER(TRIM(vehicle_type)) LIKE '%TRUCK%'
                THEN 'TRUCK'

            WHEN UPPER(TRIM(vehicle_type)) LIKE '%BUS%'
                THEN 'BUS'

            WHEN UPPER(TRIM(vehicle_type)) LIKE '%AMBUL%'
                THEN 'AMBULANCE'

            WHEN UPPER(TRIM(vehicle_type)) LIKE '%SCOOT%'
                THEN 'SCOOTER'

            WHEN UPPER(TRIM(vehicle_type)) LIKE '%BIKE%'
                THEN 'BIKE'

            ELSE UPPER(TRIM(vehicle_type))
        END AS standardized_vehicle_type
    FROM vehicle_total
)

SELECT
    standardized_vehicle_type,
    COUNT(*) AS количество
FROM vehicle_clean
WHERE standardized_vehicle_type IS NOT NULL
  AND standardized_vehicle_type <> ''
GROUP BY standardized_vehicle_type
ORDER BY количество DESC
LIMIT 10;

/* Сравните, связаны ли определенные типы транспортных средств с более серьезными авариями 
(более высокими показателями травматизма/смертности*/

CREATE OR REPLACE VIEW vehicle_severity AS

SELECT
    vehicle_type_code_1 AS vehicle_type,
    COUNT(*) AS количество_ДТП,
    SUM(number_of_persons_injured) AS травмированные,
    SUM(number_of_persons_killed) AS погибшие

FROM Motor_Crashes

WHERE vehicle_type_code_1 IS NOT NULL

GROUP BY vehicle_type_code_1
ORDER BY погибшие DESC;


select coalesce(nullif(trim(borough),''),'UNKNOW') AS borough ,
sum(coalesce (number_of_persons_killed,0)) as total
from Motor_Crashes
group by 1
order by 2 desc;


SELECT
    COUNT(*) AS unknown_accidents,
    SUM(COALESCE(number_of_persons_killed, 0)) AS unknown_fatalities
FROM public.motor_crashes
WHERE borough IS NULL OR TRIM(borough) = '';
