-- ============================================
-- VINARIUM - Esquema de Base de Datos
-- Sistema de trazabilidad de vinos
-- ============================================

-- Crear base de datos
-- DROP DATABASE IF EXISTS vinarium;
-- CREATE DATABASE vinarium;
-- \c vinarium;

-- Extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- ENUMS
-- ============================================

-- Estados de lote
CREATE TYPE estado_lote_enum AS ENUM (
    'PENDIENTE', 'FERMENTANDO', 'CRIANZA', 
    'EMBOTELLADO', 'TERMINADO', 'ANOMALO'
);

-- Estados de botella
CREATE TYPE estado_botella_enum AS ENUM (
    'EMBOTELLADA', 'ALMACENADA', 'EN_TRANSITO', 
    'VENDIDA', 'ABIERTA', 'DAÑADA', 'PERDIDA', 'RETIRADA'
);

-- Tipos de sensor
CREATE TYPE tipo_sensor_enum AS ENUM (
    'TEMPERATURA', 'HUMEDAD', 'PRECIPITACION', 
    'RADIACION_SOLAR', 'HUMEDAD_SUELO'
);

-- Tipos de incidente
CREATE TYPE tipo_incidente_enum AS ENUM (
    'TEMPERATURA_ALTA', 'HUMEDAD_EXCESIVA', 'BOTELLA_DAÑADA', 
    'CORCHO_DEFECTUOSO', 'TRANSPORTE_INADECUADO', 
    'ROTURA', 'ETIQUETA_DAÑADA'
);

-- Severidad de incidente
CREATE TYPE severidad_enum AS ENUM (
    'BAJA', 'MEDIA', 'ALTA', 'CRITICA'
);

-- ============================================
-- TABLAS DE PRODUCCIÓN
-- ============================================

-- Viñedo
CREATE TABLE viniedo (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(200) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    region VARCHAR(100) NOT NULL,
    hectareas DECIMAL(10,2) NOT NULL CHECK (hectareas > 0),
    altitud INTEGER CHECK (altitud > 0),
    tipo_suelo VARCHAR(100),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (nombre, ubicacion)
);

-- Parcela
CREATE TABLE parcela (
    id SERIAL PRIMARY KEY,
    viniedo_id INTEGER NOT NULL REFERENCES viniedo(id) ON DELETE CASCADE,
    codigo VARCHAR(20) NOT NULL,
    hectareas DECIMAL(10,2) NOT NULL CHECK (hectareas > 0),
    tipo_suelo VARCHAR(100),
    orientacion VARCHAR(50),
    pendiente DECIMAL(5,2) CHECK (pendiente >= 0 AND pendiente <= 90),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (viniedo_id, codigo)
);

-- Variedad de uva
CREATE TABLE variedad_uva (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    color VARCHAR(20) NOT NULL,
    origen VARCHAR(50)
);

-- Cosecha
CREATE TABLE cosecha (
    id SERIAL PRIMARY KEY,
    parcela_id INTEGER NOT NULL REFERENCES parcela(id) ON DELETE CASCADE,
    anio INTEGER NOT NULL CHECK (anio >= 1900 AND anio <= 2100),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL CHECK (fecha_fin >= fecha_inicio),
    kg_uva DECIMAL(10,2) NOT NULL CHECK (kg_uva > 0),
    temperatura_media DECIMAL(4,2),
    precipitacion DECIMAL(10,2),
    indice_madurez DECIMAL(4,2),
    UNIQUE (parcela_id, anio)
);

-- Lote
CREATE TABLE lote (
    id SERIAL PRIMARY KEY,
    cosecha_id INTEGER NOT NULL REFERENCES cosecha(id) ON DELETE CASCADE,
    codigo VARCHAR(30) NOT NULL,
    kg_iniciales DECIMAL(10,2) NOT NULL CHECK (kg_iniciales > 0),
    estado estado_lote_enum NOT NULL DEFAULT 'PENDIENTE',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (codigo)
);

-- Vino (producto final)
CREATE TABLE vino (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    anio INTEGER NOT NULL CHECK (anio >= 1900 AND anio <= 2100),
    tipo VARCHAR(50) NOT NULL, -- TINTO, BLANCO, ROSADO, ESPUMOSO
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (nombre, anio)
);

-- Relación Vino-Variedad (blend)
CREATE TABLE vino_variedad (
    vino_id INTEGER NOT NULL REFERENCES vino(id) ON DELETE CASCADE,
    variedad_id INTEGER NOT NULL REFERENCES variedad_uva(id) ON DELETE CASCADE,
    porcentaje DECIMAL(5,2) NOT NULL CHECK (porcentaje > 0 AND porcentaje <= 100),
    PRIMARY KEY (vino_id, variedad_id)
);

-- Relación Lote-Vino
CREATE TABLE lote_vino (
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    vino_id INTEGER NOT NULL REFERENCES vino(id) ON DELETE CASCADE,
    porcentaje DECIMAL(5,2) NOT NULL CHECK (porcentaje > 0 AND porcentaje <= 100),
    PRIMARY KEY (lote_id, vino_id)
);

-- ============================================
-- PROCESAMIENTO
-- ============================================

-- Recipiente (tanques de fermentación)
CREATE TABLE recipiente (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    capacidad_litros DECIMAL(10,2) NOT NULL CHECK (capacidad_litros > 0),
    material VARCHAR(50) NOT NULL,
    fecha_instalacion DATE NOT NULL
);

-- Fermentación
CREATE TABLE fermentacion (
    id SERIAL PRIMARY KEY,
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    recipiente_id INTEGER NOT NULL REFERENCES recipiente(id),
    fecha_inicio TIMESTAMP NOT NULL,
    fecha_fin TIMESTAMP NOT NULL CHECK (fecha_fin > fecha_inicio),
    temperatura_promedio DECIMAL(4,2) CHECK (temperatura_promedio > 0),
    ph_inicial DECIMAL(3,2) CHECK (ph_inicial > 0),
    ph_final DECIMAL(3,2) CHECK (ph_final > 0),
    densidad_inicial DECIMAL(4,3) CHECK (densidad_inicial > 0),
    densidad_final DECIMAL(4,3) CHECK (densidad_final > 0),
    UNIQUE (lote_id)
);

-- ============================================
-- CRIANZA
-- ============================================

-- Barrica
CREATE TABLE barrica (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    material VARCHAR(50) NOT NULL, -- ROBLE, ROBLE_FRANCES, ROBLE_AMERICANO
    capacidad_litros DECIMAL(10,2) NOT NULL CHECK (capacidad_litros > 0),
    fabricante VARCHAR(100),
    anio_fabricacion INTEGER NOT NULL CHECK (anio_fabricacion >= 1900),
    origen_madera VARCHAR(50),
    nivel_tostado VARCHAR(30),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Uso de barrica (historial)
CREATE TABLE uso_barrica (
    id SERIAL PRIMARY KEY,
    barrica_id INTEGER NOT NULL REFERENCES barrica(id) ON DELETE CASCADE,
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE CHECK (fecha_fin >= fecha_inicio),
    UNIQUE (barrica_id, lote_id)
);

-- ============================================
-- SENSORES IoT
-- ============================================

-- Sensor
CREATE TABLE sensor (
    id SERIAL PRIMARY KEY,
    parcela_id INTEGER NOT NULL REFERENCES parcela(id) ON DELETE CASCADE,
    tipo tipo_sensor_enum NOT NULL,
    modelo VARCHAR(100),
    fecha_instalacion DATE NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE (parcela_id, tipo, modelo)
);

-- Mediciones de sensores
CREATE TABLE medicion_sensor (
    id SERIAL PRIMARY KEY,
    sensor_id INTEGER NOT NULL REFERENCES sensor(id) ON DELETE CASCADE,
    timestamp TIMESTAMP NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    CHECK (timestamp <= CURRENT_TIMESTAMP)
);

-- Índice para optimizar consultas de sensores
CREATE INDEX idx_medicion_sensor_timestamp ON medicion_sensor(sensor_id, timestamp);

-- ============================================
-- BOTELLAS
-- ============================================

-- Botella individual
CREATE TABLE botella (
    id SERIAL PRIMARY KEY,
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    numero_serie VARCHAR(30) NOT NULL UNIQUE,
    fecha_embotellado DATE NOT NULL,
    volumen_ml INTEGER NOT NULL CHECK (volumen_ml > 0),
    estado estado_botella_enum NOT NULL DEFAULT 'EMBOTELLADA',
    qr_code VARCHAR(100) UNIQUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- ALMACENAMIENTO Y LOGÍSTICA
-- ============================================

-- Ubicación (cava, bodega, etc.)
CREATE TABLE ubicacion (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(50) NOT NULL, -- CAVA, BODEGA, EXPOSICION, TRANSPORTE
    capacidad INTEGER,
    temperatura_controlada BOOLEAN DEFAULT FALSE,
    temperatura_objetivo DECIMAL(4,2),
    humedad_controlada BOOLEAN DEFAULT FALSE,
    humedad_objetivo DECIMAL(5,2)
);

-- Movimiento de botella
CREATE TABLE movimiento_botella (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    ubicacion_origen_id INTEGER REFERENCES ubicacion(id),
    ubicacion_destino_id INTEGER NOT NULL REFERENCES ubicacion(id),
    fecha_salida TIMESTAMP,
    fecha_llegada TIMESTAMP CHECK (fecha_llegada IS NULL OR fecha_llegada >= fecha_salida),
    responsable VARCHAR(100),
    observaciones TEXT
);

-- ============================================
-- DEGUSTACIÓN
-- ============================================

-- Catador
CREATE TABLE catador (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100),
    pais VARCHAR(50),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Degustación
CREATE TABLE degustacion (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    catador_id INTEGER NOT NULL REFERENCES catador(id),
    fecha DATE NOT NULL CHECK (fecha >= (SELECT fecha_embotellado FROM botella WHERE id = botella_id)),
    temperatura_servicio DECIMAL(4,2) CHECK (temperatura_servicio > 0),
    puntuacion_global DECIMAL(4,2) CHECK (puntuacion_global >= 0 AND puntuacion_global <= 100),
    observaciones TEXT,
    UNIQUE (botella_id, catador_id, fecha)
);

-- Evaluación sensorial detallada
CREATE TABLE evaluacion_sensorial (
    id SERIAL PRIMARY KEY,
    degustacion_id INTEGER NOT NULL REFERENCES degustacion(id) ON DELETE CASCADE,
    aroma DECIMAL(4,2) CHECK (aroma >= 0 AND aroma <= 10),
    acidez DECIMAL(4,2) CHECK (acidez >= 0 AND acidez <= 10),
    cuerpo DECIMAL(4,2) CHECK (cuerpo >= 0 AND cuerpo <= 10),
    taninos DECIMAL(4,2) CHECK (taninos >= 0 AND taninos <= 10),
    persistencia DECIMAL(4,2) CHECK (persistencia >= 0 AND persistencia <= 10),
    complejidad DECIMAL(4,2) CHECK (complejidad >= 0 AND complejidad <= 10),
    equilibrio DECIMAL(4,2) CHECK (equilibrio >= 0 AND equilibrio <= 10),
    UNIQUE (degustacion_id)
);

-- ============================================
-- LABORATORIO
-- ============================================

-- Análisis químico
CREATE TABLE analisis_quimico (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    fecha DATE NOT NULL CHECK (fecha >= (SELECT fecha_embotellado FROM botella WHERE id = botella_id)),
    ph DECIMAL(3,2) CHECK (ph > 0),
    acidez_total DECIMAL(5,2) CHECK (acidez_total >= 0),
    azucar_residual DECIMAL(5,2) CHECK (azucar_residual >= 0),
    alcohol DECIMAL(4,2) CHECK (alcohol >= 0 AND alcohol <= 100),
    sulfitos DECIMAL(6,2) CHECK (sulfitos >= 0),
    densidad DECIMAL(4,3) CHECK (densidad > 0),
    laboratorio VARCHAR(100),
    UNIQUE (botella_id, fecha)
);

-- ============================================
-- INCIDENTES Y ANOMALÍAS
-- ============================================

-- Incidente
CREATE TABLE incidente (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    tipo tipo_incidente_enum NOT NULL,
    fecha_inicio TIMESTAMP NOT NULL,
    fecha_fin TIMESTAMP CHECK (fecha_fin >= fecha_inicio),
    descripcion TEXT,
    severidad severidad_enum NOT NULL,
    resuelto BOOLEAN DEFAULT FALSE
);

-- ============================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- ============================================

-- Índices para consultas frecuentes
CREATE INDEX idx_cosecha_parcela_anio ON cosecha(parcela_id, anio);
CREATE INDEX idx_lote_cosecha ON lote(cosecha_id);
CREATE INDEX idx_botella_lote ON botella(lote_id);
CREATE INDEX idx_botella_estado ON botella(estado);
CREATE INDEX idx_movimiento_botella_fecha ON movimiento_botella(botella_id, fecha_salida);
CREATE INDEX idx_degustacion_botella ON degustacion(botella_id);
CREATE INDEX idx_degustacion_fecha ON degustacion(fecha);
CREATE INDEX idx_incidente_botella ON incidente(botella_id);
CREATE INDEX idx_incidente_tipo ON incidente(tipo);
CREATE INDEX idx_analisis_quimico_botella ON analisis_quimico(botella_id);

-- ============================================
-- COMENTARIOS DE DOCUMENTACIÓN
-- ============================================

COMMENT ON DATABASE vinarium IS 'Sistema de trazabilidad de vinos Vinarium - Registro completo desde viñedo hasta degustación';

COMMENT ON TABLE viniedo IS 'Finca productora de uvas';
COMMENT ON TABLE parcela IS 'Porción específica de un viñedo';
COMMENT ON TABLE variedad_uva IS 'Tipos de uva (Cabernet, Merlot, etc.)';
COMMENT ON TABLE cosecha IS 'Producción de un año específico en una parcela';
COMMENT ON TABLE lote IS 'División de la cosecha para trazabilidad';
COMMENT ON TABLE vino IS 'Producto final (blend de lotes)';
COMMENT ON TABLE vino_variedad IS 'Composición de variedades en un vino';
COMMENT ON TABLE lote_vino IS 'Relación entre lote y vino final';
COMMENT ON TABLE recipiente IS 'Tanques de fermentación';
COMMENT ON TABLE fermentacion IS 'Proceso de fermentación de un lote';
COMMENT ON TABLE barrica IS 'Barricas de crianza';
COMMENT ON TABLE uso_barrica IS 'Historial de uso de barricas';
COMMENT ON TABLE sensor IS 'Sensores IoT en parcelas';
COMMENT ON TABLE medicion_sensor IS 'Mediciones de sensores';
COMMENT ON TABLE botella IS 'Botella individual con trazabilidad';
COMMENT ON TABLE ubicacion IS 'Lugares de almacenamiento';
COMMENT ON TABLE movimiento_botella IS 'Historial de movimientos de botellas';
COMMENT ON TABLE catador IS 'Expertos en degustación';
COMMENT ON TABLE degustacion IS 'Sesión de degustación de una botella';
COMMENT ON TABLE evaluacion_sensorial IS 'Evaluación detallada de características';
COMMENT ON TABLE analisis_quimico IS 'Análisis de laboratorio';
COMMENT ON TABLE incidente IS 'Eventos anómalos en la vida de una botella';
