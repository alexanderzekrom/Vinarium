-- ============================================
-- VINARIUM - Consultas SQL Avanzadas
-- CTE (Common Table Expressions) y Funciones de Ventana
-- ============================================

-- ============================================
-- 1. CTE (COMMON TABLE EXPRESSIONS)
-- ============================================

-- 1.1 CTE básico - Cadena de producción completa de una botella
WITH cadena_produccion AS (
    SELECT 
        b.id AS botella_id,
        b.numero_serie,
        l.id AS lote_id,
        l.codigo AS lote_codigo,
        c.id AS cosecha_id,
        c.anio AS cosecha_anio,
        p.id AS parcela_id,
        p.codigo AS parcela_codigo,
        vi.id AS viniedo_id,
        vi.nombre AS viniedo_nombre,
        v.id AS vino_id,
        v.nombre AS vino_nombre
    FROM botella b
    JOIN lote l ON b.lote_id = l.id
    JOIN cosecha c ON l.cosecha_id = c.id
    JOIN parcela p ON c.parcela_id = p.id
    JOIN viniedo vi ON p.viniedo_id = vi.id
    JOIN lote_vino lv ON l.id = lv.lote_id
    JOIN vino v ON lv.vino_id = v.id
    WHERE b.numero_serie = 'VIN-2018-000347'
)
SELECT 
    numero_serie,
    viniedo_nombre,
    parcela_codigo,
    cosecha_anio,
    lote_codigo,
    vino_nombre
FROM cadena_produccion;

-- 1.2 CTE con JOIN - Vinos y sus variedades con porcentajes
WITH vino_composicion AS (
    SELECT 
        v.id AS vino_id,
        v.nombre AS vino_nombre,
        v.anio,
        vu.nombre AS variedad_nombre,
        vv.porcentaje
    FROM vino v
    JOIN vino_variedad vv ON v.id = vv.vino_id
    JOIN variedad_uva vu ON vv.variedad_id = vu.id
)
SELECT 
    vino_nombre,
    anio,
    STRING_AGG(variedad_nombre || ' (' || porcentaje::text || '%)', ', ') AS composicion
FROM vino_composicion
GROUP BY vino_id, vino_nombre, anio
ORDER BY vino_nombre;

-- 1.3 CTE con agregación - Comparación de cosechas por viñedo
WITH produccion_por_parcela AS (
    SELECT 
        vi.id AS viniedo_id,
        vi.nombre AS viniedo_nombre,
        p.id AS parcela_id,
        p.codigo AS parcela_codigo,
        c.anio,
        c.kg_uva,
        c.temperatura_media,
        c.indice_madurez
    FROM viniedo vi
    JOIN parcela p ON vi.id = p.viniedo_id
    JOIN cosecha c ON p.id = c.parcela_id
),
promedios_viniedo AS (
    SELECT 
        viniedo_id,
        AVG(kg_uva) AS promedio_kg,
        AVG(temperatura_media) AS promedio_temp,
        AVG(indice_madurez) AS promedio_madurez
    FROM produccion_por_parcela
    GROUP BY viniedo_id
)
SELECT 
    p.vinedo_nombre,
    p.parcela_codigo,
    p.anio,
    p.kg_uva,
    pv.promedio_kg,
    ROUND((p.kg_uva - pv.promedio_kg) / pv.promedio_kg * 100, 2) AS desviacion_porcentaje,
    p.temperatura_media,
    pv.promedio_temp,
    p.indice_madurez,
    pv.promedio_madurez
FROM produccion_por_parcela p
JOIN promedios_viniedo pv ON p.vinedo_id = pv.vinedo_id
ORDER BY p.vinedo_nombre, p.parcela_codigo, p.anio;

-- 1.4 CTE recursivo - Cadena de movimientos de una botella
WITH RECURSIVE cadena_movimientos AS (
    -- Caso base: primer movimiento
    SELECT 
        mb.id,
        mb.botella_id,
        mb.ubicacion_origen_id,
        mb.ubicacion_destino_id,
        mb.fecha_salida,
        mb.fecha_llegada,
        mb.responsable,
        1 AS nivel,
        ARRAY[mb.id] AS ruta_ids
    FROM movimiento_botella mb
    WHERE mb.botella_id = (SELECT id FROM botella WHERE numero_serie = 'VIN-2018-000347')
    AND mb.ubicacion_origen_id IS NULL
    
    UNION ALL
    
    -- Caso recursivo: siguientes movimientos
    SELECT 
        mb.id,
        mb.botella_id,
        mb.ubicacion_origen_id,
        mb.ubicacion_destino_id,
        mb.fecha_salida,
        mb.fecha_llegada,
        mb.responsable,
        cm.nivel + 1,
        cm.ruta_ids || mb.id
    FROM movimiento_botella mb
    JOIN cadena_movimientos cm ON mb.ubicacion_origen_id = cm.ubicacion_destino_id
    WHERE mb.botella_id = (SELECT id FROM botella WHERE numero_serie = 'VIN-2018-000347')
    AND NOT mb.id = ANY(cm.ruta_ids)
)
SELECT 
    cm.nivel,
    u_origen.nombre AS origen,
    u_destino.nombre AS destino,
    cm.fecha_salida,
    cm.fecha_llegada,
    cm.responsable
FROM cadena_movimientos cm
LEFT JOIN ubicacion u_origen ON cm.ubicacion_origen_id = u_origen.id
JOIN ubicacion u_destino ON cm.ubicacion_destino_id = u_destino.id
ORDER BY cm.nivel;

-- 1.5 CTE múltiple - Análisis completo de calidad por vino
WITH puntuaciones_vino AS (
    SELECT 
        v.id AS vino_id,
        v.nombre AS vino_nombre,
        v.anio,
        d.puntuacion_global,
        d.catador_id
    FROM vino v
    JOIN lote_vino lv ON v.id = lv.vino_id
    JOIN lote l ON lv.lote_id = l.id
    JOIN botella b ON l.id = b.lote_id
    JOIN degustacion d ON b.id = d.botella_id
),
estadisticas_puntuacion AS (
    SELECT 
        vino_id,
        vino_nombre,
        anio,
        COUNT(*) AS num_degustaciones,
        AVG(puntuacion_global) AS puntuacion_promedio,
        MAX(puntuacion_global) AS puntuacion_maxima,
        MIN(puntuacion_global) AS puntuacion_minima,
        STDDEV(puntuacion_global) AS desviacion_estandar
    FROM puntuaciones_vino
    GROUP BY vino_id, vino_nombre, anio
),
evaluacion_sensorial_promedio AS (
    SELECT 
        v.id AS vino_id,
        AVG(es.aroma) AS aroma_promedio,
        AVG(es.acidez) AS acidez_promedio,
        AVG(es.cuerpo) AS cuerpo_promedio,
        AVG(es.taninos) AS taninos_promedio,
        AVG(es.persistencia) AS persistencia_promedio,
        AVG(es.complejidad) AS complejidad_promedio,
        AVG(es.equilibrio) AS equilibrio_promedio
    FROM vino v
    JOIN lote_vino lv ON v.id = lv.vino_id
    JOIN lote l ON lv.lote_id = l.id
    JOIN botella b ON l.id = b.lote_id
    JOIN degustacion d ON b.id = d.botella_id
    JOIN evaluacion_sensorial es ON d.id = es.degustacion_id
    GROUP BY v.id
)
SELECT 
    ep.vino_nombre,
    ep.anio,
    ep.num_degustaciones,
    ROUND(ep.puntuacion_promedio, 2) AS puntuacion_promedio,
    ep.puntuacion_maxima,
    ep.puntuacion_minima,
    ROUND(ep.desviacion_estandar, 2) AS desviacion_estandar,
    ROUND(esp.aroma_promedio, 2) AS aroma,
    ROUND(esp.acidez_promedio, 2) AS acidez,
    ROUND(esp.cuerpo_promedio, 2) AS cuerpo,
    ROUND(esp.taninos_promedio, 2) AS taninos,
    ROUND(esp.persistencia_promedio, 2) AS persistencia,
    ROUND(esp.complejidad_promedio, 2) AS complejidad,
    ROUND(esp.equilibrio_promedio, 2) AS equilibrio
FROM estadisticas_puntuacion ep
LEFT JOIN evaluacion_sensorial_promedio esp ON ep.vino_id = esp.vino_id
ORDER BY ep.puntuacion_promedio DESC;

-- 1.6 CTE con filtrado - Botellas que superan el promedio en múltiples categorías
WITH botellas_metricas AS (
    SELECT 
        b.id AS botella_id,
        b.numero_serie,
        v.nombre AS vino_nombre,
        d.puntuacion_global,
        aq.ph,
        aq.alcohol,
        COUNT(i.id) AS num_incidentes
    FROM botella b
    JOIN lote l ON b.lote_id = l.id
    JOIN lote_vino lv ON l.id = lv.lote_id
    JOIN vino v ON lv.vino_id = v.id
    LEFT JOIN degustacion d ON b.id = d.botella_id
    LEFT JOIN analisis_quimico aq ON b.id = aq.botella_id
    LEFT JOIN incidente i ON b.id = i.botella_id
    GROUP BY b.id, b.numero_serie, v.nombre, d.puntuacion_global, aq.ph, aq.alcohol
),
promedios_globales AS (
    SELECT 
        AVG(puntuacion_global) AS avg_puntuacion,
        AVG(ph) AS avg_ph,
        AVG(alcohol) AS avg_alcohol,
        AVG(num_incidentes) AS avg_incidentes
    FROM botellas_metricas
)
SELECT 
    bm.numero_serie,
    bm.vino_nombre,
    bm.puntuacion_global,
    pg.avg_puntuacion,
    bm.ph,
    pg.avg_ph,
    bm.alcohol,
    pg.avg_alcohol,
    bm.num_incidentes,
    pg.avg_incidentes,
    CASE 
        WHEN bm.puntuacion_global > pg.avg_puntuacion 
             AND bm.num_incidentes < pg.avg_incidentes 
        THEN 'SUPERIOR'
        ELSE 'NORMAL'
    END AS clasificacion
FROM botellas_metricas bm
CROSS JOIN promedios_globales pg
WHERE bm.puntuacion_global IS NOT NULL
ORDER BY bm.puntuacion_global DESC;

-- ============================================
-- 2. FUNCIONES DE VENTANA (WINDOW FUNCTIONS)
-- ============================================

-- 2.1 ROW_NUMBER - Numerar botellas por puntuación
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global,
    c.nombre AS catador,
    ROW_NUMBER() OVER (ORDER BY d.puntuacion_global DESC) AS ranking_global,
    ROW_NUMBER() OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC) AS ranking_vino
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN degustacion d ON b.id = d.botella_id
JOIN catador c ON d.catador_id = c.id
ORDER BY d.puntuacion_global DESC;

-- 2.2 RANK - Ranking de cosechas por producción
SELECT 
    c.anio,
    p.codigo AS parcela,
    vi.nombre AS viniedo,
    c.kg_uva,
    c.temperatura_media,
    RANK() OVER (ORDER BY c.kg_uva DESC) AS ranking_produccion,
    DENSE_RANK() OVER (ORDER BY c.kg_uva DESC) AS dense_rank_produccion
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
JOIN viniedo vi ON p.viniedo_id = vi.id
ORDER BY c.kg_uva DESC;

-- 2.3 LAG/LEAD - Comparación año a año de producción
WITH produccion_anual AS (
    SELECT 
        c.anio,
        p.codigo AS parcela,
        c.kg_uva,
        c.temperatura_media,
        LAG(c.kg_uva) OVER (PARTITION BY p.id ORDER BY c.anio) AS produccion_anterior,
        LEAD(c.kg_uva) OVER (PARTITION BY p.id ORDER BY c.anio) AS produccion_siguiente
    FROM cosecha c
    JOIN parcela p ON c.parcela_id = p.id
    WHERE p.codigo = 'P-17'
)
SELECT 
    anio,
    parcela,
    kg_uva,
    produccion_anterior,
    produccion_siguiente,
    ROUND((kg_uva - produccion_anterior) / NULLIF(produccion_anterior, 0) * 100, 2) AS variacion_porcentaje_anterior
FROM produccion_anual
ORDER BY anio;

-- 2.4 SUM() OVER - Acumulado de producción por viñedo
SELECT 
    vi.nombre AS viniedo,
    c.anio,
    c.kg_uva,
    SUM(c.kg_uva) OVER (PARTITION BY vi.id ORDER BY c.anio) AS acumulado_produccion,
    SUM(c.kg_uva) OVER (PARTITION BY vi.id) AS total_produccion,
    ROUND(SUM(c.kg_uva) OVER (PARTITION BY vi.id ORDER BY c.anio) * 100.0 / 
          SUM(c.kg_uva) OVER (PARTITION BY vi.id), 2) AS porcentaje_acumulado
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN cosecha c ON p.id = c.parcela_id
ORDER BY vi.nombre, c.anio;

-- 2.5 AVG() OVER - Media móvil de temperatura
SELECT 
    c.anio,
    p.codigo AS parcela,
    c.temperatura_media,
    AVG(c.temperatura_media) OVER (PARTITION BY p.id ORDER BY c.anio ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS media_movil_3_anos,
    AVG(c.temperatura_media) OVER (PARTITION BY p.id ORDER BY c.anio ROWS BETWEEN 4 PRECEDING AND CURRENT ROW) AS media_movil_5_anos,
    c.temperatura_media - AVG(c.temperatura_media) OVER (PARTITION BY p.id ORDER BY c.anio ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS desviacion_media_3
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
WHERE p.codigo = 'P-17'
ORDER BY c.anio;

-- 2.6 FIRST_VALUE/LAST_VALUE - Mejor y peor puntuación por vino
SELECT DISTINCT
    v.nombre AS vino,
    v.anio,
    FIRST_VALUE(d.puntuacion_global) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC) AS mejor_puntuacion,
    FIRST_VALUE(c.nombre) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC) AS mejor_catador,
    LAST_VALUE(d.puntuacion_global) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS peor_puntuacion,
    LAST_VALUE(c.nombre) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS peor_catador
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
JOIN catador c ON d.catador_id = c.id
ORDER BY v.nombre;

-- 2.7 NTILE - Clasificación de vinos en cuartiles por puntuación
WITH puntuaciones_vino AS (
    SELECT 
        v.nombre AS vino,
        v.anio,
        AVG(d.puntuacion_global) AS puntuacion_promedio
    FROM vino v
    JOIN lote_vino lv ON v.id = lv.vino_id
    JOIN lote l ON lv.lote_id = l.id
    JOIN botella b ON l.id = b.lote_id
    JOIN degustacion d ON b.id = d.botella_id
    GROUP BY v.id, v.nombre, v.anio
)
SELECT 
    vino,
    anio,
    puntuacion_promedio,
    NTILE(4) OVER (ORDER BY puntuacion_promedio DESC) AS cuartil,
    CASE 
        WHEN NTILE(4) OVER (ORDER BY puntuacion_promedio DESC) = 1 THEN 'PRIMER CUARTIL (EXCELENTE)'
        WHEN NTILE(4) OVER (ORDER BY puntuacion_promedio DESC) = 2 THEN 'SEGUNDO CUARTIL (MUY BUENO)'
        WHEN NTILE(4) OVER (ORDER BY puntuacion_promedio DESC) = 3 THEN 'TERCER CUARTIL (BUENO)'
        ELSE 'CUARTO CUARTIL (REGULAR)'
    END AS clasificacion_cuartil
FROM puntuaciones_vino
ORDER BY puntuacion_promedio DESC;

-- 2.8 PERCENT_RANK - Percentil de producción de cosechas
SELECT 
    c.anio,
    p.codigo AS parcela,
    c.kg_uva,
    PERCENT_RANK() OVER (ORDER BY c.kg_uva) AS percentil_produccion,
    ROUND(PERCENT_RANK() OVER (ORDER BY c.kg_uva) * 100, 2) AS percentil_porcentaje,
    CASE 
        WHEN PERCENT_RANK() OVER (ORDER BY c.kg_uva) >= 0.9 THEN 'TOP 10%'
        WHEN PERCENT_RANK() OVER (ORDER BY c.kg_uva) >= 0.75 THEN 'TOP 25%'
        WHEN PERCENT_RANK() OVER (ORDER BY c.kg_uoa) >= 0.5 THEN 'TOP 50%'
        ELSE 'BOTTOM 50%'
    END AS categoria_percentil
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
ORDER BY c.kg_uva DESC;

-- 2.9 CUME_DIST - Distribución acumulada de puntuaciones
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global,
    CUME_DIST() OVER (ORDER BY d.puntuacion_global) AS distribucion_acumulada,
    ROUND(CUME_DIST() OVER (ORDER BY d.puntuacion_global) * 100, 2) AS porcentaje_botellas_iguales_o_mejores
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN degustacion d ON b.id = d.botella_id
ORDER BY d.puntuacion_global DESC;

-- 2.10 NTH_VALUE - Tercera mejor puntuación por vino
SELECT DISTINCT
    v.nombre AS vino,
    v.anio,
    FIRST_VALUE(d.puntuacion_global) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC) AS primera_puntuacion,
    NTH_VALUE(d.puntuacion_global, 2) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS segunda_puntuacion,
    NTH_VALUE(d.puntuacion_global, 3) OVER (PARTITION BY v.id ORDER BY d.puntuacion_global DESC 
                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS tercera_puntuacion
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
ORDER BY v.nombre;

-- ============================================
-- 3. COMBINACIÓN DE CTE Y FUNCIONES DE VENTANA
-- ============================================

-- 3.1 Análisis de tendencias de puntuaciones por vino
WITH puntuaciones_anuales AS (
    SELECT 
        v.nombre AS vino,
        v.anio,
        d.puntuacion_global,
        d.fecha,
        ROW_NUMBER() OVER (PARTITION BY v.id ORDER BY d.fecha) AS secuencia_degustacion
    FROM vino v
    JOIN lote_vino lv ON v.id = lv.vino_id
    JOIN lote l ON lv.lote_id = l.id
    JOIN botella b ON l.id = b.lote_id
    JOIN degustacion d ON b.id = d.botella_id
),
tendencias AS (
    SELECT 
        vino,
        anio,
        puntuacion_global,
        secuencia_degustacion,
        LAG(puntuacion_global) OVER (PARTITION BY vino ORDER BY secuencia_degustacion) AS puntuacion_anterior,
        puntuacion_global - LAG(puntuacion_global) OVER (PARTITION BY vino ORDER BY secuencia_degustacion) AS variacion,
        AVG(puntuacion_global) OVER (PARTITION BY vino ORDER BY secuencia_degustacion ROWS BETWEEN 4 PRECEDING AND CURRENT ROW) AS media_movil_5
    FROM puntuaciones_anuales
)
SELECT 
    vino,
    anio,
    puntuacion_global,
    puntuacion_anterior,
    variacion,
    media_movil_5,
    CASE 
        WHEN variacion > 1 THEN 'MEJORA'
        WHEN variacion < -1 THEN 'DETERIORO'
        ELSE 'ESTABLE'
    END AS tendencia
FROM tendencias
ORDER BY vino, secuencia_degustacion;

-- 3.2 Detección de anomalías en sensores usando funciones de ventana
WITH mediciones_con_estadisticas AS (
    SELECT 
        ms.id,
        ms.sensor_id,
        ms.timestamp,
        ms.valor,
        AVG(ms.valor) OVER (PARTITION BY ms.sensor_id ORDER BY ms.timestamp ROWS BETWEEN 10 PRECEDING AND CURRENT ROW) AS media_movil_11,
        STDDEV(ms.valor) OVER (PARTITION BY ms.sensor_id ORDER BY ms.timestamp ROWS BETWEEN 10 PRECEDING AND CURRENT ROW) AS desviacion_estandar
    FROM medicion_sensor ms
    WHERE ms.sensor_id = 1 -- Sensor de temperatura parcela P-17
)
SELECT 
    mcs.id,
    mcs.timestamp,
    mcs.valor,
    ROUND(mcs.media_movil_11, 2) AS media_movil,
    ROUND(mcs.desviacion_estandar, 2) AS desviacion_estandar,
    ABS(mcs.valor - mcs.media_movil_11) / NULLIF(mcs.desviacion_estandar, 0) AS z_score,
    CASE 
        WHEN ABS(mcs.valor - mcs.media_movil_11) > 2 * mcs.desviacion_estandar THEN 'ANOMALÍA DETECTADA'
        WHEN ABS(mcs.valor - mcs.media_movil_11) > mcs.desviacion_estandar THEN 'POSIBLE ANOMALÍA'
        ELSE 'NORMAL'
    END AS estado
FROM mediciones_con_estadisticas mcs
ORDER BY mcs.timestamp;

-- 3.3 Ranking dinámico de vinos por múltiples criterios
WITH metricas_vino AS (
    SELECT 
        v.id AS vino_id,
        v.nombre AS vino,
        v.anio,
        AVG(d.puntuacion_global) AS puntuacion_promedio,
        AVG(es.complejidad) AS complejidad_promedio,
        AVG(es.equilibrio) AS equilibrio_promedio,
        COUNT(DISTINCT d.id) AS num_degustaciones,
        COUNT(DISTINCT i.id) AS num_incidentes
    FROM vino v
    JOIN lote_vino lv ON v.id = lv.vino_id
    JOIN lote l ON lv.lote_id = l.id
    JOIN botella b ON l.id = b.lote_id
    LEFT JOIN degustacion d ON b.id = d.botella_id
    LEFT JOIN evaluacion_sensorial es ON d.id = es.degustacion_id
    LEFT JOIN incidente i ON b.id = i.botella_id
    GROUP BY v.id, v.nombre, v.anio
),
puntuaciones_normalizadas AS (
    SELECT 
        vino_id,
        vino,
        anio,
        puntuacion_promedio,
        complejidad_promedio,
        equilibrio_promedio,
        num_degustaciones,
        num_incidentes,
        RANK() OVER (ORDER BY puntuacion_promedio DESC) AS rank_puntuacion,
        RANK() OVER (ORDER BY complejidad_promedio DESC) AS rank_complejidad,
        RANK() OVER (ORDER BY equilibrio_promedio DESC) AS rank_equilibrio,
        RANK() OVER (ORDER BY num_degustaciones DESC) AS rank_degustaciones,
        RANK() OVER (ORDER BY num_incidentes ASC) AS rank_incidentes
    FROM metricas_vino
)
SELECT 
    vino,
    anio,
    puntuacion_promedio,
    complejidad_promedio,
    equilibrio_promedio,
    num_degustaciones,
    num_incidentes,
    rank_puntuacion,
    rank_complejidad,
    rank_equilibrio,
    rank_degustaciones,
    rank_incidentes,
    (rank_puntuacion + rank_complejidad + rank_equilibrio + rank_degustaciones + rank_incidentes) AS puntaje_compuesto,
    RANK() OVER (ORDER BY (rank_puntuacion + rank_complejidad + rank_equilibrio + rank_degustaciones + rank_incidentes)) AS ranking_global
FROM puntuaciones_normalizadas
ORDER BY ranking_global;

-- 3.4 Análisis de correlación entre condiciones climáticas y calidad
WITH datos_climaticos AS (
    SELECT 
        c.anio,
        p.codigo AS parcela,
        c.temperatura_media,
        c.precipitacion,
        c.indice_madurez
    FROM cosecha c
    JOIN parcela p ON c.parcela_id = p.id
    WHERE p.codigo = 'P-17'
),
datos_calidad AS (
    SELECT 
        c.anio,
        AVG(d.puntuacion_global) AS puntuacion_promedio,
        AVG(es.aroma) AS aroma_promedio,
        AVG(es.cuerpo) AS cuerpo_promedio
    FROM cosecha c
    JOIN parcela p ON c.parcela_id = p.id
    JOIN lote l ON c.id = l.cosecha_id
    JOIN botella b ON l.id = b.lote_id
    JOIN degustacion d ON b.id = d.botella_id
    LEFT JOIN evaluacion_sensorial es ON d.id = es.degustacion_id
    WHERE p.codigo = 'P-17'
    GROUP BY c.anio
),
combinado AS (
    SELECT 
        dc.anio,
        dc.temperatura_media,
        dc.precipitacion,
        dc.indice_madurez,
        dq.puntuacion_promedio,
        dq.aroma_promedio,
        dq.cuerpo_promedio,
        LAG(dc.temperatura_media) OVER (ORDER BY dc.anio) AS temp_anterior,
        LAG(dq.puntuacion_promedio) OVER (ORDER BY dc.anio) AS puntuacion_anterior
    FROM datos_climaticos dc
    JOIN datos_calidad dq ON dc.anio = dq.anio
)
SELECT 
    anio,
    temperatura_media,
    precipitacion,
    indice_madurez,
    puntuacion_promedio,
    aroma_promedio,
    cuerpo_promedio,
    ROUND(temperatura_media - temp_anterior, 2) AS cambio_temperatura,
    ROUND(puntuacion_promedio - puntuacion_anterior, 2) AS cambio_puntuacion,
    CASE 
        WHEN (temperatura_media - temp_anterior) > 0 AND (puntuacion_promedio - puntuacion_anterior) > 0 THEN 'CORRELACIÓN POSITIVA'
        WHEN (temperatura_media - temp_anterior) < 0 AND (puntuacion_promedio - puntuacion_anterior) < 0 THEN 'CORRELACIÓN POSITIVA'
        WHEN (temperatura_media - temp_anterior) > 0 AND (puntuacion_promedio - puntuacion_anterior) < 0 THEN 'CORRELACIÓN NEGATIVA'
        WHEN (temperatura_media - temp_anterior) < 0 AND (puntuacion_promedio - puntuacion_anterior) > 0 THEN 'CORRELACIÓN NEGATIVA'
        ELSE 'SIN CORRELACIÓN CLARA'
    END AS correlacion_temp_puntuacion
FROM combinado
WHERE temp_anterior IS NOT NULL AND puntuacion_anterior IS NOT NULL
ORDER BY anio;

-- 3.5 Análisis de vida útil de botellas
WITH vida_botella AS (
    SELECT 
        b.id AS botella_id,
        b.numero_serie,
        b.fecha_embotellado,
        b.estado,
        mb.fecha_salida AS fecha_primer_movimiento,
        mb.fecha_llegada AS fecha_ultima_llegada,
        d.fecha AS fecha_ultima_degustacion,
        i.fecha_inicio AS fecha_incidente,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, b.fecha_embotellado)) AS anos_desde_embotellado
    FROM botella b
    LEFT JOIN (
        SELECT botella_id, MIN(fecha_salida) AS fecha_salida, MAX(fecha_llegada) AS fecha_llegada
        FROM movimiento_botella
        GROUP BY botella_id
    ) mb ON b.id = mb.botella_id
    LEFT JOIN (
        SELECT botella_id, MAX(fecha) AS fecha
        FROM degustacion
        GROUP BY botella_id
    ) d ON b.id = d.botella_id
    LEFT JOIN incidente i ON b.id = i.botella_id
),
analisis_vida AS (
    SELECT 
        numero_serie,
        fecha_embotellado,
        estado,
        anos_desde_embotellado,
        fecha_primer_movimiento,
        fecha_ultima_llegada,
        fecha_ultima_degustacion,
        CASE 
            WHEN fecha_incidente IS NOT NULL THEN 'CON INCIDENTES'
            WHEN anos_desde_embotellado > 5 THEN 'VIEJA'
            WHEN estado = 'VENDIDA' THEN 'VENDIDA'
            WHEN estado = 'ABIERTA' THEN 'CONSUMIDA'
            ELSE 'ACTIVA'
        END AS categoria_vida,
        FIRST_VALUE(fecha_ultima_degustacion) OVER (PARTITION BY estado ORDER BY anos_desde_embotellado DESC) AS degustacion_mas_reciente_estado
    FROM vida_botella
)
SELECT 
    numero_serie,
    fecha_embotellado,
    estado,
    anos_desde_embotellado,
    categoria_vida,
    fecha_primer_movimiento,
    fecha_ultima_llegada,
    fecha_ultima_degustacion,
    RANK() OVER (PARTITION BY categoria_vida ORDER BY anos_desde_embotellado DESC) AS ranking_en_categoria
FROM analisis_vida
ORDER BY categoria_vida, anos_desde_embotellado DESC;
