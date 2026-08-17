# VINARIUM - Arquitectura de Base de Datos

## Diagrama Entidad-Relacion (MER)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           VINARIUM - MER COMPLETO                            │
└─────────────────────────────────────────────────────────────────────────────┘

┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│   VINIENDO   │────────▶│   PARCELA    │────────▶│   COSECHA    │
│              │ 1       │              │ 1       │              │
│ - id         │         │ - id         │         │ - id         │
│ - nombre     │         │ - viniedo_id │         │ - parcela_id │
│ - ubicacion  │         │ - codigo     │         │ - anio       │
│ - pais       │         │ - hectareas  │         │ - fecha_ini  │
│ - region     │         │ - orientacion│         │ - fecha_fin  │
│ - hectareas  │         │ - pendiente  │         │ - kg_uva     │
│ - altitud    │         │              │         │ - temp_media │
│ - tipo_suelo │         │              │         │ - precipitac  │
└──────────────┘         └──────────────┘         │ - indice_mad │
                                                      └──────┬───────┘
                                                             │
                                                             │ 1
                                                             │
┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│ VARIEDAD_UVA │◀────────│   LOTE       │────────▶│ FERMENTACION │
│              │ N       │              │ 1       │              │
│ - id         │         │ - id         │         │ - id         │
│ - nombre     │         │ - cosecha_id │         │ - lote_id    │
│ - color      │         │ - codigo     │         │ - recipiente │
│ - origen     │         │ - kg_iniciales│         │ - fecha_ini  │
└──────────────┘         │ - estado     │         │ - fecha_fin  │
                         └──────┬───────┘         │ - temp_prom  │
                                │                 │ - ph_ini     │
                                │ 1               │ - ph_fin     │
                                │                 │ - dens_ini   │
                                │                 │ - dens_fin   │
                                │                 └──────────────┘
                                │
                                │ 1
                                │
┌──────────────┐         ┌──────┴───────┐         ┌──────────────┐
│     VINO     │◀────────│   BOTELLA    │────────▶│MOVIMIENTO_BOT│
│              │ N       │              │ 1       │              │
│ - id         │         │ - id         │         │ - id         │
│ - nombre     │         │ - lote_id    │         │ - botella_id │
│ - anio       │         │ - numero_serie│         │ - ubic_orig  │
│ - tipo       │         │ - fecha_emb  │         │ - ubic_dest  │
│ - descripcion│         │ - volumen    │         │ - fecha_sal  │
└──────┬───────┘         │ - estado     │         │ - fecha_lleg │
       │                 │ - qr_code    │         │ - respons    │
       │                 └──────────────┘         └──────┬───────┘
       │                                                 │
       │ N                                               │ N
       │                                                 │
┌──────┴───────┐                                 ┌──────┴───────┐
│ VINO_VARIEDAD │                                 │  UBICACION   │
│              │                                 │              │
│ - vino_id    │                                 │ - id         │
│ - variedad_id│                                 │ - codigo      │
│ - porcentaje │                                 │ - nombre      │
└──────────────┘                                 │ - tipo        │
                                                 │ - capacidad  │
                                                 │ - temp_obj   │
                                                 │ - hum_obj    │
                                                 └──────────────┘

┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│   BARRICA    │◀────────│ USO_BARRICA  │────────▶│   LOTE       │
│              │ N       │              │ N       │              │
│ - id         │         │ - barrica_id │         │ - id         │
│ - codigo     │         │ - lote_id    │         │ - cosecha_id │
│ - material   │         │ - fecha_ini  │         │ - codigo     │
│ - capacidad  │         │ - fecha_fin  │         │ - kg_iniciales│
│ - fabricante │         └──────────────┘         │ - estado     │
│ - anio_fab   │                                 └──────────────┘
│ - origen_mad │
│ - nivel_tost │
└──────────────┘

┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│   SENSOR     │────────▶│MEDICION_SENSOR│         │   PARCELA    │
│              │ 1       │              │ N       │              │
│ - id         │         │ - id         │         │ - id         │
│ - parcela_id │         │ - sensor_id  │         │ - viniedo_id │
│ - tipo       │         │ - timestamp  │         │ - codigo     │
│ - modelo     │         │ - valor      │         │ - hectareas  │
│ - fecha_inst │         └──────────────┘         └──────────────┘
│ - activo     │
└──────────────┘

┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│  CATADOR     │────────▶│ DEGUSTACION  │────────▶│   BOTELLA    │
│              │ 1       │              │ N       │              │
│ - id         │         │ - id         │         │ - id         │
│ - nombre     │         │ - botella_id │         │ - lote_id    │
│ - especialidad│         │ - catador_id │         │ - numero_serie│
│ - pais       │         │ - fecha      │         │ - fecha_emb  │
│ - fecha_reg  │         │ - temp_serv  │         │ - estado     │
└──────────────┘         │ - puntuacion │         └──────────────┘
                         │ - observac   │
                         └──────┬───────┘
                                │ 1
                                │
┌──────────────┐         ┌──────┴───────┐
│EVALUACION_SEN│◀────────│ DEGUSTACION  │
│              │ 1       │              │
│ - id         │         │ - id         │
│ - degust_id  │         │ - botella_id │
│ - aroma      │         │ - catador_id │
│ - acidez     │         │ - fecha      │
│ - cuerpo     │         │ - temp_serv  │
│ - taninos    │         │ - puntuacion │
│ - persist    │         │ - observac   │
│ - complejidad│         └──────────────┘
│ - equilibrio │
└──────────────┘

┌──────────────┐         ┌──────────────┐
│ANALISIS_QUIMI│◀────────│   BOTELLA    │
│              │ N       │              │
│ - id         │         │ - id         │
│ - botella_id │         │ - lote_id    │
│ - fecha      │         │ - numero_serie│
│ - ph         │         │ - fecha_emb  │
│ - acidez_tot │         │ - estado     │
│ - azucar_res │         └──────────────┘
│ - alcohol    │
│ - sulfitos   │
│ - densidad   │
│ - laboratorio│
└──────────────┘

┌──────────────┐         ┌──────────────┐
│  INCIDENTE   │◀────────│   BOTELLA    │
│              │ N       │              │
│ - id         │         │ - id         │
│ - botella_id │         │ - lote_id    │
│ - tipo       │         │ - numero_serie│
│ - fecha_ini  │         │ - fecha_emb  │
│ - fecha_fin  │         │ - estado     │
│ - descripcion│         └──────────────┘
│ - severidad  │
│ - resuelto   │
└──────────────┘

┌──────────────┐         ┌──────────────┐
│AUDITORIA_BOT │◀────────│   BOTELLA    │
│              │ N       │              │
│ - id         │         │ - id         │
│ - botella_id │         │ - lote_id    │
│ - campo_ant  │         │ - numero_serie│
│ - campo_nuevo│         │ - fecha_emb  │
│ - valor_ant  │         │ - estado     │
│ - valor_nuevo│         └──────────────┘
│ - fecha_camb │
│ - usuario    │
│ - operacion │
└──────────────┘
```

## Estructura de Tablas por Modulo

### Módulo 1: Producción Agrícola

#### viniedo
```sql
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
```
**Propósito:** Representa fincas productoras de uvas.
**Relaciones:** 1:N con parcela.

#### parcela
```sql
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
```
**Propósito:** Porción específica de un viñedo con características propias.
**Relaciones:** N:1 con viniedo, 1:N con cosecha, 1:N con sensor.

#### variedad_uva
```sql
CREATE TABLE variedad_uva (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    color VARCHAR(20) NOT NULL,
    origen VARCHAR(50)
);
```
**Propósito:** Catálogo de variedades de uva (Cabernet, Merlot, etc.).
**Relaciones:** 1:N con vino_variedad.

#### cosecha
```sql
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
```
**Propósito:** Producción de un año específico en una parcela.
**Relaciones:** N:1 con parcela, 1:N con lote.
**Índices:** (parcela_id, anio) para búsquedas rápidas.

### Módulo 2: Procesamiento de Vino

#### lote
```sql
CREATE TABLE lote (
    id SERIAL PRIMARY KEY,
    cosecha_id INTEGER NOT NULL REFERENCES cosecha(id) ON DELETE CASCADE,
    codigo VARCHAR(30) NOT NULL,
    kg_iniciales DECIMAL(10,2) NOT NULL CHECK (kg_iniciales > 0),
    estado estado_lote_enum NOT NULL DEFAULT 'PENDIENTE',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (codigo)
);
```
**Propósito:** División de la cosecha para trazabilidad granular.
**Relaciones:** N:1 con cosecha, 1:N con botella, 1:N con fermentacion.
**Estados:** PENDIENTE, FERMENTANDO, CRIANZA, EMBOTELLADO, TERMINADO, ANOMALO.

#### vino
```sql
CREATE TABLE vino (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    anio INTEGER NOT NULL CHECK (anio >= 1900 AND anio <= 2100),
    tipo VARCHAR(50) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (nombre, anio)
);
```
**Propósito:** Producto final que puede ser blend de varios lotes.
**Relaciones:** 1:N con vino_variedad, 1:N con lote_vino.

#### vino_variedad
```sql
CREATE TABLE vino_variedad (
    vino_id INTEGER NOT NULL REFERENCES vino(id) ON DELETE CASCADE,
    variedad_id INTEGER NOT NULL REFERENCES variedad_uva(id) ON DELETE CASCADE,
    porcentaje DECIMAL(5,2) NOT NULL CHECK (porcentaje > 0 AND porcentaje <= 100),
    PRIMARY KEY (vino_id, variedad_id)
);
```
**Propósito:** Tabla intermedia para blends de variedades.
**Relaciones:** N:1 con vino, N:1 con variedad_uva.
**Validación:** Trigger asegura que porcentajes sumen 100%.

#### lote_vino
```sql
CREATE TABLE lote_vino (
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    vino_id INTEGER NOT NULL REFERENCES vino(id) ON DELETE CASCADE,
    porcentaje DECIMAL(5,2) NOT NULL CHECK (porcentaje > 0 AND porcentaje <= 100),
    PRIMARY KEY (lote_id, vino_id)
);
```
**Propósito:** Relación entre lotes y vinos finales.
**Relaciones:** N:1 con lote, N:1 con vino.

### Módulo 3: Fermentación y Crianza

#### recipiente
```sql
CREATE TABLE recipiente (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    capacidad_litros DECIMAL(10,2) NOT NULL CHECK (capacidad_litros > 0),
    material VARCHAR(50) NOT NULL,
    fecha_instalacion DATE NOT NULL
);
```
**Propósito:** Tanques de fermentación.
**Relaciones:** 1:N con fermentacion.

#### fermentacion
```sql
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
```
**Propósito:** Registro del proceso de fermentación.
**Relaciones:** N:1 con lote, N:1 con recipiente.
**Validación:** Una fermentación por lote.

#### barrica
```sql
CREATE TABLE barrica (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    material VARCHAR(50) NOT NULL,
    capacidad_litros DECIMAL(10,2) NOT NULL CHECK (capacidad_litros > 0),
    fabricante VARCHAR(100),
    anio_fabricacion INTEGER NOT NULL CHECK (anio_fabricacion >= 1900),
    origen_madera VARCHAR(50),
    nivel_tostado VARCHAR(30),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Barricas individuales para crianza.
**Relaciones:** 1:N con uso_barrica.

#### uso_barrica
```sql
CREATE TABLE uso_barrica (
    id SERIAL PRIMARY KEY,
    barrica_id INTEGER NOT NULL REFERENCES barrica(id) ON DELETE CASCADE,
    lote_id INTEGER NOT NULL REFERENCES lote(id) ON DELETE CASCADE,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE CHECK (fecha_fin >= fecha_inicio),
    UNIQUE (barrica_id, lote_id)
);
```
**Propósito:** Historial de uso de barricas (reutilización).
**Relaciones:** N:1 con barrica, N:1 con lote.
**Validación:** Trigger evita solapamiento de fechas.

### Módulo 4: IoT y Sensores

#### sensor
```sql
CREATE TABLE sensor (
    id SERIAL PRIMARY KEY,
    parcela_id INTEGER NOT NULL REFERENCES parcela(id) ON DELETE CASCADE,
    tipo tipo_sensor_enum NOT NULL,
    modelo VARCHAR(100),
    fecha_instalacion DATE NOT NULL,
    activo BOOLEAN DEFAULT TRUE,
    UNIQUE (parcela_id, tipo, modelo)
);
```
**Propósito:** Sensores instalados en parcelas.
**Relaciones:** N:1 con parcela, 1:N con medicion_sensor.
**Tipos:** TEMPERATURA, HUMEDAD, PRECIPITACION, RADIACION_SOLAR, HUMEDAD_SUELO.

#### medicion_sensor
```sql
CREATE TABLE medicion_sensor (
    id SERIAL PRIMARY KEY,
    sensor_id INTEGER NOT NULL REFERENCES sensor(id) ON DELETE CASCADE,
    timestamp TIMESTAMP NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    CHECK (timestamp <= CURRENT_TIMESTAMP)
);
```
**Propósito:** Mediciones time-series de sensores.
**Relaciones:** N:1 con sensor.
**Índices:** (sensor_id, timestamp) para consultas de rangos.
**Optimización:** Considerar particionamiento por fecha para datos masivos.

### Módulo 5: Trazabilidad

#### botella
```sql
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
```
**Propósito:** Unidad mínima de trazabilidad con identidad única.
**Relaciones:** N:1 con lote, 1:N con movimiento_botella, 1:N con degustacion, 1:N con analisis_quimico, 1:N con incidente.
**Estados:** EMBOTELLADA, ALMACENADA, EN_TRANSITO, VENDIDA, ABIERTA, DAÑADA, PERDIDA, RETIRADA.

#### ubicacion
```sql
CREATE TABLE ubicacion (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    capacidad INTEGER,
    temperatura_controlada BOOLEAN DEFAULT FALSE,
    temperatura_objetivo DECIMAL(4,2),
    humedad_controlada BOOLEAN DEFAULT FALSE,
    humedad_objetivo DECIMAL(5,2)
);
```
**Propósito:** Lugares de almacenamiento (cavas, bodegas, transporte).
**Relaciones:** 1:N con movimiento_botella.
**Tipos:** CAVA, BODEGA, EXPOSICION, TRANSPORTE.

#### movimiento_botella
```sql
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
```
**Propósito:** Historial de movimientos de cada botella.
**Relaciones:** N:1 con botella, N:1 con ubicacion (origen y destino).
**Validación:** Triggers aseguran trazabilidad correcta.

### Módulo 6: Calidad y Análisis

#### catador
```sql
CREATE TABLE catador (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100),
    pais VARCHAR(50),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```
**Propósito:** Expertos en degustación.
**Relaciones:** 1:N con degustacion.

#### degustacion
```sql
CREATE TABLE degustacion (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    catador_id INTEGER NOT NULL REFERENCES catador(id),
    fecha DATE NOT NULL,
    temperatura_servicio DECIMAL(4,2) CHECK (temperatura_servicio > 0),
    puntuacion_global DECIMAL(4,2) CHECK (puntuacion_global >= 0 AND puntuacion_global <= 100),
    observaciones TEXT,
    UNIQUE (botella_id, catador_id, fecha)
);
```
**Propósito:** Sesiones de degustación de botellas.
**Relaciones:** N:1 con botella, N:1 con catador, 1:1 con evaluacion_sensorial.
**Validación:** Puntuación 0-100, trigger evita duplicados.

#### evaluacion_sensorial
```sql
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
```
**Propósito:** Evaluación detallada de características sensoriales.
**Relaciones:** 1:1 con degustacion.
**Validación:** Todos los valores 0-10.

#### analisis_quimico
```sql
CREATE TABLE analisis_quimico (
    id SERIAL PRIMARY KEY,
    botella_id INTEGER NOT NULL REFERENCES botella(id) ON DELETE CASCADE,
    fecha DATE NOT NULL,
    ph DECIMAL(3,2) CHECK (ph > 0),
    acidez_total DECIMAL(5,2) CHECK (acidez_total >= 0),
    azucar_residual DECIMAL(5,2) CHECK (azucar_residual >= 0),
    alcohol DECIMAL(4,2) CHECK (alcohol >= 0 AND alcohol <= 100),
    sulfitos DECIMAL(6,2) CHECK (sulfitos >= 0),
    densidad DECIMAL(4,3) CHECK (densidad > 0),
    laboratorio VARCHAR(100),
    UNIQUE (botella_id, fecha)
);
```
**Propósito:** Análisis de laboratorio.
**Relaciones:** N:1 con botella.
**Validación:** Fecha posterior a embotellado (trigger).

#### incidente
```sql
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
```
**Propósito:** Eventos anómalos en la vida de una botella.
**Relaciones:** N:1 con botella.
**Tipos:** TEMPERATURA_ALTA, HUMEDAD_EXCESIVA, BOTELLA_DAÑADA, CORCHO_DEFECTUOSO, etc.
**Severidad:** BAJA, MEDIA, ALTA, CRITICA.

### Módulo 7: Auditoría

#### auditoria_botella
```sql
CREATE TABLE auditoria_botella (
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
```
**Propósito:** Registro de cambios críticos en botellas.
**Relaciones:** No tiene FK para permitir auditoría de registros eliminados.

## Estrategia de Indices

### Índices Primarios
Todos los índices PRIMARY KEY están optimizados por defecto en PostgreSQL.

### Índices Únicos
- `botella.numero_serie` - Identificación única
- `botella.qr_code` - QR único
- `lote.codigo` - Código único de lote
- `barrica.codigo` - Código único de barrica
- `recipiente.codigo` - Código único de recipiente
- `ubicacion.codigo` - Código único de ubicación
- `variedad_uva.nombre` - Nombre único de variedad

### Índices Compuestos (Performance)
```sql
-- Búsquedas frecuentes de cosechas
CREATE INDEX idx_cosecha_parcela_anio ON cosecha(parcela_id, anio);

-- Consultas de lote por cosecha
CREATE INDEX idx_lote_cosecha ON lote(cosecha_id);

-- Consultas de botella por lote
CREATE INDEX idx_botella_lote ON botella(lote_id);

-- Filtros por estado de botella
CREATE INDEX idx_botella_estado ON botella(estado);

-- Historial de movimientos por botella
CREATE INDEX idx_movimiento_botella_fecha ON movimiento_botella(botella_id, fecha_salida);

-- Degustaciones por botella
CREATE INDEX idx_degustacion_botella ON degustacion(botella_id);

-- Degustaciones por fecha (análisis temporal)
CREATE INDEX idx_degustacion_fecha ON degustacion(fecha);

-- Incidentes por botella
CREATE INDEX idx_incidente_botella ON incidente(botella_id);

-- Incidentes por tipo (análisis de anomalías)
CREATE INDEX idx_incidente_tipo ON incidente(tipo);

-- Análisis químico por botella
CREATE INDEX idx_analisis_quimico_botella ON analisis_quimico(botella_id);
```

### Índices Especializados (IoT)
```sql
-- Time-series de sensores (muy importante)
CREATE INDEX idx_medicion_sensor_timestamp ON medicion_sensor(sensor_id, timestamp);

-- Para consultas de rangos de tiempo
CREATE INDEX idx_medicion_sensor_valor ON medicion_sensor(sensor_id, valor, timestamp);
```

## Normalizacion

### Forma Normal (NF)
- **1NF:** Todos los atributos son atómicos
- **2NF:** No hay dependencias parciales en claves compuestas
- **3NF:** No hay dependencias transitivas
- **BCNF:** Todas las dependencias funcionales son en claves candidatas

### Decisiones de Desnormalización Intencionales

1. **vino_variedad.porcentaje** - Se mantiene para cálculos rápidos de blends
2. **lote_vino.porcentaje** - Similar al anterior, para trazabilidad de composición
3. **auditoria_botella** - No tiene FK para permitir auditoría de registros eliminados
4. **medicion_sensor.valor** - No se normaliza en tabla separada por tipo para simplicidad

## Particionamiento (Estrategia Futura)

### Tablas Candidatas a Particionamiento

#### medicion_sensor (Por fecha)
```sql
-- Particionamiento por año para datos time-series masivos
CREATE TABLE medicion_sensor (
    id SERIAL,
    sensor_id INTEGER NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    valor DECIMAL(10,2) NOT NULL
) PARTITION BY RANGE (timestamp);

-- Particiones por año
CREATE TABLE medicion_sensor_2023 PARTITION OF medicion_sensor
    FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE medicion_sensor_2024 PARTITION OF medicion_sensor
    FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
```

#### cosecha (Por año)
```sql
-- Particionamiento por año para consultas históricas
CREATE TABLE cosecha (
    id SERIAL,
    parcela_id INTEGER NOT NULL,
    anio INTEGER NOT NULL,
    -- otros campos
) PARTITION BY LIST (anio);
```

## Seguridad de Datos

### Row-Level Security (RLS)
```sql
-- Ejemplo: Solo usuarios de cierto rol pueden ver ciertos viñedos
ALTER TABLE viniedo ENABLE ROW LEVEL SECURITY;

CREATE POLICY viniedo_region_policy ON viniedo
    FOR SELECT
    USING (region = current_user_region());
```

### Encryption
- **At rest:** PostgreSQL pgcrypto para datos sensibles
- **In transit:** SSL/TLS obligatorio
- **Columnas específicas:** Considerar encrypt para datos personales de catadores

## 📊 Estadísticas y Mantenimiento

### Autovacuum
PostgreSQL maneja autovacuum automáticamente, pero configurar:
```sql
-- Para tablas de alta escritura (medicion_sensor)
ALTER TABLE medicion_sensor SET (autovacuum_vacuum_scale_factor = 0.1);
ALTER TABLE medicion_sensor SET (autovacuum_analyze_scale_factor = 0.05);
```

### ANALYZE Manual
```sql
-- Después de cargas masivas de datos
ANALYZE medicion_sensor;
ANALYZE botella;
ANALYZE cosecha;
```

## Optimizacion de Consultas

### Query Plan Analysis
```sql
-- Analizar plan de ejecución
EXPLAIN ANALYZE
SELECT b.numero_serie, v.nombre, d.puntuacion_global
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN degustacion d ON b.id = d.botella_id
WHERE b.numero_serie = 'VIN-2018-000347';
```

### Materialized Views (Para Reportes)
```sql
CREATE MATERIALIZED VIEW mv_estadisticas_vino AS
SELECT 
    v.id AS vino_id,
    v.nombre,
    v.anio,
    COUNT(DISTINCT d.id) AS num_degustaciones,
    AVG(d.puntuacion_global) AS puntuacion_promedio,
    MAX(d.puntuacion_global) AS puntuacion_maxima
FROM vino v
JOIN lote_vino lv ON v.id = lv.vino_id
JOIN lote l ON lv.lote_id = l.id
JOIN botella b ON l.id = b.lote_id
JOIN degustacion d ON b.id = d.botella_id
GROUP BY v.id, v.nombre, v.anio;

-- Refrescar periódicamente
REFRESH MATERIALIZED VIEW mv_estadisticas_vino;
```

## Escalabilidad de Base de Datos

### Read Replicas
```
Primary (Write)
    ↓
Replica 1 (Read - Reportes)
Replica 2 (Read - Dashboard)
Replica 3 (Read - Analytics)
```

### Connection Pooling
- Usar PgBouncer para manejo eficiente de conexiones
- Configurar pool mode: Transaction pooling

### Backup Strategy
```bash
# Backup diario completo
pg_dump -Fc vinarium > vinarium_$(date +%Y%m%d).dump

# WAL archiving para point-in-time recovery
archive_mode = on
archive_command = 'cp %p /backup/wal/%f'
```

## Monitoreo de Base de Datos

### Métricas Clave
- Connection count
- Cache hit ratio
- Index usage
- Table bloat
- Query latency
- Lock contention

### Queries de Monitoreo
```sql
-- Tamaño de tablas
SELECT 
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Índices no usados
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan
FROM pg_stat_user_indexes
WHERE idx_scan = 0
AND indexname NOT LIKE '%_pkey';
```

---

**Versión de Arquitectura BD**: 1.0  
**Fecha**: Agosto 2026  
**Motor**: PostgreSQL 15+  
**Estado**: Implementado y documentado
