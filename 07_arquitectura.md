# VINARIUM - Arquitectura del Sistema

## Arquitectura General

```
┌─────────────────────────────────────────────────────────────────┐
│                         CAPA DE PRESENTACIÓN                    │
├─────────────────────────────────────────────────────────────────┤
│  React.js / Vue.js                                              │
│  - Dashboard de trazabilidad                                     │
│  - Visualización de datos IoT                                    │
│  - Gestión de inventario                                         │
│  - Reportes y analytics                                          │
└────────────────────────┬────────────────────────────────────────┘
                         │ REST API
                         │ HTTPS/JSON
┌────────────────────────▼────────────────────────────────────────┐
│                      CAPA DE API (Backend)                       │
├─────────────────────────────────────────────────────────────────┤
│  Spring Boot / Node.js Express                                   │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ Controllers                                             │    │
│  │ - ViniedoController                                     │    │
│  │ - CosechaController                                     │    │
│  │ - LoteController                                        │    │
│  │ - BotellaController                                     │    │
│  │ - DegustacionController                                 │    │
│  │ - SensorController                                      │    │
│  └─────────────────────────────────────────────────────────┘    │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ Services                                                │    │
│  │ - TrazabilidadService                                   │    │
│  │ - CalidadService                                        │    │
│  │ - ProduccionService                                     │    │
│  │ - IoTService                                            │    │
│  │ - ReporteService                                        │    │
│  └─────────────────────────────────────────────────────────┘    │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ Repositories (JPA/Hibernate)                            │    │
│  │ - ViniedoRepository                                     │    │
│  │ - CosechaRepository                                     │    │
│  │ - LoteRepository                                        │    │
│  │ - BotellaRepository                                     │    │
│  │ - DegustacionRepository                                 │    │
│  └─────────────────────────────────────────────────────────┘    │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                      CAPA DE DATOS                               │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │   PostgreSQL     │  │      Redis       │                    │
│  │                  │  │                  │                    │
│  │ - Datos maestros  │  │ - Caché          │                    │
│  │ - Trazabilidad   │  │ - Sesiones       │                    │
│  │ - Históricos     │  │ - Cola tareas    │                    │
│  │ - Auditoría      │  │ - Rate limiting  │                    │
│  └──────────────────┘  └──────────────────┘                    │
└────────────────────────┬────────────────────────────────────────┘
                         │
┌────────────────────────▼────────────────────────────────────────┐
│                   CAPA DE INTEGRACIÓN                             │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │   IoT Gateway   │  │  Message Broker │                    │
│  │                  │  │                  │                    │
│  │ - MQTT/HTTP      │  │ - RabbitMQ       │                    │
│  │ - Sensores       │  │ - Kafka          │                    │
│  │ - Actuadores     │  │ - Event streaming│                    │
│  └──────────────────┘  └──────────────────┘                    │
└─────────────────────────────────────────────────────────────────┘
```

## Arquitectura por Capas

### 1. Capa de Presentación (Frontend)

**Tecnologías:**
- React.js / Vue.js / Next.js
- TailwindCSS / Material-UI
- Chart.js / D3.js para visualizaciones
- Axios para llamadas API

**Componentes Principales:**
```
src/
├── components/
│   ├── Dashboard/
│   │   ├── TrazabilidadBotella.tsx
│   │   ├── MapaViñedos.tsx
│   │   └── EstadisticasCosechas.tsx
│   ├── Inventarios/
│   │   ├── ListaBotellas.tsx
│   │   ├── MovimientosBotella.tsx
│   │   └── GestionUbicaciones.tsx
│   ├── Calidad/
│   │   ├── RegistroDegustacion.tsx
│   │   ├── EvaluacionSensorial.tsx
│   │   └── AnalisisQuimico.tsx
│   └── IoT/
│       ├── MonitorSensores.tsx
│       ├── AlertasAnomalias.tsx
│       └── HistoricoMediciones.tsx
├── pages/
│   ├── Dashboard.tsx
│   ├── Trazabilidad.tsx
│   ├── Produccion.tsx
│   ├── Calidad.tsx
│   ├── IoT.tsx
│   └── Reportes.tsx
└── services/
    └── api.ts
```

**Funcionalidades:**
- Visualización interactiva de trazabilidad
- Mapas de viñedos y parcelas
- Gráficos de evolución de vinos
- Alertas en tiempo real de anomalías
- Gestión de inventario con filtros
- Reportes exportables (PDF, Excel)

### 2. Capa de API (Backend)

**Tecnologías:**
- Java Spring Boot / Node.js Express
- Spring Security / Passport.js
- Swagger/OpenAPI
- JWT Authentication

**Estructura de Paquetes (Java):**
```
com.vinarium/
├── VinariumApplication.java
├── config/
│   ├── SecurityConfig.java
│   ├── RedisConfig.java
│   └── SwaggerConfig.java
├── controller/
│   ├── ViniedoController.java
│   ├── ParcelaController.java
│   ├── CosechaController.java
│   ├── LoteController.java
│   ├── VinoController.java
│   ├── BotellaController.java
│   ├── MovimientoController.java
│   ├── DegustacionController.java
│   ├── SensorController.java
│   └── ReporteController.java
├── service/
│   ├── TrazabilidadService.java
│   ├── ProduccionService.java
│   ├── CalidadService.java
│   ├── IoTService.java
│   └── ReporteService.java
├── repository/
│   ├── ViniedoRepository.java
│   ├── ParcelaRepository.java
│   ├── CosechaRepository.java
│   ├── LoteRepository.java
│   ├── VinoRepository.java
│   ├── BotellaRepository.java
│   └── ...
├── dto/
│   ├── request/
│   │   ├── CosechaRequest.java
│   │   ├── LoteRequest.java
│   │   └── BotellaRequest.java
│   └── response/
│       ├── PasaporteBotellaResponse.java
│       └── EstadisticasCosechaResponse.java
├── entity/
│   ├── Viniedo.java
│   ├── Parcela.java
│   ├── Cosecha.java
│   └── ...
├── exception/
│   ├── BusinessException.java
│   └── ResourceNotFoundException.java
└── util/
    ├── QRCodeGenerator.java
    └── PdfGenerator.java
```

**Endpoints REST:**

```
POST   /api/v1/vinedos              - Crear viñedo
GET    /api/v1/vinedos              - Listar viñedos
GET    /api/v1/vinedos/{id}         - Obtener viñedo
PUT    /api/v1/vinedos/{id}         - Actualizar viñedo
DELETE /api/v1/vinedos/{id}         - Eliminar viñedo

POST   /api/v1/cosechas             - Registrar cosecha
GET    /api/v1/cosechas             - Listar cosechas
GET    /api/v1/cosechas/{id}        - Obtener cosecha

POST   /api/v1/lotes                - Crear lote
POST   /api/v1/lotes/{id}/fermentar - Iniciar fermentación
POST   /api/v1/lotes/{id}/barrica   - Asignar barrica
POST   /api/v1/lotes/{id}/embotellar - Embotellar lote

GET    /api/v1/botellas/{serie}     - Obtener botella
POST   /api/v1/botellas/{id}/mover  - Mover botella
GET    /api/v1/botellas/{id}/pasaporte - Generar pasaporte

POST   /api/v1/degustaciones        - Registrar degustación
GET    /api/v1/degustaciones/{id}   - Obtener degustación

POST   /api/v1/incidentes           - Registrar incidente
PUT    /api/v1/incidentes/{id}/resolver - Resolver incidente

GET    /api/v1/sensores/{id}/mediciones - Obtener mediciones
GET    /api/v1/sensores/anomalias   - Detectar anomalías

GET    /api/v1/reportes/cosechas   - Reporte de cosechas
GET    /api/v1/reportes/calidad    - Reporte de calidad
GET    /api/v1/reportes/trazabilidad - Reporte de trazabilidad
```

### 3. Capa de Datos

**PostgreSQL (Base de Datos Principal):**
- Datos transaccionales
- Históricos completos
- Relaciones complejas
- Auditoría
- Triggers y procedimientos

**Redis (Caché y Sesiones):**
```redis
# Caché de consultas frecuentes
vinarium:botella:VIN-2018-000347 -> JSON
vinarium:viniedo:1 -> JSON
vinarium:cosecha:estadisticas -> JSON

# Sesiones de usuario
vinarium:session:user:123 -> JSON

# Cola de tareas
vinarium:queue:alertas -> List
vinarium:queue:reportes -> List

# Rate limiting
vinarium:rate:api:user:123 -> Counter
```

### 4. Capa de Integración IoT

**IoT Gateway:**
```
┌─────────────────────────────────────────┐
│         IoT Gateway (Node.js)           │
├─────────────────────────────────────────┤
│  - Protocolo MQTT                       │
│  - WebSocket para tiempo real          │
│  - Procesamiento edge                  │
│  - Buffer local ante fallos            │
└─────────────────────────────────────────┘
                    │
        ┌───────────┼───────────┐
        ▼           ▼           ▼
┌───────────┐ ┌───────────┐ ┌───────────┐
│ Sensor 1  │ │ Sensor 2  │ │ Sensor N  │
│ Temp      │ │ Humedad   │ │ Precip    │
└───────────┘ └───────────┘ └───────────┘
```

**Message Broker (RabbitMQ/Kafka):**
```
Topics/Queues:
- vinarium.sensores.temperatura
- vinarium.sensores.humedad
- vinarium.sensores.precipitacion
- vinarium.alertas.anomalias
- vinarium.eventos.movimientos
- vinarium.eventos.degustaciones
```

## Seguridad

### Autenticación y Autorización
```
┌─────────────────────────────────────────┐
│         Spring Security / JWT           │
├─────────────────────────────────────────┤
│  Roles:                                 │
│  - ADMIN: Acceso total                 │
│  - BODEGUERO: Gestión de producción    │
│  - CATADOR: Degustaciones              │
│  - LABORATORIO: Análisis químicos      │
│  - LECTURA: Solo consulta              │
└─────────────────────────────────────────┘
```

### Seguridad en Capas
- **Frontend**: Validación de entrada, sanitización
- **API**: Rate limiting, CORS, JWT validation
- **Backend**: Role-based access control, input validation
- **Datos**: Encryption at rest, SSL/TLS in transit

## Flujo de Datos

### Flujo de Trazabilidad Completa
```
1. Sensores IoT → Gateway → Message Broker → API → PostgreSQL
2. Usuario → Frontend → API → PostgreSQL
3. API → Redis (caché) → PostgreSQL
4. PostgreSQL → Triggers → Auditoría
5. API → Message Broker → Alertas → Frontend (WebSocket)
```

### Flujo de Degustación
```
1. Catador escanea QR → Frontend
2. Frontend → API → Validación botella
3. API → PostgreSQL → Registro degustación
4. API → Cálculo estadísticas
5. PostgreSQL → Trigger → Actualización ranking
6. API → Frontend → Confirmación
```

## Despliegue

### Arquitectura de Despliegue
```
┌─────────────────────────────────────────┐
│              Load Balancer              │
│              (Nginx/HAProxy)             │
└───────────────┬─────────────────────────┘
                │
    ┌───────────┼───────────┐
    ▼           ▼           ▼
┌─────────┐ ┌─────────┐ ┌─────────┐
│ App 1   │ │ App 2   │ │ App 3   │
│ (Docker)│ │ (Docker)│ │ (Docker)│
└────┬────┘ └────┬────┘ └────┬────┘
     │           │           │
     └───────────┼───────────┘
                 │
    ┌────────────┼────────────┐
    ▼            ▼            ▼
┌────────┐  ┌────────┐  ┌────────┐
│Primary │  │Replica │  │Replica │
│ PostgreSQL│PostgreSQL│PostgreSQL│
└────────┘  └────────┘  └────────┘
     │
┌────────┐
│ Redis  │
│ Cluster│
└────────┘
```

### Infraestructura como Código
```yaml
# docker-compose.yml
version: '3.8'
services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_DB: vinarium
      POSTGRES_USER: vinarium
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
  
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
  
  app:
    build: ./backend
    ports:
      - "8080:8080"
    depends_on:
      - postgres
      - redis
  
  frontend:
    build: ./frontend
    ports:
      - "3000:80"
    depends_on:
      - app
  
  rabbitmq:
    image: rabbitmq:3-management
    ports:
      - "5672:5672"
      - "15672:15672"
```

## Escalabilidad

### Escalabilidad Horizontal
- API: Stateless, puede escalar con múltiples instancias
- Frontend: CDN + Static hosting
- PostgreSQL: Read replicas para consultas
- Redis: Cluster para alta disponibilidad

### Escalabilidad Vertical
- PostgreSQL: Partitioning por año de cosecha
- Índices optimizados para consultas frecuentes
- Archivado de datos históricos > 10 años

## Monitoreo

### Métricas Clave
- Latencia de API
- Throughput de consultas
- Conexiones activas a BD
- Uso de caché (hit ratio)
- Tasa de anomalías detectadas
- Tiempo de generación de reportes

### Herramientas
- Prometheus + Grafana (métricas)
- ELK Stack (logs)
- Jaeger (tracing distribuido)
- PagerDuty (alertas)

## Testing

### Estrategia de Testing
```
tests/
├── unit/
│   ├── service/
│   │   ├── TrazabilidadServiceTest.java
│   │   └── CalidadServiceTest.java
│   └── repository/
│       └── BotellaRepositoryTest.java
├── integration/
│   ├── APIIntegrationTest.java
│   └── DatabaseIntegrationTest.java
└── e2e/
    └── FlujoTrazabilidadE2ETest.java
```

## Documentacion API

### OpenAPI/Swagger
```yaml
openapi: 3.0.0
info:
  title: VINARIUM API
  version: 1.0.0
  description: API para sistema de trazabilidad de vinos
servers:
  - url: https://api.vinarium.com/v1
paths:
  /botellas/{numero_serie}/pasaporte:
    get:
      summary: Generar pasaporte digital de botella
      parameters:
        - name: numero_serie
          in: path
          required: true
          schema:
            type: string
      responses:
        '200':
          description: Pasaporte generado exitosamente
```

## Roadmap de Implementacion

### Fase 1 - MVP (3 meses)
- ✅ Base de datos PostgreSQL
- ✅ API REST básica
- ✅ Frontend React simple
- ✅ CRUD de entidades principales

### Fase 2 - Trazabilidad (2 meses)
- QR code generation
- Movimientos de botellas
- Pasaporte digital
- Auditoría básica

### Fase 3 - Calidad (2 meses)
- Módulo de degustaciones
- Evaluación sensorial
- Análisis químico
- Ranking de vinos

### Fase 4 - IoT (2 meses)
- Integración sensores
- Message broker
- Alertas en tiempo real
- Detección de anomalías

### Fase 5 - Analytics (2 meses)
- Dashboards avanzados
- Machine learning para predicciones
- Reportes personalizados
- Exportación de datos

---

**Versión de Arquitectura**: 1.0  
**Fecha**: Agosto 2026  
**Estado**: Propuesta para implementación
