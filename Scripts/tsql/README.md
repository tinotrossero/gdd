# Modelado de Datos - Sistema de Gestión de Sillones

## Estrategia de Implementación

### 1. Esquema y Organización
- Se creó un esquema `sincronizados` para mantener una clara separación con el esquema original `gd_esquema`.
- Esta separación permite mantener la integridad de los datos originales mientras se trabaja con la nueva estructura.

### 2. Normalización de Datos
#### 2.1 Entidades Geográficas
- Se implementó una estructura jerárquica Provincia -> Localidad para evitar redundancia y mantener consistencia.
- Las provincias y localidades se extraen de múltiples fuentes (Sucursal, Cliente, Proveedor) para asegurar una base de datos unificada.

#### 2.2 Entidades Principales
- **Sucursal**: Se mantiene el número de sucursal como clave primaria natural.
- **Cliente**: Se utiliza el DNI como identificador único.
- **Proveedor**: Se utiliza el CUIT como identificador único.
- **Sillón**: Se implementó una estructura que separa el modelo del sillón de sus medidas específicas.

### 3. Decisiones de Diseño

#### 3.1 Materiales y Tipos
- Se creó una estructura jerárquica para los materiales:
  - `TipoMaterial`: Categorización general (Tela, Madera, Relleno)
  - `Material`: Información base del material
  - Tablas específicas para cada tipo (Tela, Madera, Relleno) con sus atributos particulares

#### 3.2 Gestión de Pedidos y Facturas
- Se implementó una estructura que permite:
  - Seguimiento del estado de pedidos
  - Relación entre pedidos y facturas
  - Detalle de pedidos y facturas separados para mejor mantenimiento

#### 3.3 Compras y Proveedores
- Se mantiene un registro detallado de compras con:
  - Información del proveedor
  - Detalle de materiales comprados
  - Precios y cantidades

### 4. Consideraciones Técnicas

#### 4.1 Manejo de Duplicados
- Se utilizó `ROW_NUMBER()` con `PARTITION BY` para eliminar duplicados en las inserciones.
- Esto asegura la integridad de los datos al cargar desde la tabla maestra.

#### 4.2 Claves Foráneas
- Se implementaron restricciones de integridad referencial para mantener la consistencia de los datos.
- Las relaciones se establecieron considerando el flujo natural de los procesos de negocio.

#### 4.3 Tipos de Datos
- Se utilizaron tipos de datos apropiados para cada campo:
  - `DECIMAL(18,2)` para valores monetarios
  - `NVARCHAR(255)` para textos
  - `DATETIME2(6)` para fechas con precisión
  - `BIGINT` para identificadores numéricos grandes

### 5. Ventajas del Diseño

1. **Escalabilidad**: La estructura permite agregar nuevos tipos de materiales o características sin modificar la estructura base.
2. **Mantenibilidad**: La separación en esquemas y la normalización facilitan el mantenimiento.
3. **Integridad**: Las restricciones de clave foránea aseguran la consistencia de los datos.
4. **Flexibilidad**: El diseño permite adaptarse a cambios en los requisitos del negocio.

### 6. Consideraciones para el Futuro

1. **Índices**: Se podrían agregar índices para optimizar consultas frecuentes.
2. **Auditoría**: Se podría implementar un sistema de auditoría para rastrear cambios.
3. **Particionamiento**: Para tablas grandes, se podría considerar el particionamiento.
4. **Procedimientos Almacenados**: Se podrían crear para operaciones comunes. 