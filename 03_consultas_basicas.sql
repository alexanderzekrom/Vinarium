-- ============================================
-- VINARIUM - Consultas SQL Básicas
-- JOIN, Agregaciones, Subconsultas, GROUP BY, HAVING
-- ============================================

-- ============================================
-- 1. CONSULTAS CON JOIN
-- ============================================

-- 1.1 INNER JOIN - Historial completo de una botella específica (VIN-2018-000347 del contexto)
SELECT 
    b.numero_serie,
    b.fecha_embotellado,
    v.nombre AS vino,
    v.anio,
    l.codigo AS lote,
    c.anio AS cosecha_anio,
    p.codigo AS parcela,
    vi.nombre AS viniedo,
    vi.pais,
    vi.region
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN cosecha c ON l.cosecha_id = c.id
JOIN parcela p ON c.parcela_id = p.id
JOIN viniedo vi ON p.viniedo_id = vi.id
WHERE b.numero_serie = 'VIN-2018-000347';

-- 1.2 LEFT JOIN - Vinos con sus variedades (incluyendo vinos sin variedades asignadas)
SELECT 
    v.nombre,
    v.anio,
    vu.nombre AS variedad,
    vv.porcentaje
FROM vino v
LEFT JOIN vino_variedad vv ON v.id = vv.vino_id
LEFT JOIN variedad_uva vu ON vv.variedad_id = vu.id
ORDER BY v.nombre, vv.porcentaje DESC;

-- 1.3 RIGHT JOIN - Variedades de uva usadas en vinos (incluyendo variedades no usadas)
SELECT 
    vu.nombre AS variedad,
    v.nombre AS vino,
    vv.porcentaje
FROM variedad_uva vu
RIGHT JOIN vino_variedad vv ON vu.id = vv.variedad_id
RIGHT JOIN vino v ON vv.vino_id = v.id
ORDER BY vu.nombre, v.nombre;

-- 1.4 FULL OUTER JOIN - Todas las ubicaciones y sus movimientos
SELECT 
    u.codigo AS ubicacion,
    u.nombre AS nombre_ubicacion,
    u.tipo,
    b.numero_serie,
    mb.fecha_salida,
    mb.fecha_llegada,
    mb.responsable
FROM ubicacion u
FULL OUTER JOIN movimiento_botella mb ON u.id = mb.ubicacion_destino_id
FULL OUTER JOIN botella b ON mb.botella_id = b.id
ORDER BY u.codigo, mb.fecha_salida;

-- 1.5 JOIN múltiple - Degustaciones con evaluaciones sensoriales
SELECT 
    d.fecha,
    c.nombre AS catador,
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global,
    es.aroma,
    es.acidez,
    es.cuerpo,
    es.taninos,
    es.persistencia,
    es.complejidad,
    es.equilibrio
FROM degustacion d
JOIN catador c ON d.catador_id = c.id
JOIN botella b ON d.botella_id = b.id
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
LEFT JOIN evaluacion_sensorial es ON d.id = es.degustacion_id
ORDER BY d.puntuacion_global DESC;

-- 1.6 JOIN con agregación - Promedio de puntuaciones por vino
SELECT 
    v.nombre,
    v.anio,
    COUNT(d.id) AS num_degustaciones,
    AVG(d.puntuacion_global) AS puntuacion_promedio,
    MAX(d.puntuacion_global) AS puntuacion_maxima,
    MIN(d.puntuacion_global) AS puntuacion_minima
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY v.id, v.nombre, v.anio
ORDER BY puntuacion_promedio DESC;

-- ============================================
-- 2. CONSULTAS CON AGREGACIONES
-- ============================================

-- 2.1 COUNT - Total de botellas por estado
SELECT 
    estado,
    COUNT(*) AS total_botellas
FROM botella
GROUP BY estado
ORDER BY total_botellas DESC;

-- 2.2 SUM - Producción total por viñedo (kg de uva)
SELECT 
    vi.nombre AS viniedo,
    vi.pais,
    vi.region,
    SUM(c.kg_uva) AS total_kg_uva,
    COUNT(c.id) AS num_cosechas
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN cosecha c ON p.id = c.parcela_id
GROUP BY vi.id, vi.nombre, vi.pais, vi.region
ORDER BY total_kg_uva DESC;

-- 2.3 AVG - Temperatura media de fermentación por lote
SELECT 
    l.codigo AS lote,
    f.temperatura_promedio,
    f.ph_inicial,
    f.ph_final,
    f.densidad_inicial,
    f.densidad_final
FROM lote l
JOIN fermentacion f ON l.id = f.lote_id
ORDER BY f.temperatura_promedio DESC;

-- 2.4 MAX/MIN - Rango de puntuaciones por catador
SELECT 
    c.nombre AS catador,
    COUNT(d.id) AS num_degustaciones,
    MAX(d.puntuacion_global) AS puntuacion_max,
    MIN(d.puntuacion_global) AS puntuacion_min,
    AVG(d.puntuacion_global) AS puntuacion_prom
FROM catador c
JOIN degustacion d ON c.id = d.catador_id
GROUP BY c.id, c.nombre
ORDER BY puntuacion_prom DESC;

-- 2.5 Agregación múltiple - Estadísticas de análisis químico
SELECT 
    v.nombre AS vino,
    COUNT(aq.id) AS num_analisis,
    AVG(aq.ph) AS ph_promedio,
    AVG(aq.alcohol) AS alcohol_promedio,
    AVG(aq.acidez_total) AS acidez_promedio,
    AVG(aq.azucar_residual) AS azucar_promedio
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN analisis_quimico aq ON b.id = aq.botella_id
GROUP BY v.id, v.nombre
ORDER BY alcohol_promedio DESC;

-- 2.6 SUM con CASE - Botellas por estado y tipo de vino
SELECT 
    v.tipo,
    SUM(CASE WHEN b.estado = 'ALMACENADA' THEN 1 ELSE 0 END) AS almacenadas,
    SUM(CASE WHEN b.estado = 'VENDIDA' THEN 1 ELSE 0 END) AS vendidas,
    SUM(CASE WHEN b.estado = 'DAÑADA' THEN 1 ELSE 0 END) AS danadas,
    SUM(CASE WHEN b.estado = 'ABIERTA' THEN 1 ELSE 0 END) AS abiertas,
    SUM(CASE WHEN b.estado = 'EN_TRANSITO' THEN 1 ELSE 0 END) AS en_transito,
    COUNT(*) AS total
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
GROUP BY v.tipo
ORDER BY total DESC;

-- ============================================
-- 3. CONSULTAS CON SUBCONSULTAS
-- ============================================

-- 3.1 Subconsulta en WHERE - Botellas con puntuación superior al promedio
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN degustacion d ON b.id = d.botella_id
WHERE d.puntuacion_global > (
    SELECT AVG(puntuacion_global)
    FROM degustacion
)
ORDER BY d.puntuacion_global DESC;

-- 3.2 Subconsulta en FROM - Cosechas con producción superior al promedio de su viñedo
SELECT 
    c.anio,
    p.codigo AS parcela,
    vi.nombre AS viniedo,
    c.kg_uva,
    avg_viniedo.promedio_kg
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
JOIN viniedo vi ON p.viniedo_id = vi.id
JOIN (
    SELECT 
        vi.id AS viniedo_id,
        AVG(c.kg_uva) AS promedio_kg
    FROM viniedo vi
    JOIN parcela p ON vi.id = p.viniedo_id
    JOIN cosecha c ON p.id = c.parcela_id
    GROUP BY vi.id
) avg_viniedo ON vi.id = avg_viniedo.viniedo_id
WHERE c.kg_uva > avg_viniedo.promedio_kg
ORDER BY c.kg_uva DESC;

-- 3.3 Subconsulta con IN - Vinos que usan Cabernet Sauvignon
SELECT 
    v.nombre,
    v.anio,
    vu.nombre AS variedad,
    vv.porcentaje
FROM vino v
JOIN vino_variedad vv ON v.id = vv.vino_id
JOIN variedad_uva vu ON vv.variedad_id = vu.id
WHERE v.id IN (
    SELECT vino_id
    FROM vino_variedad
    WHERE variedad_id = (SELECT id FROM variedad_uva WHERE nombre = 'Cabernet Sauvignon')
)
ORDER BY v.nombre, vv.porcentaje DESC;

-- 3.4 Subconsulta con EXISTS - Viñedos que tienen sensores de temperatura
SELECT 
    vi.nombre,
    vi.pais,
    vi.region,
    COUNT(DISTINCT s.id) AS num_sensores_temp
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN sensor s ON p.id = s.parcela_id
WHERE s.tipo = 'TEMPERATURA'
AND EXISTS (
    SELECT 1
    FROM medicion_sensor ms
    WHERE ms.sensor_id = s.id
)
GROUP BY vi.id, vi.nombre, vi.pais, vi.region
ORDER BY num_sensores_temp DESC;

-- 3.5 Subconsulta correlacionada - Botellas con puntuación máxima de su vino
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global,
    c.nombre AS catador
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN degustacion d ON b.id = d.botella_id
JOIN catador c ON d.catador_id = c.id
WHERE d.puntuacion_global = (
    SELECT MAX(d2.puntuacion_global)
    FROM degustacion d2
    JOIN botella b2 ON d2.botella_id = b2.id
    JOIN lote l2 ON b2.lote_id = l2.id
    JOIN lote_vino lv2 ON l2.id = lv2.lote_id
    WHERE lv2.vino_id = v.id
)
ORDER BY v.nombre, d.puntuacion_global DESC;

-- 3.6 Subconsulta con ANY - Cosechas con temperatura media superior a alguna cosecha de 2021
SELECT 
    c.anio,
    p.codigo AS parcela,
    c.temperatura_media,
    c.precipitacion
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
WHERE c.temperatura_media > ANY (
    SELECT temperatura_media
    FROM cosecha
    WHERE anio = 2021
)
ORDER BY c.temperatura_media DESC;

-- ============================================
-- 4. CONSULTAS CON GROUP BY Y HAVING
-- ============================================

-- 4.1 GROUP BY básico - Producción por año
SELECT 
    c.anio,
    COUNT(*) AS num_cosechas,
    SUM(c.kg_uva) AS total_kg,
    AVG(c.kg_uva) AS promedio_kg,
    AVG(c.temperatura_media) AS temp_promedio,
    SUM(c.precipitacion) AS total_precipitacion
FROM cosecha c
GROUP BY c.anio
ORDER BY c.anio;

-- 4.2 GROUP BY con múltiples columnas - Producción por viñedo y año
SELECT 
    vi.nombre AS viniedo,
    c.anio,
    COUNT(c.id) AS num_cosechas,
    SUM(c.kg_uva) AS total_kg
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN cosecha c ON p.id = c.parcela_id
GROUP BY vi.id, vi.nombre, c.anio
ORDER BY vi.nombre, c.anio;

-- 4.3 HAVING - Viñedos con producción total superior a 100,000 kg
SELECT 
    vi.nombre AS viniedo,
    vi.pais,
    SUM(c.kg_uva) AS total_kg
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN cosecha c ON p.id = c.parcela_id
GROUP BY vi.id, vi.nombre, vi.pais
HAVING SUM(c.kg_uva) > 100000
ORDER BY total_kg DESC;

-- 4.4 HAVING con agregación compleja - Vinos con más de 2 degustaciones y promedio > 90
SELECT 
    v.nombre,
    v.anio,
    COUNT(d.id) AS num_degustaciones,
    AVG(d.puntuacion_global) AS puntuacion_promedio
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY v.id, v.nombre, v.anio
HAVING COUNT(d.id) > 2 AND AVG(d.puntuacion_global) > 90
ORDER BY puntuacion_promedio DESC;

-- 4.5 GROUP BY con CASE - Clasificación de vinos por puntuación promedio
SELECT 
    v.nombre,
    v.anio,
    AVG(d.puntuacion_global) AS puntuacion_promedio,
    CASE 
        WHEN AVG(d.puntuacion_global) >= 95 THEN 'EXCEPCIONAL'
        WHEN AVG(d.puntuacion_global) >= 90 THEN 'EXCELENTE'
        WHEN AVG(d.puntuacion_global) >= 85 THEN 'MUY BUENO'
        WHEN AVG(d.puntuacion_global) >= 80 THEN 'BUENO'
        ELSE 'REGULAR'
    END AS clasificacion
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY v.id, v.nombre, v.anio
ORDER BY puntuacion_promedio DESC;

-- 4.6 GROUP BY con ROLLUP - Producción por viñedo, parcela y total
SELECT 
    COALESCE(vi.nombre, 'TOTAL') AS viniedo,
    COALESCE(p.codigo, 'SUBTOTAL') AS parcela,
    SUM(c.kg_uva) AS total_kg
FROM viniedo vi
JOIN parcela p ON vi.id = p.viniedo_id
JOIN cosecha c ON p.id = c.parcela_id
GROUP BY ROLLUP(vi.nombre, p.codigo)
ORDER BY vi.nombre, p.codigo;

-- ============================================
-- 5. CONSULTAS COMPLEJAS COMBINANDO TÉCNICAS
-- ============================================

-- 5.1 Pasaporte digital de una botella (VIN-2018-000347)
SELECT 
    'VINIÑEDO' AS categoria,
    vi.nombre AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN cosecha c ON l.cosecha_id = c.id
JOIN parcela p ON c.parcela_id = p.id
JOIN viniedo vi ON p.viniedo_id = vi.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'PARCELA' AS categoria,
    p.codigo AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN cosecha c ON l.cosecha_id = c.id
JOIN parcela p ON c.parcela_id = p.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'COSECHA' AS categoria,
    c.anio::text AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN cosecha c ON l.cosecha_id = c.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'LOTE' AS categoria,
    l.codigo AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'VINO' AS categoria,
    v.nombre AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'VARIEDADES' AS categoria,
    vu.nombre || ' ' || vv.porcentaje::text || '%' AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN vino_variedad vv ON v.id = vv.vino_id
JOIN variedad_uva vu ON vv.variedad_id = vu.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'FERMENTACIÓN' AS categoria,
    f.temperatura_promedio::text || '°C' AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN fermentacion f ON l.id = f.lote_id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'BARRICA' AS categoria,
    barr.codigo AS detalle
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN uso_barrica ub ON l.id = ub.lote_id
JOIN barrica barr ON ub.barrica_id = barr.id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'EMBOTELLADO' AS categoria,
    b.fecha_embotellado::text AS detalle
FROM botella b
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'INCIDENTES' AS categoria,
    COUNT(i.id)::text || ' eventos' AS detalle
FROM botella b
JOIN incidente i ON b.id = i.botella_id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'DEGUSTACIONES' AS categoria,
    AVG(d.puntuacion_global)::text AS detalle
FROM botella b
JOIN degustacion d ON b.id = d.botella_id
WHERE b.numero_serie = 'VIN-2018-000347'

UNION ALL

SELECT 
    'AN ALISIS QUÍMICO' AS categoria,
    'pH ' || aq.ph::text || ', Alcohol ' || aq.alcohol::text || '%' AS detalle
FROM botella b
JOIN analisis_quimico aq ON b.id = aq.botella_id
WHERE b.numero_serie = 'VIN-2018-000347'
ORDER BY categoria;

-- 5.2 Botellas con incidentes y su impacto en puntuaciones
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    i.tipo AS incidente,
    i.severidad,
    i.descripcion,
    d.puntuacion_global,
    CASE 
        WHEN d.puntuacion_global < 85 THEN 'IMPACTO NEGATIVO'
        WHEN d.puntuacion_global >= 90 THEN 'SIN IMPACTO'
        ELSE 'IMPACTO LEVE'
    END AS impacto
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN incidente i ON b.id = i.botella_id
LEFT JOIN degustacion d ON b.id = d.botella_id AND d.fecha > i.fecha_fin
ORDER BY i.severidad, d.puntuacion_global;

-- 5.3 Comparación de puntuaciones antes y después de incidentes
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    i.tipo AS incidente,
    i.fecha_inicio,
    AVG(CASE WHEN d.fecha < i.fecha_inicio THEN d.puntuacion_global END) AS puntuacion_antes,
    AVG(CASE WHEN d.fecha > COALESCE(i.fecha_fin, i.fecha_inicio) THEN d.puntuacion_global END) AS puntuacion_despues,
    AVG(CASE WHEN d.fecha > COALESCE(i.fecha_fin, i.fecha_inicio) THEN d.puntuacion_global END) - 
    AVG(CASE WHEN d.fecha < i.fecha_inicio THEN d.puntuacion_global END) AS diferencia
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN incidente i ON b.id = i.botella_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY b.id, b.numero_serie, v.nombre, i.tipo, i.fecha_inicio
HAVING AVG(CASE WHEN d.fecha < i.fecha_inicio THEN d.puntuacion_global END) IS NOT NULL
    AND AVG(CASE WHEN d.fecha > COALESCE(i.fecha_fin, i.fecha_inicio) THEN d.puntuacion_global END) IS NOT NULL
ORDER BY diferencia;

-- 5.4 Ranking de cosechas por múltiples factores
SELECT 
    c.anio,
    p.codigo AS parcela,
    c.kg_uva AS produccion,
    c.temperatura_media,
    c.indice_madurez,
    AVG(d.puntuacion_global) AS puntuacion_promedio,
    RANK() OVER (ORDER BY AVG(d.puntuacion_global) DESC) AS ranking_puntuacion,
    RANK() OVER (ORDER BY c.kg_uva DESC) AS ranking_produccion,
    RANK() OVER (ORDER BY c.indice_madurez DESC) AS ranking_madurez
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
JOIN lote l ON c.id = l.cosecha_id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY c.id, c.anio, p.codigo, c.kg_uva, c.temperatura_media, c.indice_madurez
ORDER BY puntuacion_promedio DESC;

-- 5.5 Análisis de correlación entre condiciones de almacenamiento y calidad
SELECT 
    u.nombre AS ubicacion,
    u.temperatura_objetivo,
    u.humedad_objetivo,
    COUNT(DISTINCT b.id) AS num_botellas,
    AVG(d.puntuacion_global) AS puntuacion_promedio,
    AVG(aq.ph) AS ph_promedio,
    AVG(aq.alcohol) AS alcohol_promedio,
    COUNT(i.id) AS num_incidentes
FROM ubicacion u
JOIN movimiento_botella mb ON u.id = mb.ubicacion_destino_id
JOIN botella b ON mb.botella_id = b.id
LEFT JOIN degustacion d ON b.id = d.botella_id
LEFT JOIN analisis_quimico aq ON b.id = aq.botella_id
LEFT JOIN incidente i ON b.id = i.botella_id
GROUP BY u.id, u.nombre, u.temperatura_objetivo, u.humedad_objetivo
HAVING COUNT(DISTINCT b.id) > 0
ORDER BY puntuacion_promedio DESC;
