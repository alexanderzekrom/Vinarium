# VINARIUM - Sistema de Trazabilidad de Vinos

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-12+-blue.svg)](https://www.postgresql.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![SQL](https://img.shields.io/badge/SQL-Advanced-green.svg)](https://www.postgresql.org/docs/)
[![Version](https://img.shields.io/badge/Version-1.0-red.svg)](https://github.com/tu-usuario/vinarium)

Sistema de base de datos PostgreSQL para una bodega experimental con trazabilidad completa desde el viñedo hasta la degustación. VINARIUM registra la "historia de vida" de cada botella de vino, permitiendo rastrear su viaje completo desde la parcela hasta el consumidor final.

## Descripción del Proyecto

VINARIUM es un sistema que registra la "historia de vida" de cada botella de vino, permitiendo rastrear:
- Dónde estuvo cada botella
- Cuánto tiempo estuvo allí
- Qué temperatura y humedad experimentó
- Qué cambios de ubicación sufrió
- Quién manipuló el lote
- Qué análisis químicos se realizaron
- Qué puntuaciones recibió en degustaciones
- Si existe algún problema de calidad

## Estructura de Archivos

```
vinos/
├── contexto.txt                    # Especificación original del proyecto
├── README.md                       # Este archivo
├── LICENSE                         # Licencia MIT
├── CONTRIBUTING.md                 # Guía de contribución
├── .gitignore                      # Archivos ignorados por Git
├── 01_schema.sql                   # Esquema de base de datos (tablas, constraints, índices)
├── 02_datos_prueba.sql             # Datos de prueba (20 años de cosechas con anomalías)
├── 03_consultas_basicas.sql        # Consultas SQL básicas (JOIN, agregaciones, subconsultas)
├── 04_consultas_avanzadas.sql      # Consultas avanzadas (CTE, funciones de ventana)
├── 05_triggers.sql                 # Triggers para reglas de negocio
├── 06_procedimientos_transacciones.sql  # Procedimientos almacenados y transacciones
├── 07_arquitectura.md              # Arquitectura del sistema completo
└── 08_arquitectura_bd.md           # Arquitectura detallada de base de datos
```

## Instalación y Configuración

### Requisitos Previos
- PostgreSQL 12 o superior
- Cliente PostgreSQL (psql o pgAdmin)

### Pasos de Instalación

1. **Crear la base de datos:**
```bash
createdb vinarium
```

2. **Ejecutar el esquema:**
```bash
psql -d vinarium -f 01_schema.sql
```

3. **Cargar datos de prueba:**
```bash
psql -d vinarium -f 02_datos_prueba.sql
```

4. **Opcional - Cargar triggers:**
```bash
psql -d vinarium -f 05_triggers.sql
```

5. **Opcional - Cargar procedimientos:**
```bash
psql -d vinarium -f 06_procedimientos_transacciones.sql
```

## Entidades Principales

### Producción
- **viniedo**: Finca productora
- **parcela**: Porción específica de un viñedo
- **variedad_uva**: Tipos de uva (Cabernet, Merlot, etc.)
- **cosecha**: Producción de un año específico
- **lote**: División de la cosecha para trazabilidad
- **vino**: Producto final (blend de lotes)

### Procesamiento
- **recipiente**: Tanques de fermentación
- **fermentacion**: Proceso de fermentación de un lote
- **barrica**: Barricas de crianza
- **uso_barrica**: Historial de uso de barricas

### IoT y Sensores
- **sensor**: Sensores en parcelas
- **medicion_sensor**: Mediciones de sensores (temperatura, humedad, precipitación)

### Trazabilidad
- **botella**: Botella individual con QR único
- **ubicacion**: Lugares de almacenamiento
- **movimiento_botella**: Historial de movimientos

### Calidad y Análisis
- **catador**: Expertos en degustación
- **degustacion**: Sesión de degustación
- **evaluacion_sensorial**: Evaluación detallada de características
- **analisis_quimico**: Análisis de laboratorio
- **incidente**: Eventos anómalos

## Ejemplos de Consultas

### Consulta Básica - Historial de una Botella
```sql
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    l.codigo AS lote,
    c.anio AS cosecha_anio,
    p.codigo AS parcela,
    vi.nombre AS viniedo
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN lote_vino lv ON l.id = lv.lote_id
JOIN vino v ON lv.vino_id = v.id
JOIN cosecha c ON l.cosecha_id = c.id
JOIN parcela p ON c.parcela_id = p.id
JOIN viniedo vi ON p.viniedo_id = vi.id
WHERE b.numero_serie = 'VIN-2018-000347';
```

### Consulta Avanzada - Pasaporte Digital
```sql
CALL sp_generar_pasaporte_botella('VIN-2018-000347');
```

### Análisis con Funciones de Ventana
```sql
SELECT 
    c.anio,
    c.kg_uva,
    LAG(c.kg_uva) OVER (ORDER BY c.anio) AS produccion_anterior,
    ROUND((c.kg_uva - LAG(c.kg_uva) OVER (ORDER BY c.anio)) / 
          NULLIF(LAG(c.kg_uva) OVER (ORDER BY c.anio), 0) * 100, 2) AS variacion_porcentaje
FROM cosecha c
JOIN parcela p ON c.parcela_id = p.id
WHERE p.codigo = 'P-17'
ORDER BY c.anio;
```

## Reglas de Negocio Implementadas

1. **Botella única**: Una botella no puede estar en dos ubicaciones simultáneamente
2. **Barrica única**: Una barrica no puede contener dos lotes simultáneamente
3. **Cronología**: La fecha de embotellado no puede ser anterior a la fermentación
4. **Estados de venta**: Una botella no puede venderse si está DAÑADA, PERDIDA, RETIRADA o ABIERTA
5. **Capacidad**: Un lote no puede superar la cantidad de litros producida por su cosecha
6. **Integridad**: Una degustación no puede existir para una botella inexistente
7. **Trazabilidad**: No se puede registrar un movimiento si la botella no está en la ubicación de origen

## Procedimientos Almacenados

### Gestión de Producción
- `sp_registrar_cosecha()` - Registrar nueva cosecha
- `sp_crear_lote_cosecha()` - Crear lote desde cosecha
- `sp_registrar_fermentacion()` - Registrar fermentación
- `sp_asignar_barrica_lote()` - Asignar barrica para crianza
- `sp_embotellar_lote()` - Embotellar lote

### Gestión de Trazabilidad
- `sp_mover_botella()` - Mover botella entre ubicaciones
- `sp_registrar_llegada_botella()` - Registrar llegada de botella

### Gestión de Calidad
- `sp_registrar_degustacion()` - Registrar degustación completa
- `sp_registrar_incidente()` - Registrar incidente
- `sp_resolver_incidente()` - Resolver incidente

### Reportes
- `sp_generar_pasaporte_botella()` - Generar pasaporte digital
- `sp_reportar_anomalias_parcela()` - Reportar anomalías de sensores

## Características SQL Implementadas

### Nivel 1 - SQL Básico
- ✅ Modelo relacional completo
- ✅ Primary Keys y Foreign Keys
- ✅ Constraints CHECK, UNIQUE, NOT NULL
- ✅ JOIN (INNER, LEFT, RIGHT, FULL)
- ✅ Subconsultas
- ✅ Agregaciones (COUNT, SUM, AVG, MAX, MIN)
- ✅ GROUP BY y HAVING
- ✅ CASE expressions

### Nivel 2 - SQL Avanzado
- ✅ CTE (Common Table Expressions)
- ✅ CTE Recursivos
- ✅ Funciones de ventana (ROW_NUMBER, RANK, LAG, LEAD, etc.)
- ✅ Triggers
- ✅ Procedimientos almacenados
- ✅ Transacciones
- ✅ Manejo de excepciones
- ✅ Auditoría

## Casos de Uso

### 1. Trazabilidad Completa
Obtener el historial completo de una botella desde la uva hasta el consumidor final.

### 2. Análisis de Calidad
Correlacionar condiciones de almacenamiento con puntuaciones de degustación y análisis químicos.

### 3. Detección de Anomalías
Identificar botellas que han sufrido condiciones adversas (temperatura, humedad, incidentes).

### 4. Análisis de Producción
Comparar cosechas por viñedo, parcela, año y condiciones climáticas.

### 5. Gestión de Inventarios
Controlar ubicación y estado de cada botella individualmente.

## Datos de Prueba

El archivo `02_datos_prueba.sql` incluye:
- 5 viñedos en diferentes países (México, Argentina, España, Francia, EEUU)
- 15 parcelas con diferentes características
- 10 variedades de uva
- 20 años de cosechas (2005-2025) en la parcela principal P-17
- Lotes, fermentaciones, y crianzas en barricas
- Botellas individuales con trazabilidad
- Sensores IoT con mediciones históricas
- Degustaciones con evaluaciones sensoriales
- Análisis químicos de laboratorio
- Incidentes y anomalías intencionales

## Seguridad e Integridad

- Validación de datos en múltiples niveles (constraints + triggers)
- Auditoría de cambios críticos
- Transacciones ACID para operaciones complejas
- Manejo de excepciones robusto
- Verificación de reglas de negocio

## Proximos Pasos (Niveles 3-5)

El proyecto está preparado para escalar a:

### Nivel 3 - Backend Java
- Entidades JPA/Hibernate
- DTOs y mapeo
- Repository pattern
- Service layer
- REST API
- Validaciones

### Nivel 4 - Análisis de Datos
- Estadísticas de cosechas
- Evolución del vino en el tiempo
- Análisis de sensores IoT
- Detección de anomalías con ML
- Ranking de cosechas
- Correlaciones multivariadas

### Nivel 5 - Arquitectura Completa
```
Frontend (React/Vue)
    ↓
REST API (Spring Boot)
    ↓
PostgreSQL + Redis
    ↓
Sensores IoT
```

## Referencias

- Documentación de PostgreSQL: https://www.postgresql.org/docs/
- Best practices de SQL: https://modern-sql.com/
- Window Functions: https://www.postgresql.org/docs/current/functions-window.html

## Contribucion

¡Las contribuciones son bienvenidas! Por favor lee [CONTRIBUTING.md](CONTRIBUTING.md) para detalles sobre nuestro código de conducta y el proceso para enviar pull requests.

Este proyecto es un ejercicio académico para practicar:
- Diseño de bases de datos relacionales
- SQL desde básico hasta avanzado
- Implementación de reglas de negocio
- Trazabilidad y auditoría
- Análisis de datos con SQL

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.

## Autores

- **VINARIUM Project** - *Trabajo inicial* - [VINARIUM](https://github.com/tu-usuario/vinarium)

## Agradecimientos

- Inspirado en sistemas reales de trazabilidad vitivinícola
- Documentación de PostgreSQL
- Comunidad de SQL y bases de datos

## Soporte

Si tienes preguntas o necesitas ayuda:
- Abre un issue en GitHub
- Revisa la documentación en los archivos .md
- Consulta los ejemplos en los archivos SQL

## Roadmap

- [ ] Frontend React.js para visualización
- [ ] REST API con Spring Boot
- [ ] Integración con sensores IoT reales
- [ ] Machine learning para predicción de calidad
- [ ] Aplicación móvil para escaneo de QR
- [ ] Dashboard de analytics en tiempo real

---

**Autor**: Sistema VINARIUM  
**Fecha**: Agosto 2026  
**Versión**: 1.0  
**Estado**: Completo y listo para usar
