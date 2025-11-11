USE [GD1C2025];
GO 

-- Crear el esquema sincronizados para organizar las tablas
CREATE SCHEMA [sincronizados];
GO

-- Crear tabla Provincia para almacenar las provincias únicas del sistema
CREATE TABLE GD1C2025.sincronizados.Provincia (
    Provincia_Id INT IDENTITY(1,1) PRIMARY KEY,
    Provincia_Nombre NVARCHAR(255) NOT NULL UNIQUE
);
GO

-- Insertar provincias únicas desde la tabla maestra, combinando provincias de sucursales, clientes y proveedores
INSERT INTO GD1C2025.sincronizados.Provincia (Provincia_Nombre)
SELECT DISTINCT Sucursal_Provincia
FROM GD1C2025.gd_esquema.Maestra
WHERE Sucursal_Provincia IS NOT NULL
UNION
SELECT DISTINCT Cliente_Provincia
FROM GD1C2025.gd_esquema.Maestra
WHERE Cliente_Provincia IS NOT NULL
UNION
SELECT DISTINCT Proveedor_Provincia
FROM GD1C2025.gd_esquema.Maestra
WHERE Proveedor_Provincia IS NOT NULL;
GO

-- Crear tabla Localidad para almacenar las localidades y su relación con provincias
CREATE TABLE GD1C2025.sincronizados.Localidad (
    Localidad_Id INT IDENTITY(1,1) PRIMARY KEY,
    Localidad_Nombre NVARCHAR(255) NOT NULL,
    Localidad_Provincia INT NOT NULL,
    FOREIGN KEY (Localidad_Provincia) REFERENCES GD1C2025.sincronizados.Provincia(Provincia_Id)
);
GO

-- Insertar localidades únicas desde la tabla maestra, relacionándolas con sus provincias correspondientes
INSERT INTO GD1C2025.sincronizados.Localidad (Localidad_Nombre, Localidad_Provincia)
SELECT DISTINCT m.Sucursal_Localidad, p.Provincia_Id
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Provincia p ON m.Sucursal_Provincia = p.Provincia_Nombre
WHERE m.Sucursal_Localidad IS NOT NULL

UNION

SELECT DISTINCT m.Cliente_Localidad, p.Provincia_Id
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Provincia p ON m.Cliente_Provincia = p.Provincia_Nombre
WHERE m.Cliente_Localidad IS NOT NULL

UNION

SELECT DISTINCT m.Proveedor_Localidad, p.Provincia_Id
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Provincia p ON m.Proveedor_Provincia = p.Provincia_Nombre
WHERE m.Proveedor_Localidad IS NOT NULL;
GO

-- Crear tabla Sucursal para almacenar la información de las sucursales
CREATE TABLE GD1C2025.sincronizados.Sucursal (
    Sucursal_NroSucursal BIGINT PRIMARY KEY,
    Sucursal_Direccion NVARCHAR(255),
    Sucursal_Telefono NVARCHAR(255),
    Sucursal_Mail NVARCHAR(255),
    Sucursal_Localidad INT NOT NULL,
    FOREIGN KEY (Sucursal_Localidad) REFERENCES GD1C2025.sincronizados.Localidad(Localidad_Id)
);
GO

-- Insertar sucursales únicas desde la tabla maestra, eliminando duplicados
INSERT INTO GD1C2025.sincronizados.Sucursal (Sucursal_NroSucursal, Sucursal_Direccion, Sucursal_Telefono, Sucursal_Mail, Sucursal_Localidad)
SELECT 
m.Sucursal_NroSucursal,
m.Sucursal_Direccion,
m.Sucursal_telefono,
m.Sucursal_mail,
m.Localidad_Id
FROM(
SELECT  
    m.Sucursal_NroSucursal,
    m.Sucursal_Direccion,
    m.Sucursal_telefono,
    m.Sucursal_mail,
    l.Localidad_Id,
    ROW_NUMBER() OVER (PARTITION BY m.Sucursal_NroSucursal ORDER BY m.Sucursal_NroSucursal) as rank
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Localidad l ON l.Localidad_Nombre = m.Sucursal_Localidad
) m
WHERE m.rank = 1;
GO

-- Crear tabla Cliente para almacenar la información de los clientes
CREATE TABLE GD1C2025.sincronizados.Cliente (
    Cliente_Dni BIGINT PRIMARY KEY,
    Cliente_Nombre NVARCHAR(255),
    Cliente_Apellido NVARCHAR(255),
    Cliente_FechaNacimiento DATETIME2(6),
    Cliente_Direccion NVARCHAR(255),
    Cliente_Mail NVARCHAR(255),
    Cliente_Telefono NVARCHAR(255),
    Cliente_Localidad INT NOT NULL,
    FOREIGN KEY (Cliente_Localidad) REFERENCES GD1C2025.sincronizados.Localidad(Localidad_Id)
);
GO

-- Insertar clientes únicos desde la tabla maestra, eliminando duplicados
INSERT INTO GD1C2025.sincronizados.Cliente (Cliente_Dni, Cliente_Nombre, Cliente_Apellido, Cliente_FechaNacimiento, Cliente_Direccion, Cliente_Mail, Cliente_Telefono, Cliente_Localidad)
SELECT 
m.Cliente_Dni,
m.Cliente_Nombre,
m.Cliente_Apellido,
m.Cliente_FechaNacimiento,
m.Cliente_Direccion,
m.Cliente_Mail,
m.Cliente_Telefono,
m.Localidad_Id
FROM 
(
SELECT
    m.Cliente_Dni,
    m.Cliente_Nombre,
    m.Cliente_Apellido,
    m.Cliente_FechaNacimiento,
    m.Cliente_Direccion,
    m.Cliente_Mail,
    m.Cliente_Telefono,
    l.Localidad_Id,
    ROW_NUMBER() OVER (PARTITION BY m.Cliente_Dni ORDER BY m.Cliente_Dni) as rank
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Localidad l ON l.Localidad_Nombre = m.Cliente_Localidad
)m
WHERE m.rank=1;
GO

-- Crear tabla PedidoEstado para almacenar los posibles estados de un pedido
CREATE TABLE GD1C2025.sincronizados.PedidoEstado (
    Estado_Id INT IDENTITY(1,1) PRIMARY KEY,
    Estado_Descripcion NVARCHAR(255) NOT NULL UNIQUE
);
GO

-- Insertar estados únicos de pedidos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.PedidoEstado (Estado_Descripcion)
SELECT DISTINCT Pedido_Estado
FROM GD1C2025.gd_esquema.Maestra
WHERE Pedido_Estado IS NOT NULL;
GO

-- Crear tabla Pedido para almacenar la información de los pedidos
CREATE TABLE GD1C2025.sincronizados.Pedido (
    Pedido_Numero DECIMAL(18,0) PRIMARY KEY,
    Pedido_Fecha DATETIME2(6),
    Pedido_Total DECIMAL(18,2),
    Pedido_CancelacionFecha DATETIME2(6),
    Pedido_CancelacionMotivo VARCHAR(255),
    Pedido_Sucursal BIGINT NOT NULL,
    Pedido_Cliente BIGINT NOT NULL,
    Pedido_Estado INT NOT NULL,
    FOREIGN KEY (Pedido_Sucursal) REFERENCES GD1C2025.sincronizados.Sucursal(Sucursal_NroSucursal),
    FOREIGN KEY (Pedido_Cliente) REFERENCES GD1C2025.sincronizados.Cliente(Cliente_Dni),
    FOREIGN KEY (Pedido_Estado) REFERENCES GD1C2025.sincronizados.PedidoEstado(Estado_Id)
);
GO

-- Insertar pedidos únicos desde la tabla maestra, relacionándolos con sus estados
INSERT INTO GD1C2025.sincronizados.Pedido (Pedido_Numero, Pedido_Fecha, Pedido_Total, Pedido_CancelacionFecha, Pedido_CancelacionMotivo, Pedido_Sucursal, Pedido_Cliente, Pedido_Estado)
SELECT 
	m.Pedido_Numero,
    m.Pedido_Fecha,
    m.Pedido_Total,
    m.Pedido_Cancelacion_Fecha,
    m.Pedido_Cancelacion_Motivo,
    m.Sucursal_NroSucursal,
    m.Cliente_Dni,
    m.Estado_Id
FROM
(
SELECT
    m.Pedido_Numero,
    m.Pedido_Fecha,
    m.Pedido_Total,
    m.Pedido_Cancelacion_Fecha,
    m.Pedido_Cancelacion_Motivo,
    m.Sucursal_NroSucursal,
    m.Cliente_Dni,
    e.Estado_Id,
    ROW_NUMBER() OVER (PARTITION BY m.Pedido_Numero ORDER BY m.Pedido_Numero) as rank
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.PedidoEstado e ON m.Pedido_Estado = e.Estado_Descripcion
) m
WHERE m.rank=1;
GO

-- Crear tabla SillonModelo para almacenar los modelos de sillones disponibles
CREATE TABLE GD1C2025.sincronizados.SillonModelo (
    SillonModelo_Codigo BIGINT PRIMARY KEY,
    SillonModelo_Modelo NVARCHAR(255),
    SillonModelo_Descripcion NVARCHAR(255),
    SillonModelo_Precio DECIMAL(18,2)
);
GO

-- Insertar modelos de sillones únicos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.SillonModelo (SillonModelo_Codigo, SillonModelo_Modelo, SillonModelo_Descripcion, SillonModelo_Precio)
SELECT 
    m.Sillon_Modelo_Codigo,
    m.Sillon_Modelo,
    m.Sillon_Modelo_Descripcion,
    m.Sillon_Modelo_Precio
FROM
(
    SELECT
        m.Sillon_Modelo_Codigo,
        m.Sillon_Modelo,
        m.Sillon_Modelo_Descripcion,
        m.Sillon_Modelo_Precio,
        ROW_NUMBER() OVER (PARTITION BY m.Sillon_Modelo_Codigo ORDER BY m.Sillon_Modelo_Codigo) as rank
    FROM GD1C2025.gd_esquema.Maestra m
    WHERE m.Sillon_Modelo_Codigo IS NOT NULL
) m
WHERE m.rank = 1;
GO

-- Crear tabla Medida para almacenar las diferentes medidas de los sillones
CREATE TABLE GD1C2025.sincronizados.Medida (
    Medida_Id INT IDENTITY(1,1) PRIMARY KEY,
    Medida_Alto DECIMAL(18,2),
    Medida_Ancho DECIMAL(18,2),
    Medida_Profundidad DECIMAL(18,2),
    Medida_Precio DECIMAL(18,2)
);
GO

-- Insertar medidas únicas desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Medida (Medida_Alto, Medida_Ancho, Medida_Profundidad, Medida_Precio)
SELECT 
    m.Sillon_Medida_Alto,
    m.Sillon_Medida_Ancho,
    m.Sillon_Medida_Profundidad,
    m.Sillon_Medida_Precio
FROM (
    SELECT
        m.Sillon_Medida_Alto,
        m.Sillon_Medida_Ancho,
        m.Sillon_Medida_Profundidad,
        m.Sillon_Medida_Precio,
        ROW_NUMBER() OVER (PARTITION BY m.Sillon_Medida_Alto, m.Sillon_Medida_Ancho, m.Sillon_Medida_Profundidad, m.Sillon_Medida_Precio ORDER BY m.Sillon_Medida_Alto) as rank
    FROM GD1C2025.gd_esquema.Maestra m
    WHERE m.Sillon_Medida_Alto IS NOT NULL
) m
WHERE m.rank = 1;
GO

-- Crear tabla Sillon para almacenar los sillones individuales
CREATE TABLE GD1C2025.sincronizados.Sillon (
    Sillon_Codigo BIGINT PRIMARY KEY,
    Sillon_ModeloSillon BIGINT NOT NULL,
    Sillon_Medidas INT NOT NULL,
    FOREIGN KEY (Sillon_ModeloSillon) REFERENCES GD1C2025.sincronizados.SillonModelo(SillonModelo_Codigo),
    FOREIGN KEY (Sillon_Medidas) REFERENCES GD1C2025.sincronizados.Medida(Medida_Id)
);
GO

-- Insertar sillones únicos desde la tabla maestra, relacionándolos con sus modelos y medidas
INSERT INTO GD1C2025.sincronizados.Sillon (Sillon_Codigo, Sillon_ModeloSillon, Sillon_Medidas)
SELECT
    m.Sillon_Codigo,
    m.Sillon_Modelo_Codigo,
    md.Medida_Id
FROM (
    SELECT
        m.Sillon_Codigo,
        m.Sillon_Modelo_Codigo,
        m.Sillon_Medida_Alto,
        m.Sillon_Medida_Ancho,
        m.Sillon_Medida_Profundidad,
        m.Sillon_Medida_Precio,
        ROW_NUMBER() OVER (PARTITION BY m.Sillon_Codigo ORDER BY m.Sillon_Codigo) as rank
    FROM GD1C2025.gd_esquema.Maestra m
    WHERE m.Sillon_Codigo IS NOT NULL
) m
INNER JOIN GD1C2025.sincronizados.Medida md 
    ON m.Sillon_Medida_Alto = md.Medida_Alto
    AND m.Sillon_Medida_Ancho = md.Medida_Ancho
    AND m.Sillon_Medida_Profundidad = md.Medida_Profundidad
    AND m.Sillon_Medida_Precio = md.Medida_Precio
WHERE m.rank = 1;
GO

-- Crear tabla DetallePedido para almacenar los detalles de cada pedido
CREATE TABLE GD1C2025.sincronizados.DetallePedido (
    DetallePedido_Pedido DECIMAL(18,0),
    DetallePedido_Sillon BIGINT,
    DetallePedido_Precio DECIMAL(18,2),
    DetallePedido_Cantidad BIGINT,
    DetallePedido_SubTotal DECIMAL(18,2),
    PRIMARY KEY (DetallePedido_Pedido, DetallePedido_Sillon),
    FOREIGN KEY (DetallePedido_Pedido) REFERENCES GD1C2025.sincronizados.Pedido(Pedido_Numero),
    FOREIGN KEY (DetallePedido_Sillon) REFERENCES GD1C2025.sincronizados.Sillon(Sillon_Codigo)
);
GO

-- Insertar detalles de pedidos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.DetallePedido (DetallePedido_Pedido, DetallePedido_Sillon, DetallePedido_Precio, DetallePedido_Cantidad, DetallePedido_SubTotal)
SELECT 
    m.Pedido_Numero,
    m.Sillon_Codigo,
    m.Detalle_Pedido_Precio,
    m.Detalle_Pedido_Cantidad,
    m.Detalle_Pedido_SubTotal
FROM (
    SELECT
        m.Pedido_Numero,
        m.Sillon_Codigo,
        m.Detalle_Pedido_Precio,
        m.Detalle_Pedido_Cantidad,
        m.Detalle_Pedido_SubTotal,
        ROW_NUMBER() OVER (PARTITION BY m.Pedido_Numero, m.Sillon_Codigo ORDER BY m.Pedido_Numero) as rank
    FROM GD1C2025.gd_esquema.Maestra m
    WHERE m.Pedido_Numero IS NOT NULL AND m.Sillon_Codigo IS NOT NULL
) m
WHERE m.rank = 1;
GO

-- Crear tabla TipoMaterial para almacenar los tipos de materiales disponibles
CREATE TABLE GD1C2025.sincronizados.TipoMaterial (
    TipoMaterial_Id INT IDENTITY(1,1) PRIMARY KEY,
    TipoMaterial_Nombre NVARCHAR(255) NOT NULL UNIQUE
);
GO

-- Insertar tipos de materiales únicos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.TipoMaterial (TipoMaterial_Nombre)
SELECT DISTINCT Material_Tipo
FROM GD1C2025.gd_esquema.Maestra
WHERE Material_Tipo IS NOT NULL;
GO

-- Crear tabla Material para almacenar los materiales disponibles
CREATE TABLE GD1C2025.sincronizados.Material (
    Material_Id INT IDENTITY(1,1) PRIMARY KEY,
    Material_TipoMaterial INT NOT NULL,
    Material_Nombre NVARCHAR(255),
    Material_Descripcion NVARCHAR(255),
    Material_Precio DECIMAL(38,2),
    FOREIGN KEY (Material_TipoMaterial) REFERENCES GD1C2025.sincronizados.TipoMaterial(TipoMaterial_Id)
);
GO

-- Insertar materiales únicos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Material (Material_TipoMaterial, Material_Nombre, Material_Descripcion, Material_Precio)
SELECT 
    tm.TipoMaterial_Id,
    m.Material_Nombre,
    m.Material_Descripcion,
    m.Material_Precio
FROM (
    SELECT
        m.Material_Tipo,
        m.Material_Nombre,
        m.Material_Descripcion,
        m.Material_Precio,
        ROW_NUMBER() OVER (PARTITION BY m.Material_Nombre ORDER BY m.Material_Nombre) as rank
    FROM GD1C2025.gd_esquema.Maestra m
    WHERE m.Material_Nombre IS NOT NULL
) m
JOIN GD1C2025.sincronizados.TipoMaterial tm ON m.Material_Tipo = tm.TipoMaterial_Nombre
WHERE m.rank = 1;
GO

-- Crear tabla Tela para almacenar información específica de materiales tipo tela
CREATE TABLE GD1C2025.sincronizados.Tela (
    Tela_Material INT PRIMARY KEY,
    Tela_Color NVARCHAR(255),
    Tela_Textura NVARCHAR(255),
    FOREIGN KEY (Tela_Material) REFERENCES GD1C2025.sincronizados.Material(Material_Id)
);
GO

-- Insertar telas desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Tela (Tela_Material, Tela_Color, Tela_Textura)
SELECT DISTINCT mat.Material_Id, m.Tela_Color, m.Tela_Textura
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Material mat ON m.Material_Nombre = mat.Material_Nombre
JOIN GD1C2025.sincronizados.TipoMaterial tmat ON mat.Material_TipoMaterial = tmat.TipoMaterial_Id
WHERE m.Tela_Color IS NOT NULL AND tmat.TipoMaterial_Nombre='Tela';
GO

-- Crear tabla Madera para almacenar información específica de materiales tipo madera
CREATE TABLE GD1C2025.sincronizados.Madera (
    Madera_Material INT PRIMARY KEY,
    Madera_Color NVARCHAR(255),
    Madera_Dureza NVARCHAR(255),
    FOREIGN KEY (Madera_Material) REFERENCES GD1C2025.sincronizados.Material(Material_Id)
);
GO

-- Insertar maderas desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Madera (Madera_Material, Madera_Color, Madera_Dureza)
SELECT DISTINCT mat.Material_Id, m.Madera_Color, m.Madera_Dureza
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Material mat ON m.Material_Nombre = mat.Material_Nombre
JOIN GD1C2025.sincronizados.TipoMaterial tmat ON mat.Material_TipoMaterial = tmat.TipoMaterial_Id
WHERE m.Madera_Color IS NOT NULL AND tmat.TipoMaterial_Nombre='Madera';
GO

-- Crear tabla Relleno para almacenar información específica de materiales tipo relleno
CREATE TABLE GD1C2025.sincronizados.Relleno (
    Relleno_Material INT PRIMARY KEY,
    Relleno_Densidad DECIMAL(38,2),
    FOREIGN KEY (Relleno_Material) REFERENCES GD1C2025.sincronizados.Material(Material_Id)
);
GO

-- Insertar rellenos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Relleno (Relleno_Material, Relleno_Densidad)
SELECT DISTINCT mat.Material_Id, m.Relleno_Densidad
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Material mat ON m.Material_Nombre = mat.Material_Nombre
JOIN GD1C2025.sincronizados.TipoMaterial tmat ON mat.Material_TipoMaterial = tmat.TipoMaterial_Id
WHERE m.Relleno_Densidad IS NOT NULL AND tmat.TipoMaterial_Nombre='Relleno';
GO

-- Crear tabla MaterialSillon para almacenar la relación entre materiales y sillones
CREATE TABLE GD1C2025.sincronizados.MaterialSillon (
    MaterialSillon_Sillon BIGINT,
    MaterialSillon_Material INT,
    PRIMARY KEY (MaterialSillon_Sillon, MaterialSillon_Material),
    FOREIGN KEY (MaterialSillon_Sillon) REFERENCES GD1C2025.sincronizados.Sillon(Sillon_Codigo),
    FOREIGN KEY (MaterialSillon_Material) REFERENCES GD1C2025.sincronizados.Material(Material_Id)
);
GO

-- NOTA: No hay columna directa con cantidad de material por sillón en la maestra,
-- pero si se infiere que cada sillón usa 1 material único, hacemos una carga básica.

INSERT INTO GD1C2025.sincronizados.MaterialSillon (MaterialSillon_Sillon, MaterialSillon_Material)
SELECT DISTINCT 
    s.Sillon_Codigo,
    m.Material_Id
FROM GD1C2025.gd_esquema.Maestra ma
JOIN GD1C2025.sincronizados.Sillon s ON s.Sillon_Codigo = ma.Sillon_Codigo
JOIN GD1C2025.sincronizados.Material m ON m.Material_Nombre = ma.Material_Nombre;
GO

-- Crear tabla Factura para almacenar la información de las facturas
CREATE TABLE GD1C2025.sincronizados.Factura (
    Factura_Numero BIGINT PRIMARY KEY,
    Factura_Fecha DATETIME2(6),
    Factura_Total DECIMAL(38,2),
    Factura_Cliente BIGINT NOT NULL,
    Factura_Sucursal BIGINT NOT NULL,
    FOREIGN KEY (Factura_Cliente) REFERENCES GD1C2025.sincronizados.Cliente(Cliente_Dni),
    FOREIGN KEY (Factura_Sucursal) REFERENCES GD1C2025.sincronizados.Sucursal(Sucursal_NroSucursal)
);
GO

-- Insertar facturas desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Factura (Factura_Numero, Factura_Fecha, Factura_Total, Factura_Cliente, Factura_Sucursal)
SELECT DISTINCT 
    m.Factura_Numero,
    m.Factura_Fecha,
    m.Factura_Total,
    m.Cliente_Dni,
    m.Sucursal_NroSucursal
FROM GD1C2025.gd_esquema.Maestra m
WHERE m.Factura_Numero IS NOT NULL;
GO

-- Crear tabla DetalleFactura para almacenar los detalles de cada factura
CREATE TABLE GD1C2025.sincronizados.DetalleFactura (
    DetalleFactura_Factura BIGINT,
    DetalleFactura_DetallePedido_Pedido DECIMAL(18,0),
    DetalleFactura_DetallePedido_Sillon BIGINT,
    DetalleFactura_Precio DECIMAL(18,2),
    DetalleFactura_Cantidad DECIMAL(18,0),
    DetalleFactura_Subtotal DECIMAL(18,2),
    PRIMARY KEY (DetalleFactura_Factura, DetalleFactura_DetallePedido_Pedido , DetalleFactura_DetallePedido_Sillon),
    FOREIGN KEY (DetalleFactura_Factura) REFERENCES GD1C2025.sincronizados.Factura(Factura_Numero),
    FOREIGN KEY (DetalleFactura_DetallePedido_Pedido, DetalleFactura_DetallePedido_Sillon) 
        REFERENCES GD1C2025.sincronizados.DetallePedido(DetallePedido_Pedido, DetallePedido_Sillon)
);
GO

-- Insertar detalles de facturas desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.DetalleFactura (
    DetalleFactura_Factura,
    DetalleFactura_DetallePedido_Pedido,
    DetalleFactura_DetallePedido_Sillon,
    DetalleFactura_Precio,
    DetalleFactura_Cantidad,
    DetalleFactura_Subtotal
)
SELECT DISTINCT 
    m.Factura_Numero,
    m.Pedido_Numero,
    dp.DetallePedido_Sillon,
    m.Detalle_Factura_Precio,
    m.Detalle_Factura_Cantidad,
    m.Detalle_Factura_SubTotal
FROM GD1C2025.gd_esquema.Maestra m
LEFT JOIN GD1C2025.sincronizados.DetallePedido dp ON dp.DetallePedido_Pedido  = m.Pedido_Numero AND dp.DetallePedido_SubTotal = m.Detalle_Factura_SubTotal
WHERE m.Factura_Numero IS NOT NULL AND m.Pedido_Numero IS NOT NULL;
GO

-- Crear tabla Envio para almacenar la información de los envíos
CREATE TABLE GD1C2025.sincronizados.Envio (
    Envio_Numero DECIMAL(18,0) PRIMARY KEY,
    Envio_FechaProgramada DATETIME2(6),
    Envio_Fecha DATETIME2(6),
    Envio_ImporteTraslado DECIMAL(18,2),
    Envio_ImporteSubida DECIMAL(18,2),
    Envio_Total DECIMAL(18,2),
    Envio_Factura BIGINT NOT NULL,
    FOREIGN KEY (Envio_Factura) REFERENCES GD1C2025.sincronizados.Factura(Factura_Numero)
);
GO

-- Insertar envíos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Envio (
    Envio_Numero,
    Envio_FechaProgramada,
    Envio_Fecha,
    Envio_ImporteTraslado,
    Envio_ImporteSubida,
    Envio_Total,
    Envio_Factura
)
SELECT DISTINCT 
    m.Envio_Numero,
    m.Envio_Fecha_Programada,
    m.Envio_Fecha,
    m.Envio_ImporteTraslado,
    m.Envio_importeSubida,
    m.Envio_Total,
    m.Factura_Numero
FROM GD1C2025.gd_esquema.Maestra m
WHERE m.Envio_Numero IS NOT NULL;
GO

-- Crear tabla Proveedor para almacenar la información de los proveedores
CREATE TABLE GD1C2025.sincronizados.Proveedor (
    Proveedor_Cuit NVARCHAR(255) PRIMARY KEY,
    Proveedor_RazonSocial NVARCHAR(255),
    Proveedor_Telefono NVARCHAR(255),
    Proveedor_Mail NVARCHAR(255),
    Proveedor_Direccion NVARCHAR(255),
    Proveedor_Localidad INT NOT NULL,
    FOREIGN KEY (Proveedor_Localidad) REFERENCES GD1C2025.sincronizados.Localidad(Localidad_Id)
);
GO

-- Insertar proveedores únicos desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Proveedor ( Proveedor_Cuit, Proveedor_RazonSocial, Proveedor_Telefono, Proveedor_Mail, Proveedor_Direccion,Proveedor_Localidad)
SELECT DISTINCT
    m.Proveedor_Cuit,
    m.Proveedor_RazonSocial,
    m.Proveedor_Telefono,
    m.Proveedor_Mail,
    m.Proveedor_Direccion,
    m.Localidad_Id
FROM (
        SELECT
             m.Proveedor_Cuit,
             m.Proveedor_RazonSocial,
             m.Proveedor_Telefono,
             m.Proveedor_Mail,
             m.Proveedor_Direccion,
             l.Localidad_Id,
             ROW_NUMBER() OVER (PARTITION BY m.Proveedor_Cuit ORDER BY m.Proveedor_Cuit) as rank
         FROM GD1C2025.gd_esquema.Maestra m
                  JOIN GD1C2025.sincronizados.Localidad l ON l.Localidad_Nombre = m.Proveedor_Localidad
         WHERE m.Proveedor_Cuit IS NOT NULL
     ) m
WHERE m.rank = 1;
GO

-- Crear tabla Compra para almacenar la información de las compras
CREATE TABLE GD1C2025.sincronizados.Compra (
    Compra_Numero DECIMAL(18,0) PRIMARY KEY,
    Compra_Fecha DATETIME2(6),
    Compra_Total DECIMAL(18,2),
    Compra_Proveedor NVARCHAR(255) NOT NULL,
    Compra_Sucursal BIGINT,
    FOREIGN KEY (Compra_Proveedor) REFERENCES GD1C2025.sincronizados.Proveedor (Proveedor_Cuit),
    FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.Sucursal (Sucursal_NroSucursal),
);
GO

-- Insertar compras desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.Compra (Compra_Numero, Compra_Fecha, Compra_Total, Compra_Proveedor, Compra_Sucursal)
SELECT DISTINCT 
    m.Compra_Numero,
    m.Compra_Fecha,
    m.Compra_Total,
    m.Proveedor_Cuit,
    m.Sucursal_NroSucursal
FROM GD1C2025.gd_esquema.Maestra m
WHERE m.Compra_Numero IS NOT NULL;
GO

-- Crear tabla DetalleCompra para almacenar los detalles de cada compra
CREATE TABLE GD1C2025.sincronizados.DetalleCompra (
    DetalleCompra_Compra DECIMAL(18,0),
    DetalleCompra_Material INT,
    DetalleCompra_Precio DECIMAL(18,2),
    DetalleCompra_Subtotal DECIMAL(18,2),
    DetalleCompra_Cantidad DECIMAL(18,0),
    PRIMARY KEY (DetalleCompra_Compra, DetalleCompra_Material),
    FOREIGN KEY (DetalleCompra_Compra) REFERENCES GD1C2025.sincronizados.Compra(Compra_Numero),
    FOREIGN KEY (DetalleCompra_Material) REFERENCES GD1C2025.sincronizados.Material(Material_Id)
);
GO

-- Insertar detalles de compras desde la tabla maestra
INSERT INTO GD1C2025.sincronizados.DetalleCompra (
    DetalleCompra_Compra,
    DetalleCompra_Material,
    DetalleCompra_Precio,
    DetalleCompra_Subtotal,
    DetalleCompra_Cantidad
)
SELECT DISTINCT 
    m.Compra_Numero,
    mat.Material_Id,
    m.Detalle_Compra_Precio,
    m.Detalle_Compra_SubTotal,
    m.Detalle_Compra_Cantidad
FROM GD1C2025.gd_esquema.Maestra m
JOIN GD1C2025.sincronizados.Material mat ON mat.Material_Nombre = m.Material_Nombre
WHERE m.Compra_Numero IS NOT NULL;
GO

-- Crear índices para optimizar las búsquedas y joins más comunes
CREATE INDEX IX_Provincia_Nombre ON GD1C2025.sincronizados.Provincia(Provincia_Nombre);
GO
CREATE INDEX IX_Localidad_Nombre ON GD1C2025.sincronizados.Localidad(Localidad_Nombre);
GO
CREATE INDEX IX_Cliente_Nombre_Apellido ON GD1C2025.sincronizados.Cliente(Cliente_Nombre, Cliente_Apellido);
GO
CREATE INDEX IX_Cliente_Mail ON GD1C2025.sincronizados.Cliente(Cliente_Mail);
GO
CREATE INDEX IX_Pedido_Fecha ON GD1C2025.sincronizados.Pedido(Pedido_Fecha);
GO
CREATE INDEX IX_Pedido_Estado ON GD1C2025.sincronizados.Pedido(Pedido_Estado);
GO
CREATE INDEX IX_Factura_Fecha ON GD1C2025.sincronizados.Factura(Factura_Fecha);
GO
CREATE INDEX IX_Factura_Cliente ON GD1C2025.sincronizados.Factura(Factura_Cliente);
GO
CREATE INDEX IX_Compra_Fecha ON GD1C2025.sincronizados.Compra(Compra_Fecha);
GO
CREATE INDEX IX_Compra_Proveedor ON GD1C2025.sincronizados.Compra(Compra_Proveedor);
GO
CREATE INDEX IX_Material_Nombre ON GD1C2025.sincronizados.Material(Material_Nombre);
GO
CREATE INDEX IX_Material_TipoMaterial ON GD1C2025.sincronizados.Material(Material_TipoMaterial);
GO
CREATE INDEX IX_DetallePedido_Sillon ON GD1C2025.sincronizados.DetallePedido(DetallePedido_Sillon);
GO
CREATE INDEX IX_DetalleFactura_DetallePedido ON GD1C2025.sincronizados.DetalleFactura(DetalleFactura_DetallePedido_Pedido, DetalleFactura_DetallePedido_Sillon);
GO
CREATE INDEX IX_Envio_Fecha ON GD1C2025.sincronizados.Envio(Envio_Fecha);
GO
CREATE INDEX IX_Proveedor_RazonSocial ON GD1C2025.sincronizados.Proveedor(Proveedor_RazonSocial);
GO
CREATE INDEX IX_Sillon_ModeloSillon ON GD1C2025.sincronizados.Sillon(Sillon_ModeloSillon);
GO
CREATE INDEX IX_Sillon_Medidas ON GD1C2025.sincronizados.Sillon(Sillon_Medidas);
GO

-- Crear trigger para recalcular el total del pedido cuando se modifica un detalle
CREATE TRIGGER TR_DetallePedido_RecalcularTotal
ON GD1C2025.sincronizados.DetallePedido
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE p
    SET Pedido_Total = (
        SELECT ISNULL(SUM(DetallePedido_SubTotal), 0)
        FROM GD1C2025.sincronizados.DetallePedido dp
        WHERE dp.DetallePedido_Pedido = p.Pedido_Numero
    )
    FROM GD1C2025.sincronizados.Pedido p
    INNER JOIN (
        SELECT DISTINCT DetallePedido_Pedido FROM inserted
        UNION
        SELECT DISTINCT DetallePedido_Pedido FROM deleted
    ) AS pedidos ON pedidos.DetallePedido_Pedido = p.Pedido_Numero;
END;
GO

-- Crear trigger para recalcular el total de la factura cuando se modifica un detalle
CREATE TRIGGER TR_DetalleFactura_RecalcularTotal
ON GD1C2025.sincronizados.DetalleFactura
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE f
    SET Factura_Total = (
        SELECT ISNULL(SUM(DetalleFactura_Subtotal), 0)
        FROM GD1C2025.sincronizados.DetalleFactura df
        WHERE df.DetalleFactura_Factura = f.Factura_Numero
    )
    FROM GD1C2025.sincronizados.Factura f
    INNER JOIN (
        SELECT DISTINCT DetalleFactura_Factura FROM inserted
        UNION
        SELECT DISTINCT DetalleFactura_Factura FROM deleted
    ) AS facturas ON facturas.DetalleFactura_Factura = f.Factura_Numero;
END;
GO

-- Crear trigger para recalcular el total de la compra cuando se modifica un detalle
CREATE TRIGGER TR_DetalleCompra_RecalcularTotal
ON GD1C2025.sincronizados.DetalleCompra
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE c
    SET Compra_Total = (
        SELECT ISNULL(SUM(DetalleCompra_Subtotal), 0)
        FROM GD1C2025.sincronizados.DetalleCompra dc
        WHERE dc.DetalleCompra_Compra = c.Compra_Numero
    )
    FROM GD1C2025.sincronizados.Compra c
    INNER JOIN (
        SELECT DISTINCT DetalleCompra_Compra FROM inserted
        UNION
        SELECT DISTINCT DetalleCompra_Compra FROM deleted
    ) AS compras ON compras.DetalleCompra_Compra = c.Compra_Numero;
END;
GO

-- Crear trigger para recalcular el subtotal del detalle de pedido
CREATE TRIGGER TR_DetallePedido_RecalcularSubtotal
ON GD1C2025.sincronizados.DetallePedido
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE dp
    SET DetallePedido_SubTotal = dp.DetallePedido_Precio * dp.DetallePedido_Cantidad
    FROM GD1C2025.sincronizados.DetallePedido dp
    INNER JOIN inserted i ON dp.DetallePedido_Pedido = i.DetallePedido_Pedido 
        AND dp.DetallePedido_Sillon = i.DetallePedido_Sillon;
END;
GO

-- Crear trigger para recalcular el subtotal del detalle de factura
CREATE TRIGGER TR_DetalleFactura_RecalcularSubtotal
ON GD1C2025.sincronizados.DetalleFactura
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE df
    SET DetalleFactura_Subtotal = df.DetalleFactura_Precio * df.DetalleFactura_Cantidad
    FROM GD1C2025.sincronizados.DetalleFactura df
    INNER JOIN inserted i ON df.DetalleFactura_Factura = i.DetalleFactura_Factura 
        AND df.DetalleFactura_DetallePedido_Pedido = i.DetalleFactura_DetallePedido_Pedido
        AND df.DetalleFactura_DetallePedido_Sillon = i.DetalleFactura_DetallePedido_Sillon;
END;
GO

-- Crear trigger para recalcular el subtotal del detalle de compra
CREATE TRIGGER TR_DetalleCompra_RecalcularSubtotal
ON GD1C2025.sincronizados.DetalleCompra
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE dc
    SET DetalleCompra_Subtotal = dc.DetalleCompra_Precio * dc.DetalleCompra_Cantidad
    FROM GD1C2025.sincronizados.DetalleCompra dc
    INNER JOIN inserted i ON dc.DetalleCompra_Compra = i.DetalleCompra_Compra 
        AND dc.DetalleCompra_Material = i.DetalleCompra_Material;
END;
GO