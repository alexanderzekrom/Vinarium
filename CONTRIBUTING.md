# Contributing to VINARIUM

¡Gracias por tu interés en contribuir al proyecto VINARIUM! Este documento proporciona directrices para contribuir al proyecto.

## Como Contribuir

### Reportando Issues
Si encuentras un bug o tienes una sugerencia:
1. Busca issues existentes para evitar duplicados
2. Crea un nuevo issue con un título descriptivo
3. Incluye detalles específicos:
   - Versión de PostgreSQL
   - Pasos para reproducir el problema
   - Comportamiento esperado vs actual
   - Logs o mensajes de error relevantes

### Sugerencias de Características
Para proponer nuevas características:
1. Explica el caso de uso claramente
2. Describe cómo beneficiaría al proyecto
3. Si es posible, incluye ejemplos o mockups

## Desarrollo

### Configuración del Entorno

1. **Clona el repositorio:**
```bash
git clone https://github.com/tu-usuario/vinarium.git
cd vinarium
```

2. **Configura PostgreSQL:**
```bash
# Asegúrate de tener PostgreSQL 12+ instalado
createdb vinarium
```

3. **Ejecuta el esquema:**
```bash
psql -d vinarium -f 01_schema.sql
```

4. **Carga datos de prueba:**
```bash
psql -d vinarium -f 02_datos_prueba.sql
```

5. **Opcional - Carga componentes avanzados:**
```bash
psql -d vinarium -f 05_triggers.sql
psql -d vinarium -f 06_procedimientos_transacciones.sql
```

### Flujo de Trabajo

1. **Crea una rama para tu contribución:**
```bash
git checkout -b feature/tu-caracteristica
# o
git checkout -b fix/tu-correccion
```

2. **Realiza tus cambios:**
   - Sigue el estilo de código existente
   - Agrega comentarios cuando sea necesario
   - Actualiza la documentación si corresponde

3. **Prueba tus cambios:**
   - Verifica que los scripts SQL se ejecuten sin errores
   - Prueba nuevas consultas o procedimientos
   - Asegúrate de que no rompas funcionalidad existente

4. **Commitea tus cambios:**
```bash
git add .
git commit -m "Descripción clara y concisa de tus cambios"
```

### Estilo de Código SQL

- **Indentación:** 4 espacios
- **Nombres de tablas:** snake_case en minúsculas
- **Nombres de columnas:** snake_case en minúsculas
- **Palabras reservadas:** MAYÚSCULAS (SELECT, FROM, WHERE, etc.)
- **Comentarios:** -- para comentarios de una línea
- **Bloques de código:** Usa bloques BEGIN/END para procedimientos

**Ejemplo:**
```sql
-- Buen estilo
SELECT 
    b.numero_serie,
    v.nombre AS vino,
    d.puntuacion_global
FROM botella b
JOIN lote l ON b.lote_id = l.id
JOIN vino v ON l.vino_id = v.id
WHERE b.estado = 'ALMACENADA';

-- Estilo a evitar
select b.numero_serie,v.nombre,d.puntuacion_global from botella b join lote l on b.lote_id=l.id where b.estado='ALMACENADA';
```

### Documentación

- **README.md:** Actualiza si agregas nuevas características
- **Comentarios en código:** Explica lógica compleja
- **Archivos .md:** Usa formato Markdown estándar
- **Diagramas:** Usa ASCII art o Mermaid para diagramas

## Pull Requests

### Antes de abrir un PR
- [ ] Tu código sigue el estilo del proyecto
- [ ] Has probado tus cambios localmente
- [ ] Has actualizado la documentación
- [ ] Tu rama está actualizada con la rama principal
- [ ] Los commits tienen mensajes claros

### Estructura del PR
1. **Título:** Descripción breve del cambio
2. **Descripción:**
   - ¿Qué problema resuelve?
   - ¿Cómo lo resuelve?
   - ¿Hay breaking changes?
3. **Screenshots:** Si aplica (para UI futura)
4. **Checklist:** Confirma que has completado los requisitos

### Proceso de Revisión
1. Los mantenedores revisarán tu PR
2. Pueden solicitar cambios
3. Responde a los comentarios de manera oportuna
4. Una vez aprobado, tu PR será mergeado

## Testing

### Pruebas de SQL
```bash
# Prueba un script específico
psql -d vinarium -f 03_consultas_basicas.sql

# Verifica que no haya errores
echo $?
```

### Pruebas de Procedimientos
```sql
-- Prueba un procedimiento
CALL sp_generar_pasaporte_botella('VIN-2018-000347');
```

## Recursos de Aprendizaje

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [SQL Style Guide](https://www.sqlstyle.guide/)
- [Git Handbook](https://guides.github.com/introduction/git-handbook/)
- [Effective Git](https://github.com/git-guides/effective-git)

## Codigo de Conducta

- Sé respetuoso y considerado
- Acepta críticas constructivas
- Enfócate en qué es mejor para el proyecto
- Muestra empatía hacia otros contribuyentes

## Contacto

Para preguntas sobre contribuciones:
- Abre un issue en GitHub
- Contacta a los mantenedores del proyecto

## Areas de Contribucion Sugeridas

- [ ] Mejorar documentación de consultas
- [ ] Agregar más casos de prueba
- [ ] Optimizar índices de base de datos
- [ ] Crear scripts de utilidad adicionales
- [ ] Agregar ejemplos de uso en diferentes idiomas
- [ ] Mejorar documentación de arquitectura
- [ ] Crear diagramas visuales adicionales

---

¡Gracias por contribuir a VINARIUM!
