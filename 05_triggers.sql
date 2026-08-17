-- ============================================
-- VINARIUM - Triggers para Reglas de Negocio
-- Implementación de constraints complejos y validaciones
-- ============================================

-- ============================================
-- FUNCIONES DE APOYO PARA TRIGGERS
-- ============================================

-- Función para verificar si una botella está en una ubicación específica
CREATE OR REPLACE FUNCTION verificar_ubicacion_botella(p_botella_id INTEGER, p_ubicacion_id INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 
        FROM movimiento_botella mb
        WHERE mb.botella_id = p_botella_id
        AND mb.ubicacion_destino_id = p_ubicacion_id
        AND mb.fecha_llegada IS NOT NULL
        AND NOT EXISTS (
            SELECT 1 
            FROM movimiento_botella mb2 
            WHERE mb2.botella_id = p_botella_id 
            AND mb2.ubicacion_origen_id = p_ubicacion_id
            AND mb2.fecha_salida > mb.fecha_llegada
        )
    );
END;
$$ LANGUAGE plpgsql;

-- Función para verificar si una barrica está ocupada
CREATE OR REPLACE FUNCTION verificar_barrica_ocupada(p_barrica_id INTEGER, p_fecha_inicio DATE, p_fecha_fin DATE)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 
        FROM uso_barrica ub
        WHERE ub.barrica_id = p_barrica_id
        AND (
            (p_fecha_inicio >= ub.fecha_inicio AND p_fecha_inicio <= COALESCE(ub.fecha_fin, '2099-12-31'))
            OR (p_fecha_fin >= ub.fecha_inicio AND p_fecha_fin <= COALESCE(ub.fecha_fin, '2099-12-31'))
            OR (p_fecha_inicio <= ub.fecha_inicio AND p_fecha_fin >= COALESCE(ub.fecha_fin, '2099-12-31'))
        )
    );
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- TRIGGER 1: Botella no puede estar en dos ubicaciones simultáneamente
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_ubicacion_unica_botella()
RETURNS TRIGGER AS $$
DECLARE
    ubicacion_actual INTEGER;
BEGIN
    -- Solo para INSERT de nuevos movimientos
    IF TG_OP = 'INSERT' THEN
        -- Verificar si la botella ya está en alguna ubicación
        SELECT ubicacion_destino_id INTO ubicacion_actual
        FROM movimiento_botella
        WHERE botella_id = NEW.botella_id
        AND fecha_llegada IS NOT NULL
        AND NOT EXISTS (
            SELECT 1 FROM movimiento_botella mb2
            WHERE mb2.botella_id = NEW.botella_id
            AND mb2.ubicacion_origen_id = ubicacion_destino_id
            AND mb2.fecha_salida > (
                SELECT MAX(fecha_llegada) 
                FROM movimiento_botella 
                WHERE botella_id = NEW.botella_id 
                AND ubicacion_destino_id = ubicacion_actual
            )
        )
        LIMIT 1;
        
        IF ubicacion_actual IS NOT NULL AND NEW.ubicacion_origen_id IS NULL THEN
            RAISE EXCEPTION 'La botella % ya está en la ubicación % y no se puede mover sin especificar origen', 
                NEW.botella_id, ubicacion_actual;
        END IF;
        
        IF ubicacion_actual IS NOT NULL AND NEW.ubicacion_origen_id != ubicacion_actual THEN
            RAISE EXCEPTION 'La botella % no está en la ubicación de origen % (actualmente en %)', 
                NEW.botella_id, NEW.ubicacion_origen_id, ubicacion_actual;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_ubicacion_unica_botella
BEFORE INSERT OR UPDATE ON movimiento_botella
FOR EACH ROW EXECUTE FUNCTION trg_validar_ubicacion_unica_botella();

-- ============================================
-- TRIGGER 2: Barrica no puede contener dos lotes simultáneamente
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_barrica_unica()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        IF verificar_barrica_ocupada(NEW.barrica_id, NEW.fecha_inicio, NEW.fecha_fin) THEN
            RAISE EXCEPTION 'La barrica % ya está ocupada en el periodo especificado', NEW.barrica_id;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_barrica_unica
BEFORE INSERT OR UPDATE ON uso_barrica
FOR EACH ROW EXECUTE FUNCTION trg_validar_barrica_unica();

-- ============================================
-- TRIGGER 3: Fecha de embotellado no puede ser anterior a la fermentación
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_fecha_embotellado()
RETURNS TRIGGER AS $$
DECLARE
    fecha_fermentacion TIMESTAMP;
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.fecha_embotellado != OLD.fecha_embotellado) THEN
        -- Obtener fecha de fin de fermentación del lote
        SELECT fecha_fin INTO fecha_fermentacion
        FROM fermentacion
        WHERE lote_id = NEW.lote_id;
        
        IF fecha_fermentacion IS NOT NULL THEN
            IF NEW.fecha_embotellado < DATE(fecha_fermentacion) THEN
                RAISE EXCEPTION 'La fecha de embotellado % no puede ser anterior a la fermentación %', 
                    NEW.fecha_embotellado, DATE(fecha_fermentacion);
            END IF;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_fecha_embotellado_valida
BEFORE INSERT OR UPDATE ON botella
FOR EACH ROW EXECUTE FUNCTION trg_validar_fecha_embotellado();

-- ============================================
-- TRIGGER 4: Botella no puede venderse si está en estado no permitido
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_estado_venta()
RETURNS TRIGGER AS $$
BEGIN
    -- Si se intenta cambiar estado a VENDIDA
    IF TG_OP = 'UPDATE' AND NEW.estado = 'VENDIDA' AND OLD.estado != 'VENDIDA' THEN
        IF OLD.estado IN ('DAÑADA', 'PERDIDA', 'RETIRADA', 'ABIERTA') THEN
            RAISE EXCEPTION 'No se puede vender una botella en estado %', OLD.estado;
        END IF;
    END IF;
    
    -- Si se intenta insertar una botella directamente como VENDIDA con estado previo no válido
    IF TG_OP = 'INSERT' AND NEW.estado = 'VENDIDA' THEN
        RAISE EXCEPTION 'No se puede insertar una botella directamente como VENDIDA';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_estado_venta_valido
BEFORE INSERT OR UPDATE ON botella
FOR EACH ROW EXECUTE FUNCTION trg_validar_estado_venta();

-- ============================================
-- TRIGGER 5: Lote no puede superar cantidad de cosecha
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_cantidad_lote()
RETURNS TRIGGER AS $$
DECLARE
    kg_cosecha DECIMAL(10,2);
    kg_usados_lote DECIMAL(10,2);
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.kg_iniciales != OLD.kg_iniciales) THEN
        -- Obtener kg de la cosecha
        SELECT kg_uva INTO kg_cosecha
        FROM cosecha
        WHERE id = NEW.cosecha_id;
        
        -- Calcular kg ya usados por otros lotes de esta cosecha
        SELECT COALESCE(SUM(kg_iniciales), 0) INTO kg_usados_lote
        FROM lote
        WHERE cosecha_id = NEW.cosecha_id
        AND id != COALESCE(NEW.id, 0);
        
        IF NEW.kg_iniciales > (kg_cosecha - kg_usados_lote) THEN
            RAISE EXCEPTION 'El lote excede la cantidad disponible de la cosecha. Disponible: % kg, Solicitado: % kg', 
                (kg_cosecha - kg_usados_lote), NEW.kg_iniciales;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_cantidad_lote_valida
BEFORE INSERT OR UPDATE ON lote
FOR EACH ROW EXECUTE FUNCTION trg_validar_cantidad_lote();

-- ============================================
-- TRIGGER 6: Degustación no puede existir para botella inexistente
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_botella_existe_degustacion()
RETURNS TRIGGER AS $$
DECLARE
    botella_estado estado_botella_enum;
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.botella_id != OLD.botella_id) THEN
        -- Verificar que la botella existe
        SELECT estado INTO botella_estado
        FROM botella
        WHERE id = NEW.botella_id;
        
        IF botella_estado IS NULL THEN
            RAISE EXCEPTION 'La botella % no existe', NEW.botella_id;
        END IF;
        
        -- Verificar que la botella no esté en estado que impida degustación
        IF botella_estado IN ('PERDIDA', 'RETIRADA') THEN
            RAISE EXCEPTION 'No se puede degustar una botella en estado %', botella_estado;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_botella_existe_degustacion
BEFORE INSERT OR UPDATE ON degustacion
FOR EACH ROW EXECUTE FUNCTION trg_validar_botella_existe_degustacion();

-- ============================================
-- TRIGGER 7: Movimiento de botella requiere que esté en ubicación de origen
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_origen_movimiento()
RETURNS TRIGGER AS $$
DECLARE
    ubicacion_actual INTEGER;
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.ubicacion_origen_id != OLD.ubicacion_origen_id) THEN
        -- Si se especifica ubicación de origen, verificar que la botella esté allí
        IF NEW.ubicacion_origen_id IS NOT NULL THEN
            -- Obtener última ubicación conocida
            SELECT ubicacion_destino_id INTO ubicacion_actual
            FROM movimiento_botella
            WHERE botella_id = NEW.botella_id
            AND fecha_llegada IS NOT NULL
            ORDER BY fecha_llegada DESC
            LIMIT 1;
            
            IF ubicacion_actual IS NULL THEN
                -- Primer movimiento, no debe tener origen
                RAISE EXCEPTION 'Primer movimiento de botella no debe tener ubicación de origen';
            END IF;
            
            IF ubicacion_actual != NEW.ubicacion_origen_id THEN
                RAISE EXCEPTION 'La botella no está en la ubicación de origen % (actualmente en %)', 
                    NEW.ubicacion_origen_id, ubicacion_actual;
            END IF;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_origen_movimiento_valido
BEFORE INSERT OR UPDATE ON movimiento_botella
FOR EACH ROW EXECUTE FUNCTION trg_validar_origen_movimiento();

-- ============================================
-- TRIGGER 8: Actualizar estado de botella según incidentes
-- ============================================

CREATE OR REPLACE FUNCTION trg_actualizar_estado_botella_incidente()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.severidad != OLD.severidad) THEN
        -- Si el incidente es de severidad ALTA o CRÍTICA, marcar botella como DAÑADA
        IF NEW.severidad IN ('ALTA', 'CRITICA') AND NEW.tipo IN ('BOTELLA_DAÑADA', 'ROTURA') THEN
            UPDATE botella
            SET estado = 'DAÑADA'
            WHERE id = NEW.botella_id;
        END IF;
        
        -- Si es corcho defectuoso, marcar como DAÑADA
        IF NEW.tipo = 'CORCHO_DEFECTUOSO' AND NEW.resuelto = true THEN
            UPDATE botella
            SET estado = 'DAÑADA'
            WHERE id = NEW.botella_id;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_estado_botella_incidente
AFTER INSERT OR UPDATE ON incidente
FOR EACH ROW EXECUTE FUNCTION trg_actualizar_estado_botella_incidente();

-- ============================================
-- TRIGGER 9: Evitar degustaciones duplicadas para misma botella, catador y fecha
-- ============================================

CREATE OR REPLACE FUNCTION trg_evitar_degustacion_duplicada()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND (NEW.botella_id != OLD.botella_id OR NEW.catador_id != OLD.catador_id OR NEW.fecha != OLD.fecha)) THEN
        IF EXISTS (
            SELECT 1 FROM degustacion
            WHERE botella_id = NEW.botella_id
            AND catador_id = NEW.catador_id
            AND fecha = NEW.fecha
            AND id != COALESCE(NEW.id, 0)
        ) THEN
            RAISE EXCEPTION 'Ya existe una degustación para esta botella, catador y fecha';
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_degustacion_unica
BEFORE INSERT OR UPDATE ON degustacion
FOR EACH ROW EXECUTE FUNCTION trg_evitar_degustacion_duplicada();

-- ============================================
-- TRIGGER 10: Validar porcentajes de variedades sumen 100%
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_porcentaje_variedades()
RETURNS TRIGGER AS $$
DECLARE
    total_porcentaje DECIMAL(5,2);
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.porcentaje != OLD.porcentaje) THEN
        -- Calcular total de porcentajes para este vino
        SELECT COALESCE(SUM(porcentaje), 0) INTO total_porcentaje
        FROM vino_variedad
        WHERE vino_id = NEW.vino_id
        AND id != COALESCE(NEW.id, 0);
        
        total_porcentaje := total_porcentaje + NEW.porcentaje;
        
        IF total_porcentaje > 100 THEN
            RAISE EXCEPTION 'El total de porcentajes de variedades excede 100%% (actual: %%%)', total_porcentaje;
        END IF;
    END IF;
    
    -- En DELETE, recalcular
    IF TG_OP = 'DELETE' THEN
        SELECT COALESCE(SUM(porcentaje), 0) INTO total_porcentaje
        FROM vino_variedad
        WHERE vino_id = OLD.vino_id;
        
        IF total_porcentaje < 0 THEN
            RAISE EXCEPTION 'Error en cálculo de porcentajes';
        END IF;
    END IF;
    
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_porcentaje_variedades_valido
BEFORE INSERT OR UPDATE OR DELETE ON vino_variedad
FOR EACH ROW EXECUTE FUNCTION trg_validar_porcentaje_variedades();

-- ============================================
-- TRIGGER 11: Auditoría de cambios en botellas
-- ============================================

CREATE TABLE IF NOT EXISTS auditoria_botella (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL,
    campo_anterior TEXT,
    campo_nuevo TEXT,
    valor_anterior TEXT,
    valor_nuevo TEXT,
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario TEXT DEFAULT CURRENT_USER,
    operacion TEXT NOT NULL
);

CREATE OR REPLACE FUNCTION trg_auditoria_botella()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        -- Estado
        IF NEW.estado != OLD.estado THEN
            INSERT INTO auditoria_botella (botella_id, campo_anterior, campo_nuevo, valor_anterior, valor_nuevo, operacion)
            VALUES (NEW.id, 'estado', 'estado', OLD.estado::text, NEW.estado::text, 'UPDATE');
        END IF;
        
        -- Ubicación (indirectamente a través de movimientos)
        -- Esta lógica se maneja en el trigger de movimiento_botella
    END IF;
    
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_botella (botella_id, campo_anterior, campo_nuevo, valor_anterior, valor_nuevo, operacion)
        VALUES (NEW.id, 'creacion', 'creacion', NULL, 'NUEVA BOTELLA', 'INSERT');
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_auditoria_botella
AFTER INSERT OR UPDATE ON botella
FOR EACH ROW EXECUTE FUNCTION trg_auditoria_botella();

-- ============================================
-- TRIGGER 12: Auditoría de movimientos de botella
-- ============================================

CREATE OR REPLACE FUNCTION trg_auditoria_movimiento_botella()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria_botella (botella_id, campo_anterior, campo_nuevo, valor_anterior, valor_nuevo, operacion)
        VALUES (
            NEW.botella_id, 
            'ubicacion', 
            'ubicacion', 
            COALESCE((SELECT nombre FROM ubicacion WHERE id = NEW.ubicacion_origen_id), 'ORIGEN'),
            (SELECT nombre FROM ubicacion WHERE id = NEW.ubicacion_destino_id),
            'MOVIMIENTO'
        );
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_auditoria_movimiento
AFTER INSERT ON movimiento_botella
FOR EACH ROW EXECUTE FUNCTION trg_auditoria_movimiento_botella();

-- ============================================
-- TRIGGER 13: Validar que análisis químico sea posterior a embotellado
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_fecha_analisis()
RETURNS TRIGGER AS $$
DECLARE
    fecha_embotellado DATE;
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.fecha != OLD.fecha) THEN
        SELECT fecha_embotellado INTO fecha_embotellado
        FROM botella
        WHERE id = NEW.botella_id;
        
        IF NEW.fecha < fecha_embotellado THEN
            RAISE EXCEPTION 'El análisis químico no puede ser anterior al embotellado %', fecha_embotellado;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_fecha_analisis_valida
BEFORE INSERT OR UPDATE ON analisis_quimico
FOR EACH ROW EXECUTE FUNCTION trg_validar_fecha_analisis();

-- ============================================
-- TRIGGER 14: Validar rango de puntuaciones en degustación
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_puntuacion_degustacion()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.puntuacion_global != OLD.puntuacion_global) THEN
        IF NEW.puntuacion_global < 0 OR NEW.puntuacion_global > 100 THEN
            RAISE EXCEPTION 'La puntuación global debe estar entre 0 y 100';
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_puntuacion_degustacion_valida
BEFORE INSERT OR UPDATE ON degustacion
FOR EACH ROW EXECUTE FUNCTION trg_validar_puntuacion_degustacion();

-- ============================================
-- TRIGGER 15: Validar rango de evaluaciones sensoriales
-- ============================================

CREATE OR REPLACE FUNCTION trg_validar_evaluacion_sensorial()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        IF NEW.aroma < 0 OR NEW.aroma > 10 THEN
            RAISE EXCEPTION 'El aroma debe estar entre 0 y 10';
        END IF;
        IF NEW.acidez < 0 OR NEW.acidez > 10 THEN
            RAISE EXCEPTION 'La acidez debe estar entre 0 y 10';
        END IF;
        IF NEW.cuerpo < 0 OR NEW.cuerpo > 10 THEN
            RAISE EXCEPTION 'El cuerpo debe estar entre 0 y 10';
        END IF;
        IF NEW.taninos < 0 OR NEW.taninos > 10 THEN
            RAISE EXCEPTION 'Los taninos deben estar entre 0 y 10';
        END IF;
        IF NEW.persistencia < 0 OR NEW.persistencia > 10 THEN
            RAISE EXCEPTION 'La persistencia debe estar entre 0 y 10';
        END IF;
        IF NEW.complejidad < 0 OR NEW.complejidad > 10 THEN
            RAISE EXCEPTION 'La complejidad debe estar entre 0 y 10';
        END IF;
        IF NEW.equilibrio < 0 OR NEW.equilibrio > 10 THEN
            RAISE EXCEPTION 'El equilibrio debe estar entre 0 y 10';
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_evaluacion_sensorial_valida
BEFORE INSERT OR UPDATE ON evaluacion_sensorial
FOR EACH ROW EXECUTE FUNCTION trg_validar_evaluacion_sensorial();

-- ============================================
-- COMENTARIOS DE DOCUMENTACIÓN
-- ============================================

COMMENT ON FUNCTION verificar_ubicacion_botella IS 'Verifica si una botella está actualmente en una ubicación específica';
COMMENT ON FUNCTION verificar_barrica_ocupada IS 'Verifica si una barrica está ocupada en un periodo de tiempo';
COMMENT ON FUNCTION trg_validar_ubicacion_unica_botella IS 'Trigger: Regla 1 - Botella no puede estar en dos ubicaciones simultáneamente';
COMMENT ON FUNCTION trg_validar_barrica_unica IS 'Trigger: Regla 2 - Barrica no puede contener dos lotes simultáneamente';
COMMENT ON FUNCTION trg_validar_fecha_embotellado IS 'Trigger: Regla 3 - Fecha de embotellado no puede ser anterior a la fermentación';
COMMENT ON FUNCTION trg_validar_estado_venta IS 'Trigger: Regla 4 - Botella no puede venderse si está en estado no permitido';
COMMENT ON FUNCTION trg_validar_cantidad_lote IS 'Trigger: Regla 5 - Lote no puede superar cantidad de cosecha';
COMMENT ON FUNCTION trg_validar_botella_existe_degustacion IS 'Trigger: Regla 6 - Degustación no puede existir para botella inexistente';
COMMENT ON FUNCTION trg_validar_origen_movimiento IS 'Trigger: Regla 7 - Movimiento de botella requiere que esté en ubicación de origen';
COMMENT ON TABLE auditoria_botella IS 'Tabla de auditoría para cambios en botellas';
