{{ config(
    materialized='table',
    description='Dimensão de tempo com granularidade diária, incluindo agregações fiscais como bimestres e quadrimestres.'
) }}

WITH datas_brutas AS (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2015-01-01' as date)",
        end_date="cast('2036-01-01' as date)"
    ) }}
),

datas AS (
    SELECT CAST(date_day AS DATE) AS dt
    FROM datas_brutas
)

SELECT 
    CAST(date_format(dt, '%Y%m%d') AS INTEGER) AS id_data,
    dt AS data_completa,
    CAST(EXTRACT(DAY FROM dt) AS INTEGER) AS dia_do_mes,
    
    CAST(EXTRACT(DAY_OF_WEEK FROM dt) AS INTEGER) AS dia_da_semana, 
    
    CASE EXTRACT(DAY_OF_WEEK FROM dt)
        WHEN 1 THEN 'Segunda-feira'
        WHEN 2 THEN 'Terça-feira'
        WHEN 3 THEN 'Quarta-feira'
        WHEN 4 THEN 'Quinta-feira'
        WHEN 5 THEN 'Sexta-feira'
        WHEN 6 THEN 'Sábado'
        WHEN 7 THEN 'Domingo'
    END AS nome_dia_semana,
    
    CAST(EXTRACT(WEEK FROM dt) AS INTEGER) AS semana_do_ano,
    CAST(EXTRACT(MONTH FROM dt) AS INTEGER) AS mes,
    
    CASE EXTRACT(MONTH FROM dt)
        WHEN 1 THEN 'Janeiro' WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
        WHEN 4 THEN 'Abril' WHEN 5 THEN 'Maio' WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro' WHEN 11 THEN 'Novembro' WHEN 12 THEN 'Dezembro'
    END AS nome_mes,
    
    CAST(date_format(dt, '%Y%m') AS INTEGER) AS ano_mes,
    
    CAST(CEIL(EXTRACT(MONTH FROM dt) / 2.0) AS INTEGER) AS bimestre,
    CAST(EXTRACT(QUARTER FROM dt) AS INTEGER) AS trimestre,
    CAST(CEIL(EXTRACT(MONTH FROM dt) / 4.0) AS INTEGER) AS quadrimestre,
    CAST(CEIL(EXTRACT(MONTH FROM dt) / 6.0) AS INTEGER) AS semestre,
    
    CAST(EXTRACT(YEAR FROM dt) AS INTEGER) AS ano

FROM datas
