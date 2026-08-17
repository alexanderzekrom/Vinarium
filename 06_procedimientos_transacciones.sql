-- ============================================
-- VINARIUM - Procedimientos Almacenados y Transacciones
-- Implementación de lógica de negocio compleja con transacciones
-- ============================================

-- ============================================
-- PROCEDIMIENTO 1: Registrar nueva cosecha con validaciones
-- ============================================

CREATE OR REPLACE PROCEDURE sp_registrar_cosecha(
    p_parcela_id INTEGER,
    p_anio INTEGER,
    p_fecha_inicio DATE,
    p_fecha_fin DATE,
    p_kg_uva DECIMAL(10,2),
    p_temperatura_media DECIMAL(4,2),
    p_precipitacion DECIMAL(10,2),
    p_indice_madurez DECIMAL(4,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    parcela_existe INTEGER;
    cosecha_existente INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar que la parcela existe
        SELECT id INTO parcela_existe FROM parcela WHERE id = p_parcela_id;
        IF parcela_existe IS NULL THEN
            RAISE EXCEPTION 'La parcela % no existe', p_parcela_id;
        END IF;
        
        -- Validar que no exista cosecha para mismo año y parcela
        SELECT id INTO cosecha_existente FROM cosecha 
        WHERE parcela_id = p_parcela_id AND anio = p_anio;
        IF cosecha_existente IS NOT NULL THEN
            RAISE EXCEPTION 'Ya existe una cosecha para la parcela % en el año %', p_parcela_id, p_anio;
        END IF;
        
        -- Validar fechas
        IF p_fecha_fin < p_fecha_inicio THEN
            RAISE EXCEPTION 'La fecha fin no puede ser anterior a la fecha inicio';
        END IF;
        
        -- Validar cantidad positiva
        IF p_kg_uva <= 0 THEN
            RAISE EXCEPTION 'La cantidad de uva debe ser positiva';
        END IF;
        
        -- Insertar cosecha
        INSERT INTO cosecha (
            parcela_id, anio, fecha_inicio, fecha_fin, 
            kg_uva, temperatura_media, precipitacion, indice_madurez
        ) VALUES (
            p_parcela_id, p_anio, p_fecha_inicio, p_fecha_fin,
            p_kg_uva, p_temperatura_media, p_precipitacion, p_indice_madurez
        );
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Cosecha registrada exitosamente para parcela %, año %', p_parcela_id, p_anio;
        
    EXCEPTION
        WHEN OTHERS THEN
            -- Revertir transacción en caso de error
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 2: Crear lote desde cosecha
-- ============================================

CREATE OR REPLACE PROCEDURE sp_crear_lote_cosecha(
    p_cosecha_id INTEGER,
    p_codigo VARCHAR(30),
    p_kg_iniciales DECIMAL(10,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    cosecha_info RECORD;
    kg_disponibles DECIMAL(10,2);
    kg_usados DECIMAL(10,2);
    nuevo_lote_id INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Obtener información de la cosecha
        SELECT c.*, 
               (c.kg_uva - COALESCE(SUM(l.kg_iniciales), 0)) AS kg_disponibles
        INTO cosecha_info
        FROM cosecha c
        LEFT JOIN lote l ON c.id = l.cosecha_id
        WHERE c.id = p_cosecha_id
        GROUP BY c.id;
        
        IF cosecha_info.id IS NULL THEN
            RAISE EXCEPTION 'La cosecha % no existe', p_cosecha_id;
        END IF;
        
        -- Validar disponibilidad
        IF cosecha_info.kg_disponibles < p_kg_iniciales THEN
            RAISE EXCEPTION 'No hay suficiente uva disponible. Disponible: % kg, Solicitado: % kg', 
                cosecha_info.kg_disponibles, p_kg_iniciales;
        END IF;
        
        -- Crear lote
        INSERT INTO lote (cosecha_id, codigo, kg_iniciales, estado)
        VALUES (p_cosecha_id, p_codigo, p_kg_iniciales, 'PENDIENTE')
        RETURNING id INTO nuevo_lote_id;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Lote % creado exitosamente con ID %', p_codigo, nuevo_lote_id;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 3: Registrar fermentación de lote
-- ============================================

CREATE OR REPLACE PROCEDURE sp_registrar_fermentacion(
    p_lote_id INTEGER,
    p_recipiente_id INTEGER,
    p_fecha_inicio TIMESTAMP,
    p_fecha_fin TIMESTAMP,
    p_temperatura_promedio DECIMAL(4,2),
    p_ph_inicial DECIMAL(3,2),
    p_ph_final DECIMAL(3,2),
    p_densidad_inicial DECIMAL(4,3),
    p_densidad_final DECIMAL(4,3)
)
LANGUAGE plpgsql
AS $$
DECLARE
    lote_info RECORD;
    recipiente_existe INTEGER;
    fermentacion_existente INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar lote
        SELECT id, estado INTO lote_info FROM lote WHERE id = p_lote_id;
        IF lote_info.id IS NULL THEN
            RAISE EXCEPTION 'El lote % no existe', p_lote_id;
        END IF;
        
        IF lote_info.estado != 'PENDIENTE' THEN
            RAISE EXCEPTION 'El lote no está en estado PENDIENTE (actual: %)', lote_info.estado;
        END IF;
        
        -- Validar recipiente
        SELECT id INTO recipiente_existe FROM recipiente WHERE id = p_recipiente_id;
        IF recipiente_existe IS NULL THEN
            RAISE EXCEPTION 'El recipiente % no existe', p_recipiente_id;
        END IF;
        
        -- Validar que no exista fermentación previa para este lote
        SELECT id INTO fermentacion_existente FROM fermentacion WHERE lote_id = p_lote_id;
        IF fermentacion_existente IS NOT NULL THEN
            RAISE EXCEPTION 'El lote % ya tiene fermentación registrada', p_lote_id;
        END IF;
        
        -- Validar fechas
        IF p_fecha_fin <= p_fecha_inicio THEN
            RAISE EXCEPTION 'La fecha fin debe ser posterior a la fecha inicio';
        END IF;
        
        -- Insertar fermentación
        INSERT INTO fermentacion (
            lote_id, recipiente_id, fecha_inicio, fecha_fin,
            temperatura_promedio, ph_inicial, ph_final,
            densidad_inicial, densidad_final
        ) VALUES (
            p_lote_id, p_recipiente_id, p_fecha_inicio, p_fecha_fin,
            p_temperatura_promedio, p_ph_inicial, p_ph_final,
            p_densidad_inicial, p_densidad_final
        );
        
        -- Actualizar estado del lote
        UPDATE lote SET estado = 'FERMENTANDO' WHERE id = p_lote_id;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Fermentación registrada exitosamente para lote %', p_lote_id;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 4: Asignar barrica a lote (crianza)
-- ============================================

CREATE OR REPLACE PROCEDURE sp_asignar_barrica_lote(
    p_lote_id INTEGER,
    p_barrica_id INTEGER,
    p_fecha_inicio DATE,
    p_fecha_fin DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    lote_info RECORD;
    barrica_info RECORD;
    barrica_ocupada BOOLEAN;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar lote
        SELECT id, estado INTO lote_info FROM lote WHERE id = p_lote_id;
        IF lote_info.id IS NULL THEN
            RAISE EXCEPTION 'El lote % no existe', p_lote_id;
        END IF;
        
        IF lote_info.estado NOT IN ('FERMENTANDO', 'TERMINADO') THEN
            RAISE EXCEPTION 'El lote debe estar en estado FERMENTANDO o TERMINADO (actual: %)', lote_info.estado;
        END IF;
        
        -- Validar barrica
        SELECT id, capacidad_litros INTO barrica_info FROM barrica WHERE id = p_barrica_id;
        IF barrica_info.id IS NULL THEN
            RAISE EXCEPTION 'La barrica % no existe', p_barrica_id;
        END IF;
        
        -- Validar que barrica no esté ocupada en el periodo
        SELECT EXISTS(
            SELECT 1 FROM uso_barrica
            WHERE barrica_id = p_barrica_id
            AND (
                (p_fecha_inicio >= fecha_inicio AND p_fecha_inicio <= COALESCE(fecha_fin, '2099-12-31'))
                OR (p_fecha_fin >= fecha_inicio AND p_fecha_fin <= COALESCE(fecha_fin, '2099-12-31'))
                OR (p_fecha_inicio <= fecha_inicio AND p_fecha_fin >= COALESCE(fecha_fin, '2099-12-31'))
            )
        ) INTO barrica_ocupada;
        
        IF barrica_ocupada THEN
            RAISE EXCEPTION 'La barrica % ya está ocupada en el periodo especificado', p_barrica_id;
        END IF;
        
        -- Insertar uso de barrica
        INSERT INTO uso_barrica (barrica_id, lote_id, fecha_inicio, fecha_fin)
        VALUES (p_barrica_id, p_lote_id, p_fecha_inicio, p_fecha_fin);
        
        -- Actualizar estado del lote
        UPDATE lote SET estado = 'CRIANZA' WHERE id = p_lote_id;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Barrica % asignada exitosamente al lote %', p_barrica_id, p_lote_id;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 5: Embotellar lote (crear botellas)
-- ============================================

CREATE OR REPLACE PROCEDURE sp_embotellar_lote(
    p_lote_id INTEGER,
    p_vino_id INTEGER,
    p_fecha_embotellado DATE,
    p_cantidad_botellas INTEGER,
    p_volumen_ml INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    lote_info RECORD;
    vino_info RECORD;
    i INTEGER;
    numero_serie VARCHAR(30);
    qr_code VARCHAR(100);
    contador INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar lote
        SELECT id, estado, codigo INTO lote_info FROM lote WHERE id = p_lote_id;
        IF lote_info.id IS NULL THEN
            RAISE EXCEPTION 'El lote % no existe', p_lote_id;
        END IF;
        
        IF lote_info.estado != 'CRIANZA' THEN
            RAISE EXCEPTION 'El lote debe estar en estado CRIANZA para embotellar (actual: %)', lote_info.estado;
        END IF;
        
        -- Validar vino
        SELECT id, nombre, anio INTO vino_info FROM vino WHERE id = p_vino_id;
        IF vino_info.id IS NULL THEN
            RAISE EXCEPTION 'El vino % no existe', p_vino_id;
        END IF;
        
        -- Validar cantidad positiva
        IF p_cantidad_botellas <= 0 THEN
            RAISE EXCEPTION 'La cantidad de botellas debe ser positiva';
        END IF;
        
        -- Crear relación lote-vino si no existe
        IF NOT EXISTS (SELECT 1 FROM lote_vino WHERE lote_id = p_lote_id AND vino_id = p_vino_id) THEN
            INSERT INTO lote_vino (lote_id, vino_id, porcentaje)
            VALUES (p_lote_id, p_vino_id, 100.0);
        END IF;
        
        -- Generar botellas
        contador := 0;
        FOR i IN 1..p_cantidad_botellas LOOP
            -- Generar número de serie
            numero_serie := 'VIN-' || vino_info.anio::text || '-' || LPAD((i + 100000)::text, 6, '0');
            
            -- Generar QR code
            qr_code := 'QR-' || vino_info.anio::text || '-' || LPAD((i + 100000)::text, 6, '0');
            
            -- Insertar botella
            INSERT INTO botella (lote_id, numero_serie, fecha_embotellado, volumen_ml, estado, qr_code)
            VALUES (p_lote_id, numero_serie, p_fecha_embotellado, p_volumen_ml, 'EMBOTELLADA', qr_code);
            
            contador := contador + 1;
        END LOOP;
        
        -- Actualizar estado del lote
        UPDATE lote SET estado = 'EMBOTELLADO' WHERE id = p_lote_id;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE '% botellas creadas exitosamente para lote %, vino %', contador, p_lote_id, vino_info.nombre;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 6: Mover botella entre ubicaciones
-- ============================================

CREATE OR REPLACE PROCEDURE sp_mover_botella(
    p_botella_id INTEGER,
    p_ubicacion_destino_id INTEGER,
    p_responsable VARCHAR(100),
    p_observaciones TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    botella_info RECORD;
    ubicacion_origen_id INTEGER;
    ubicacion_destino_info RECORD;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar botella
        SELECT id, estado, lote_id INTO botella_info FROM botella WHERE id = p_botella_id;
        IF botella_info.id IS NULL THEN
            RAISE EXCEPTION 'La botella % no existe', p_botella_id;
        END IF;
        
        IF botella_info.estado IN ('DAÑADA', 'PERDIDA', 'RETIRADA') THEN
            RAISE EXCEPTION 'No se puede mover una botella en estado %', botella_info.estado;
        END IF;
        
        -- Validar ubicación destino
        SELECT id, nombre INTO ubicacion_destino_info FROM ubicacion WHERE id = p_ubicacion_destino_id;
        IF ubicacion_destino_info.id IS NULL THEN
            RAISE EXCEPTION 'La ubicación destino % no existe', p_ubicacion_destino_id;
        END IF;
        
        -- Obtener última ubicación de la botella
        SELECT ubicacion_destino_id INTO ubicacion_origen_id
        FROM movimiento_botella
        WHERE botella_id = p_botella_id
        AND fecha_llegada IS NOT NULL
        ORDER BY fecha_llegada DESC
        LIMIT 1;
        
        -- Crear movimiento
        INSERT INTO movimiento_botella (
            botella_id, ubicacion_origen_id, ubicacion_destino_id,
            fecha_salida, responsable, observaciones
        ) VALUES (
            p_botella_id, ubicacion_origen_id, p_ubicacion_destino_id,
            CURRENT_TIMESTAMP, p_responsable, p_observaciones
        );
        
        -- Actualizar estado de la botella según tipo de ubicación
        IF ubicacion_destino_info.tipo = 'TRANSPORTE' THEN
            UPDATE botella SET estado = 'EN_TRANSITO' WHERE id = p_botella_id;
        ELSIF ubicacion_destino_info.tipo IN ('CAVA', 'BODEGA') THEN
            UPDATE botella SET estado = 'ALMACENADA' WHERE id = p_botella_id;
        END IF;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Botella % movida a %', p_botella_id, ubicacion_destino_info.nombre;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 7: Registrar llegada de botella (completar movimiento)
-- ============================================

CREATE OR REPLACE PROCEDURE sp_registrar_llegada_botella(
    p_botella_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    movimiento_pendiente_id INTEGER;
    ubicacion_destino_id INTEGER;
    ubicacion_info RECORD;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Buscar movimiento pendiente (sin fecha_llegada)
        SELECT id, ubicacion_destino_id INTO movimiento_pendiente_id, ubicacion_destino_id
        FROM movimiento_botella
        WHERE botella_id = p_botella_id AND fecha_llegada IS NULL
        ORDER BY fecha_salida DESC
        LIMIT 1;
        
        IF movimiento_pendiente_id IS NULL THEN
            RAISE EXCEPTION 'No hay movimiento pendiente para la botella %', p_botella_id;
        END IF;
        
        -- Obtener información de la ubicación destino
        SELECT id, nombre, tipo INTO ubicacion_info FROM ubicacion WHERE id = ubicacion_destino_id;
        
        -- Actualizar movimiento con fecha de llegada
        UPDATE movimiento_botella
        SET fecha_llegada = CURRENT_TIMESTAMP
        WHERE id = movimiento_pendiente_id;
        
        -- Actualizar estado de la botella
        IF ubicacion_info.tipo IN ('CAVA', 'BODEGA') THEN
            UPDATE botella SET estado = 'ALMACENADA' WHERE id = p_botella_id;
        END IF;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Llegada registrada para botella % en %', p_botella_id, ubicacion_info.nombre;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 8: Registrar degustación completa
-- ============================================

CREATE OR REPLACE PROCEDURE sp_registrar_degustacion(
    p_botella_id INTEGER,
    p_catador_id INTEGER,
    p_fecha DATE,
    p_temperatura_servicio DECIMAL(4,2),
    p_puntuacion_global DECIMAL(4,2),
    p_observaciones TEXT,
    p_aroma DECIMAL(4,2),
    p_acidez DECIMAL(4,2),
    p_cuerpo DECIMAL(4,2),
    p_taninos DECIMAL(4,2),
    p_persistencia DECIMAL(4,2),
    p_complejidad DECIMAL(4,2),
    p_equilibrio DECIMAL(4,2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    botella_info RECORD;
    catador_info RECORD;
    degustacion_id INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar botella
        SELECT id, estado INTO botella_info FROM botella WHERE id = p_botella_id;
        IF botella_info.id IS NULL THEN
            RAISE EXCEPTION 'La botella % no existe', p_botella_id;
        END IF;
        
        IF botella_info.estado IN ('PERDIDA', 'RETIRADA') THEN
            RAISE EXCEPTION 'No se puede degustar una botella en estado %', botella_info.estado;
        END IF;
        
        -- Validar catador
        SELECT id, nombre INTO catador_info FROM catador WHERE id = p_catador_id;
        IF catador_info.id IS NULL THEN
            RAISE EXCEPTION 'El catador % no existe', p_catador_id;
        END IF;
        
        -- Validar puntuación
        IF p_puntuacion_global < 0 OR p_puntuacion_global > 100 THEN
            RAISE EXCEPTION 'La puntuación global debe estar entre 0 y 100';
        END IF;
        
        -- Insertar degustación
        INSERT INTO degustacion (
            botella_id, catador_id, fecha, temperatura_servicio,
            puntuacion_global, observaciones
        ) VALUES (
            p_botella_id, p_catador_id, p_fecha, p_temperatura_servicio,
            p_puntuacion_global, p_observaciones
        ) RETURNING id INTO degustacion_id;
        
        -- Insertar evaluación sensorial
        INSERT INTO evaluacion_sensorial (
            degustacion_id, aroma, acidez, cuerpo, taninos,
            persistencia, complejidad, equilibrio
        ) VALUES (
            degustacion_id, p_aroma, p_acidez, p_cuerpo, p_taninos,
            p_persistencia, p_complejidad, p_equilibrio
        );
        
        -- Si la botella estaba en estado EMBOTELLADA, actualizarla
        IF botella_info.estado = 'EMBOTELLADA' THEN
            UPDATE botella SET estado = 'ALMACENADA' WHERE id = p_botella_id;
        END IF;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Degustación registrada exitosamente. ID: %, Puntuación: %', degustacion_id, p_puntuacion_global;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 9: Registrar incidente en botella
-- ============================================

CREATE OR REPLACE PROCEDURE sp_registrar_incidente(
    p_botella_id INTEGER,
    p_tipo tipo_incidente_enum,
    p_fecha_inicio TIMESTAMP,
    p_fecha_fin TIMESTAMP,
    p_descripcion TEXT,
    p_severidad severidad_enum
)
LANGUAGE plpgsql
AS $$
DECLARE
    botella_info RECORD;
    incidente_id INTEGER;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar botella
        SELECT id, estado INTO botella_info FROM botella WHERE id = p_botella_id;
        IF botella_info.id IS NULL THEN
            RAISE EXCEPTION 'La botella % no existe', p_botella_id;
        END IF;
        
        -- Validar fechas
        IF p_fecha_fin IS NOT NULL AND p_fecha_fin < p_fecha_inicio THEN
            RAISE EXCEPTION 'La fecha fin no puede ser anterior a la fecha inicio';
        END IF;
        
        -- Insertar incidente
        INSERT INTO incidente (
            botella_id, tipo, fecha_inicio, fecha_fin,
            descripcion, severidad, resuelto
        ) VALUES (
            p_botella_id, p_tipo, p_fecha_inicio, p_fecha_fin,
            p_descripcion, p_severidad, FALSE
        ) RETURNING id INTO incidente_id;
        
        -- Si el incidente es severo, actualizar estado de la botella
        IF p_severidad IN ('ALTA', 'CRITICA') AND p_tipo IN ('BOTELLA_DAÑADA', 'ROTURA') THEN
            UPDATE botella SET estado = 'DAÑADA' WHERE id = p_botella_id;
        END IF;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Incidente registrado exitosamente. ID: %, Tipo: %', incidente_id, p_tipo;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 10: Resolver incidente
-- ============================================

CREATE OR REPLACE PROCEDURE sp_resolver_incidente(
    p_incidente_id INTEGER,
    p_fecha_fin TIMESTAMP
)
LANGUAGE plpgsql
AS $$
DECLARE
    incidente_info RECORD;
BEGIN
    -- Iniciar transacción
    BEGIN
        -- Validar incidente
        SELECT id, botella_id, tipo, severidad INTO incidente_info 
        FROM incidente WHERE id = p_incidente_id;
        
        IF incidente_info.id IS NULL THEN
            RAISE EXCEPTION 'El incidente % no existe', p_incidente_id;
        END IF;
        
        IF incidente_info.resuelto = true THEN
            RAISE EXCEPTION 'El incidente % ya está resuelto', p_incidente_id;
        END IF;
        
        -- Actualizar incidente
        UPDATE incidente
        SET fecha_fin = p_fecha_fin, resuelto = true
        WHERE id = p_incidente_id;
        
        -- Confirmar transacción
        COMMIT;
        
        RAISE NOTICE 'Incidente % resuelto exitosamente', p_incidente_id;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 11: Generar pasaporte digital de botella
-- ============================================

CREATE OR REPLACE PROCEDURE sp_generar_pasaporte_botella(p_numero_serie VARCHAR(30))
LANGUAGE plpgsql
AS $$
DECLARE
    botella_id INTEGER;
    lote_id INTEGER;
    vino_id INTEGER;
BEGIN
    -- Obtener ID de botella
    SELECT id INTO botella_id FROM botella WHERE numero_serie = p_numero_serie;
    
    IF botella_id IS NULL THEN
        RAISE EXCEPTION 'La botella % no existe', p_numero_serie;
    END IF;
    
    -- Mostrar información completa (usando RAISE NOTICE para cada sección)
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'PASAPORTE DIGITAL: %', p_numero_serie;
    RAISE NOTICE '===========================================';
    
    -- Información de viñedo
    RAISE NOTICE '';
    RAISE NOTICE 'VIÑEDO:';
    FOR rec IN 
        SELECT vi.nombre, vi.ubicacion, vi.pais, vi.region
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN cosecha c ON l.cosecha_id = c.id
        JOIN parcela p ON c.parcela_id = p.id
        JOIN viniedo vi ON p.viniedo_id = vi.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Nombre: %', rec.nombre;
        RAISE NOTICE '  Ubicación: %', rec.ubicacion;
        RAISE NOTICE '  País: %', rec.pais;
        RAISE NOTICE '  Región: %', rec.region;
    END LOOP;
    
    -- Información de parcela
    RAISE NOTICE '';
    RAISE NOTICE 'PARCELA:';
    FOR rec IN 
        SELECT p.codigo, p.hectareas, p.orientacion
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN cosecha c ON l.cosecha_id = c.id
        JOIN parcela p ON c.parcela_id = p.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Código: %', rec.codigo;
        RAISE NOTICE '  Hectáreas: %', rec.hectareas;
        RAISE NOTICE '  Orientación: %', rec.orientacion;
    END LOOP;
    
    -- Información de cosecha
    RAISE NOTICE '';
    RAISE NOTICE 'COSECHA:';
    FOR rec IN 
        SELECT c.anio, c.kg_uva, c.temperatura_media, c.precipitacion, c.indice_madurez
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN cosecha c ON l.cosecha_id = c.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Año: %', rec.anio;
        RAISE NOTICE '  Kg uva: %', rec.kg_uva;
        RAISE NOTICE '  Temp. media: %°C', rec.temperatura_media;
        RAISE NOTICE '  Precipitación: %mm', rec.precipitacion;
        RAISE NOTICE '  Índice madurez: %', rec.indice_madurez;
    END LOOP;
    
    -- Información de lote
    RAISE NOTICE '';
    RAISE NOTICE 'LOTE:';
    FOR rec IN 
        SELECT l.codigo, l.kg_iniciales, l.estado
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Código: %', rec.codigo;
        RAISE NOTICE '  Kg iniciales: %', rec.kg_iniciales;
        RAISE NOTICE '  Estado: %', rec.estado;
    END LOOP;
    
    -- Información de vino
    RAISE NOTICE '';
    RAISE NOTICE 'VINO:';
    FOR rec IN 
        SELECT v.nombre, v.anio, v.tipo
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN lote_vino lv ON l.id = lv.lote_id
        JOIN vino v ON lv.vino_id = v.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Nombre: %', rec.nombre;
        RAISE NOTICE '  Año: %', rec.anio;
        RAISE NOTICE '  Tipo: %', rec.tipo;
    END LOOP;
    
    -- Variedades
    RAISE NOTICE '';
    RAISE NOTICE 'VARIEDADES:';
    FOR rec IN 
        SELECT vu.nombre, vv.porcentaje
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN lote_vino lv ON l.id = lv.lote_id
        JOIN vino v ON lv.vino_id = v.id
        JOIN vino_variedad vv ON v.id = vv.vino_id
        JOIN variedad_uva vu ON vv.variedad_id = vu.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  %: %%%', rec.nombre, rec.porcentaje;
    END LOOP;
    
    -- Fermentación
    RAISE NOTICE '';
    RAISE NOTICE 'FERMENTACIÓN:';
    FOR rec IN 
        SELECT f.temperatura_promedio, f.ph_inicial, f.ph_final
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN fermentacion f ON l.id = f.lote_id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Temp. promedio: %°C', rec.temperatura_promedio;
        RAISE NOTICE '  pH inicial: %', rec.ph_inicial;
        RAISE NOTICE '  pH final: %', rec.ph_final;
    END LOOP;
    
    -- Barrica
    RAISE NOTICE '';
    RAISE NOTICE 'BARRICA:';
    FOR rec IN 
        SELECT barr.codigo, barr.material, barr.capacidad_litros,
               ub.fecha_inicio, ub.fecha_fin
        FROM botella b
        JOIN lote l ON b.lote_id = l.id
        JOIN uso_barrica ub ON l.id = ub.lote_id
        JOIN barrica barr ON ub.barrica_id = barr.id
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Código: %', rec.codigo;
        RAISE NOTICE '  Material: %', rec.material;
        RAISE NOTICE '  Capacidad: %L', rec.capacidad_litros;
        RAISE NOTICE '  Periodo: % a %', rec.fecha_inicio, COALESCE(rec.fecha_fin, 'actualidad');
    END LOOP;
    
    -- Embotellado
    RAISE NOTICE '';
    RAISE NOTICE 'EMBOTELLADO:';
    FOR rec IN 
        SELECT b.fecha_embotellado, b.volumen_ml, b.estado
        FROM botella b
        WHERE b.id = botella_id
    LOOP
        RAISE NOTICE '  Fecha: %', rec.fecha_embotellado;
        RAISE NOTICE '  Volumen: %ml', rec.volumen_ml;
        RAISE NOTICE '  Estado actual: %', rec.estado;
    END LOOP;
    
    -- Incidentes
    RAISE NOTICE '';
    RAISE NOTICE 'INCIDENTES:';
    FOR rec IN 
        SELECT i.tipo, i.severidad, i.descripcion, i.resuelto
        FROM incidente i
        WHERE i.botella_id = botella_id
    LOOP
        RAISE NOTICE '  Tipo: %', rec.tipo;
        RAISE NOTICE '  Severidad: %', rec.severidad;
        RAISE NOTICE '  Descripción: %', rec.descripcion;
        RAISE NOTICE '  Resuelto: %', rec.resuelto;
    END LOOP;
    
    -- Degustaciones
    RAISE NOTICE '';
    RAISE NOTICE 'DEGUSTACIONES:';
    FOR rec IN 
        SELECT c.nombre AS catador, d.fecha, d.puntuacion_global
        FROM degustacion d
        JOIN catador c ON d.catador_id = c.id
        WHERE d.botella_id = botella_id
        ORDER BY d.fecha
    LOOP
        RAISE NOTICE '  Catador: %', rec.catador;
        RAISE NOTICE '  Fecha: %', rec.fecha;
        RAISE NOTICE '  Puntuación: %', rec.puntuacion_global;
    END LOOP;
    
    -- Análisis químico
    RAISE NOTICE '';
    RAISE NOTICE 'ANÁLISIS QUÍMICO:';
    FOR rec IN 
        SELECT aq.fecha, aq.ph, aq.alcohol, aq.acidez_total
        FROM analisis_quimico aq
        WHERE aq.botella_id = botella_id
        ORDER BY aq.fecha DESC
        LIMIT 1
    LOOP
        RAISE NOTICE '  Fecha: %', rec.fecha;
        RAISE NOTICE '  pH: %', rec.ph;
        RAISE NOTICE '  Alcohol: %%%', rec.alcohol;
        RAISE NOTICE '  Acidez total: %g/L', rec.acidez_total;
    END LOOP;
    
    RAISE NOTICE '';
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'FIN DEL PASAPORTE DIGITAL';
    RAISE NOTICE '===========================================';
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error al generar pasaporte: %', SQLERRM;
END;
$$;

-- ============================================
-- PROCEDIMIENTO 12: Reporte de anomalías en parcela
-- ============================================

CREATE OR REPLACE PROCEDURE sp_reportar_anomalias_parcela(
    p_parcela_id INTEGER,
    p_fecha_inicio TIMESTAMP,
    p_fecha_fin TIMESTAMP
)
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'REPORTE DE ANOMALÍAS - PARCELA %', p_parcela_id;
    RAISE NOTICE 'Periodo: % a %', p_fecha_inicio, p_fecha_fin;
    RAISE NOTICE '===========================================';
    
    -- Anomalías de temperatura
    RAISE NOTICE '';
    RAISE NOTICE 'ANOMALÍAS DE TEMPERATURA:';
    FOR rec IN 
        SELECT ms.timestamp, ms.valor,
               AVG(ms.valor) OVER (ORDER BY ms.timestamp ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS media_movil,
               STDDEV(ms.valor) OVER (ORDER BY ms.timestamp ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS desviacion
        FROM medicion_sensor ms
        JOIN sensor s ON ms.sensor_id = s.id
        WHERE s.parcela_id = p_parcela_id
        AND s.tipo = 'TEMPERATURA'
        AND ms.timestamp BETWEEN p_fecha_inicio AND p_fecha_fin
        AND ABS(ms.valor - AVG(ms.valor) OVER (ORDER BY ms.timestamp ROWS BETWEEN 5 PRECEDING AND CURRENT ROW)) > 
            2 * STDDEV(ms.valor) OVER (ORDER BY ms.timestamp ROWS BETWEEN 5 PRECEDING AND CURRENT ROW)
    LOOP
        RAISE NOTICE '  Timestamp: %, Valor: %°C, Media móvil: %°C, Desviación: %°C', 
            rec.timestamp, rec.valor, ROUND(rec.media_movil, 2), ROUND(rec.desviacion, 2);
    END LOOP;
    
    -- Anomalías de humedad
    RAISE NOTICE '';
    RAISE NOTICE 'ANOMALÍAS DE HUMEDAD:';
    FOR rec IN 
        SELECT ms.timestamp, ms.valor,
               AVG(ms.valor) OVER (ORDER BY ms.timestamp ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS media_movil
        FROM medicion_sensor ms
        JOIN sensor s ON ms.sensor_id = s.id
        WHERE s.parcela_id = p_parcela_id
        AND s.tipo = 'HUMEDAD'
        AND ms.timestamp BETWEEN p_fecha_inicio AND p_fecha_fin
        AND ms.valor < 30 OR ms.valor > 90
    LOOP
        RAISE NOTICE '  Timestamp: %, Valor: %%%, Media móvil: %%%', 
            rec.timestamp, rec.valor, ROUND(rec.media_movil, 2);
    END LOOP;
    
    RAISE NOTICE '';
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'FIN DEL REPORTE';
    RAISE NOTICE '===========================================';
END;
$$;

-- ============================================
-- COMENTARIOS DE DOCUMENTACIÓN
-- ============================================

COMMENT ON PROCEDURE sp_registrar_cosecha IS 'Registra una nueva cosecha con validaciones de integridad';
COMMENT ON PROCEDURE sp_crear_lote_cosecha IS 'Crea un lote a partir de una cosecha verificando disponibilidad';
COMMENT ON PROCEDURE sp_registrar_fermentacion IS 'Registra el proceso de fermentación de un lote';
COMMENT ON PROCEDURE sp_asignar_barrica_lote IS 'Asigna una barrica para crianza de un lote';
COMMENT ON PROCEDURE sp_embotellar_lote IS 'Embotella un lote creando múltiples botellas individuales';
COMMENT ON PROCEDURE sp_mover_botella IS 'Registra el movimiento de una botella entre ubicaciones';
COMMENT ON PROCEDURE sp_registrar_llegada_botella IS 'Completa un movimiento registrando la llegada de la botella';
COMMENT ON PROCEDURE sp_registrar_degustacion IS 'Registra una degustación completa con evaluación sensorial';
COMMENT ON PROCEDURE sp_registrar_incidente IS 'Registra un incidente en una botella';
COMMENT ON PROCEDURE sp_resolver_incidente IS 'Marca un incidente como resuelto';
COMMENT ON PROCEDURE sp_generar_pasaporte_botella IS 'Genera el pasaporte digital completo de una botella';
COMMENT ON PROCEDURE sp_reportar_anomalias_parcela IS 'Genera un reporte de anomalías detectadas por sensores en una parcela';
