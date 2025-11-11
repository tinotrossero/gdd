/*CREATE TABLE GD1C2025.sincronizados.BI_D_Ubicacion (
                                                       Ubicacion_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                       Ubicacion_ProvinciaId INT,
                                                       Ubicacion_Provincia NVARCHAR(255) NOT NULL,
                                                       Ubicacion_LocalidadId INT NOT NULL UNIQUE,
                                                       Ubicacion_Localidad NVARCHAR(255) NOT NULL
);
GO


CREATE TABLE GD1C2025.sincronizados.BI_D_Rango_Etario (
                                                          RangoEtario_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                          RangoEtario_Descripcion NVARCHAR(255)
);

GO


CREATE TABLE GD1C2025.sincronizados.BI_D_Sucursal(
                                                     Sucursal_Id BIGINT PRIMARY KEY,
                                                     Sucursal_Ubicacion INT FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_Id)
);
GO


CREATE TABLE GD1C2025.sincronizados.BI_D_Cliente(
                                                    Cliente_Id BIGINT PRIMARY KEY,
                                                    Cliente_Rango_Etario INT FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Rango_Etario(RangoEtario_Id),
                                                    Cliente_Ubicacion INT FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_Id)
);
GO
CREATE TABLE GD1C2025.sincronizados.BI_F_Envio(
                                                  Envio_Nro DECIMAL(18,0) PRIMARY KEY,
                                                  Envio_Fecha_Programada DATETIME2 (6),
                                                  Envio_Fecha DATETIME2 (6),
                                                  Envio_Total DECIMAL(18,2),
                                                  Envio_Cliente BIGINT FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id),
);
GO
CREATE TABLE GD1C2025.sincronizados.BI_D_EstadoPedido(
                                                         EstadoPedido_Id INT PRIMARY KEY,
                                                         EstadoPedido_Descripcion NVARCHAR(255) Not null unique CHECK (
                                                             EstadoPedido_Descripcion IN ('ENTREGADO', 'CANCELADO'))
);
GO
--CREATE TABLE GD1C2025.sincronizados.BI_D_Pedido(
--Pedido_Id INT PRIMARY KEY,
--PedidoFecha DATE,
--Pedido_Estado INT FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_EstadoPedido(EstadoPedido_Id)
--);
--GO

CREATE TABLE GD1C2025.sincronizados.BI_D_Tiempo (
                                                    Tiempo_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                    Tiempo_Mes INT,
                                                    Tiempo_Cuatrimestre INT,
                                                    Tiempo_Anio INT
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_ModeloSillon(
                                                         ModeloSillon_Id BIGINT PRIMARY KEY,
                                                         ModeloSillon_Descripcion NVARCHAR(255)
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_TurnosVentas(
                                                         TurnoVentas_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                         TurnoVentas_Descripcion VARCHAR(50)
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_TipoMaterial(
                                                         TipoMaterial_Id INT PRIMARY KEY,
                                                         TipoMaterial_Descripcion NVARCHAR(255) not null unique
);
GO

--CREATE TABLE GD1C2025.sincronizados.BI_D_Factura(
  --  Factura_Id INT PRIMARY KEY,
   -- Factura_Fecha SMALLDATETIME,
    --Factura_Total Decimal(12,2),
   -- Factura_Sucursal
--);
--GO

-- CREATE TABLE GD1C2025.sincronizados.BI_F_Compras(
--     Compras_Id INT IDENTITY(1,1) PRIMARY KEY,
--     Compra_Numero BIGINT,
--     Compra_SubTotal Decimal(12,2),
--     Compra_Fecha DATETIME2(6),
--     Compra_Tiempo BIGINT,
--     Compra_TipoMaterial  INT IDENTITY(1,1),
--     Compra_Sucursal,
--     FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
--     FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.sincronizados.BI_D_TipoMaterial(TipoMaterial_Id),
--     FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id)
-- );
-- GO

-- CREATE TABLE GD1C2025.sincronizados.BI_F_Ventas(
--     Ventas_Id INT IDENTITY(1,1) PRIMARY KEY,
--     Venta_Sucursal BIGINT,
--     Venta_Tiempo BIGINT,
--     Venta_ModeloSillon BIGINT,
--     Venta_ClienteId BIGINT,
--     Venta_Turno INT IDENTITY(1,1),
--     Venta_FacturaId BIGINT,
--     Venta_PedidoId DECIMAL(18,0),
--     Venta_EnvioId DECIMAL(18,0),
--     FOREIGN KEY (Venta_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id),
--     FOREIGN KEY (Venta_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Fecha_Id),
--     FOREIGN KEY (Venta_ModeloSillon) REFERENCES GD1C2025.sincronizados.BI_D_ModeloSillon(ModeloSillon_Id)
--     FOREIGN KEY (Venta_ClienteId) REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id),
--     FOREIGN KEY (Venta_Turno) REFERENCES GD1C2025.sincronizados.BI_D_VentaTurno(VentaTurno_Id),
--     FOREIGN KEY (Venta_Factura) REFERENCES GD1C2025.sincronizados.BI_D_Factura(Factura_Id)
--     FOREIGN KEY (Venta_PedidoId) REFERENCES GD1C2025.sincronizados.BI_D_Pedido(Pedido_Id),
--     FOREIGN KEY (Venta_EnvioId) REFERENCES GD1C2025.sincronizados.BI_D_Envio(Envio_Id)
-- );
-- GO

CREATE TABLE GD1C2025.sincronizados.BI_F_Ventas(
                                                   Ventas_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                   Venta_PedidoId DECIMAL(18,0),
                                                   Venta_EstadoPedidoId INT,
                                                   Pedido_Sucursal BIGINT,
                                                   Pedido_Fecha DATETIME2(6),
                                                   Pedido_TiempoId INT,
                                                   Pedido_ModeloSillonId BIGINT,
                                                   Pedido_ClienteId BIGINT,
                                                   Pedido_SubTotal DECIMAL(18,2) DEFAULT 0.0,
                                                   Pedido_TurnoId INT,
                                                   Venta_FacturaId BIGINT,
                                                   Factura_Fecha DATETIME2(6),
                                                   Factura_TiempoId INT,
                                                   Factura_SubTotal DECIMAL(18,2) DEFAULT 0.0,
                                                   FOREIGN KEY (Pedido_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id),
                                                   FOREIGN KEY (Pedido_TiempoId) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
                                                   FOREIGN KEY (Factura_TiempoId) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
                                                   FOREIGN KEY (Pedido_ModeloSillonId) REFERENCES GD1C2025.sincronizados.BI_D_ModeloSillon(ModeloSillon_Id),
                                                   FOREIGN KEY (Pedido_ClienteId) REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id),
                                                   FOREIGN KEY (Pedido_TurnoId) REFERENCES GD1C2025.sincronizados.BI_D_TurnosVentas(TurnoVentas_Id)

);
GO



CREATE TABLE GD1C2025.sincronizados.BI_F_Compras(
                                                    Compras_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                    Compra_Numero Decimal(18,0),
                                                    Compra_SubTotal Decimal(18,2),
                                                    Compra_Fecha DATETIME2(6),
                                                    Compra_Tiempo INT,
                                                    Compra_TipoMaterial INT ,
                                                    Compra_Material INT,
                                                    Compra_Sucursal BIGINT,
                                                    FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
                                                    FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.sincronizados.BI_D_TipoMaterial(TipoMaterial_Id),
                                                    FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id)
);
GO

--------------------INSERTS------------------------------



-- INSERT TABLA BI_D_TipoMaterial
INSERT INTO GD1C2025.sincronizados.BI_D_TipoMaterial (TipoMaterial_Id, TipoMaterial_Descripcion)
SELECT
    TipoMaterial_Id,
    TipoMaterial_Nombre
FROM GD1C2025.sincronizados.TipoMaterial



-- INSERT TABLA BI_D_ModeloSillon
    INSERT INTO GD1C2025.sincronizados.BI_D_ModeloSillon (ModeloSillon_Id, ModeloSillon_Descripcion)
SELECT
    SillonModelo_Codigo,
    SillonModelo_Descripcion
FROM GD1C2025.sincronizados.SillonModelo;


-- INSERT TABLA BI_D_TurnosVentas
INSERT INTO GD1C2025.sincronizados.BI_D_TurnosVentas (TurnoVentas_Descripcion)
VALUES ('8:00-14:00'), ('14:00-20:00')




-- INSERT TABLA BI_D_Rango_Etario
    INSERT INTO GD1C2025.sincronizados.BI_D_Rango_Etario (RangoEtario_Descripcion)
VALUES('<25'),('25-35'), ('35-50'), ('>50')



-- INSERT TABLA BI_D_Ubicacion

INSERT INTO GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_ProvinciaId, Ubicacion_Provincia, Ubicacion_LocalidadId, Ubicacion_Localidad)
SELECT DISTINCT p.Provincia_Id,p.Provincia_Nombre,l.Localidad_Id,l.Localidad_Nombre
from GD1C2025.sincronizados.Provincia p
         join GD1C2025.sincronizados.Localidad l on p.Provincia_Id=l.Localidad_Provincia;
GO


-- INSERT TABLA BI_D_Cliente
INSERT INTO GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id,Cliente_Rango_Etario,Cliente_Ubicacion)
SELECT c.Cliente_Dni,
--Ya sabemos el id de cada rango etario porque lo cargamos una única vez manualmente
       CASE
           WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) < 25 then 1
           WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 25 AND 34 then 2
           WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 35 AND 50 then 3
           ELSE 4
           END AS Cliente_Rango_Etario,
       (
           SELECT DISTINCT
--c.Cliente_Dni,
u.Ubicacion_Id
           --u.Ubicacion_Provincia,
--u.Ubicacion_Localidad
           FROM GD1C2025.sincronizados.Cliente c2
                    JOIN GD1C2025.sincronizados.Localidad l ON c.Cliente_Localidad = l.Localidad_Id
                    JOIN GD1C2025.sincronizados.Provincia p ON l.Localidad_Provincia = p.Provincia_Id
                    JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_ProvinciaId = p.Provincia_Id and u.Ubicacion_LocalidadId = l.Localidad_Id
       ) AS Ubicacion_Id
FROM GD1C2025.sincronizados.Cliente c;
GO


-- INSERT INTO BI_D_Sucursal
INSERT INTO GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id,Sucursal_Ubicacion)
SELECT s.Sucursal_NroSucursal, su.Ubicacion_Id
FROM sincronizados.Sucursal s
         JOIN sincronizados.Localidad l on l.Localidad_Id = s.Sucursal_Localidad
         JOIN sincronizados.BI_D_Ubicacion su on su.Ubicacion_LocalidadId = l.Localidad_Id;
GO




-- PROCEDURE INSERT TIEMPO (FEDE)
CREATE PROCEDURE sincronizados.InsertarTiempo
    AS
BEGIN
    DECLARE @min_mes INT = 1;
    DECLARE @max_mes INT = 12;
    DECLARE @min_anio INT = (SELECT MIN(YEAR(Factura_Fecha)) FROM sincronizados.Factura);
    DECLARE @max_anio INT = (SELECT MAX(YEAR(Factura_Fecha)) FROM sincronizados.Factura);
    DECLARE @anio INT = @min_anio;
    DECLARE @mes INT = @min_mes;

    WHILE @anio <= @max_anio
BEGIN
        SET @mes = @min_mes;
        WHILE @mes <= @max_mes
BEGIN
INSERT INTO GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Mes, Tiempo_Cuatrimestre, Tiempo_Anio)
VALUES (
           @mes,
           CASE
               WHEN @mes <= 3 THEN 1
               WHEN @mes <= 6 THEN 2
               WHEN @mes <= 9 THEN 3
               ELSE 4
               END,
           @anio
       );
SET @mes = @mes + 1;
END
        SET @anio = @anio + 1;
END
END;
GO

EXEC sincronizados.InsertarTiempo



-- INSERT INTO ESTADO PEDIDO
INSERT INTO sincronizados.BI_D_EstadoPedido(EstadoPedido_Id ,EstadoPedido_Descripcion)
SELECT
    Estado_Id, Estado_Descripcion
FROM sincronizados.PedidoEstado;
GO



INSERT INTO GD1C2025.sincronizados.BI_F_Compras(Compra_Numero, Compra_SubTotal, Compra_Fecha, Compra_Tiempo, Compra_TipoMaterial, Compra_Material ,Compra_Sucursal)
SELECT
    d.DetalleCompra_Compra,
    d.DetalleCompra_Subtotal,
    c.Compra_Fecha,
    tf.Tiempo_Id,
    t.TipoMaterial_Id,
    d.DetalleCompra_Material,
    c.Compra_Sucursal
from GD1C2025.sincronizados.Compra c
         join GD1C2025.sincronizados.BI_D_Tiempo tf on month(c.Compra_Fecha) = tf.Tiempo_Mes and year(c.Compra_fecha) = tf.Tiempo_Anio
    join GD1C2025.sincronizados.DetalleCompra d on d.DetalleCompra_Compra = c.Compra_Numero
    join GD1C2025.sincronizados.Material m on d.DetalleCompra_Material = m.Material_Id
    join GD1C2025.sincronizados.TipoMaterial t on m.Material_TipoMaterial = t.TipoMaterial_Id;
GO


*/




/*Versión Fede de compras*/

USE [GD1C2025];

CREATE TABLE GD1C2025.bi_sandbox.BI_D_Sucursal(
                                                     Sucursal_Id BIGINT PRIMARY KEY,
                                                     Sucursal_Mail NVARCHAR(255),
                                                     Sucursal_Direccion NVARCHAR(255),
                                                     Sucursal_Telefono NVARCHAR(255),
                                                     Sucursal_Ubicacion INT FOREIGN KEY REFERENCES GD1C2025.bi_sandbox.BI_D_Ubicacion(Ubicacion_Id)
);
GO

INSERT INTO GD1C2025.bi_sandbox.BI_D_Sucursal(Sucursal_Id,Sucursal_Mail,Sucursal_Direccion, Sucursal_Telefono,Sucursal_Ubicacion)
SELECT s.Sucursal_NroSucursal,s.Sucursal_Mail, s.Sucursal_Direccion, s.Sucursal_Telefono, su.Ubicacion_Id
FROM sincronizados.Sucursal s
         JOIN sincronizados.Localidad l on l.Localidad_Id = s.Sucursal_Localidad
         JOIN bi_sandbox.BI_D_Ubicacion su on su.Ubicacion_LocalidadId = l.Localidad_Id;
GO


CREATE TABLE GD1C2025.bi_sandbox.BI_D_TipoMaterial(
                                                         TipoMaterial_Id INT PRIMARY KEY,
                                                         TipoMaterial_Descripcion NVARCHAR(255) not null unique
);
GO


INSERT INTO GD1C2025.bi_sandbox.BI_D_TipoMaterial (TipoMaterial_Id, TipoMaterial_Descripcion)
SELECT
    TipoMaterial_Id,
    TipoMaterial_Nombre
FROM GD1C2025.sincronizados.TipoMaterial

CREATE TABLE GD1C2025.bi_sandbox.BI_F_Compras(
                                                    Compras_Id INT IDENTITY(1,1) PRIMARY KEY,
                                                    Compra_Numero Decimal(18,0),
                                                    Compra_Total Decimal(18,2),
                                                    Compra_SubTotal Decimal(18,2),
                                                    Compra_Fecha DATETIME2(6),
                                                    Compra_Tiempo INT,
                                                    Compra_TipoMaterial INT ,
                                                    Compra_Material INT,
                                                    Compra_Cantidad INT,
                                                    Compra_Sucursal BIGINT,
                                                    FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.bi_sandbox.BI_D_Tiempo(Tiempo_Id),
                                                    FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.bi_sandbox.BI_D_TipoMaterial(TipoMaterial_Id),
                                                    FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.bi_sandbox.BI_D_Sucursal(Sucursal_Id)
);
GO


INSERT INTO GD1C2025.bi_sandbox.BI_F_Compras(Compra_Numero,Compra_Total, Compra_SubTotal, Compra_Fecha, Compra_Tiempo, Compra_TipoMaterial, Compra_Material, Compra_Cantidad ,Compra_Sucursal)
SELECT
    d.DetalleCompra_Compra,
    c.Compra_Total,
    d.DetalleCompra_Subtotal,
    c.Compra_Fecha,
    tf.Tiempo_Id,
    t.TipoMaterial_Id,
    d.DetalleCompra_Material,
    d.DetalleCompra_Cantidad,
    c.Compra_Sucursal
from GD1C2025.sincronizados.Compra c
         join GD1C2025.bi_sandbox.BI_D_Tiempo tf on month(c.Compra_Fecha) = tf.Tiempo_Mes and year(c.Compra_fecha) = tf.Tiempo_Anio
    join GD1C2025.sincronizados.DetalleCompra d on d.DetalleCompra_Compra = c.Compra_Numero
    join GD1C2025.sincronizados.Material m on d.DetalleCompra_Material = m.Material_Id
    -- Como sabemos que la tabla BI_D_TipoMaterial es siempre igual a la del modelo relacional
    -- traemos el ID directo de la tabla.
    join GD1C2025.sincronizados.TipoMaterial t on m.Material_TipoMaterial = t.TipoMaterial_Id;
GO


--7-
CREATE VIEW bi_sandbox.BI_V_PROM_COMPRAS as
select
    round(avg(c.Compra_SubTotal),2) as 'Importe Promedio Compras',
    t.Tiempo_mes,
    t.Tiempo_Anio
from
    GD1C2025.bi_sandbox.BI_F_Compras c
join
    GD1C2025.bi_sandbox.BI_D_Tiempo t on t.Tiempo_Id = c.Compra_Tiempo
group by
    t.Tiempo_mes,
    t.Tiempo_Anio
    ;
    GO
    
    
--8-
CREATE VIEW bi_sandbox.BI_V_COMP_POR_TIPO_MAT as
    select
        sum(c.Compra_SubTotal) as 'Importe Total',
        s.Sucursal_Id,
        t.Tiempo_Cuatrimestre,
        tm.TipoMaterial_Descripcion
    from
        GD1C2025.bi_sandbox.BI_F_Compras c
    join
        GD1C2025.bi_sandbox.BI_D_Tiempo t  on c.Compra_Tiempo = t.Tiempo_Id
    join
        GD1C2025.bi_sandbox.BI_D_Sucursal s on c.Compra_Sucursal = s.Sucursal_Id
    join
    	GD1C2025.bi_sandbox.BI_D_TipoMaterial tm on c.Compra_TipoMaterial = tm.TipoMaterial_Id
    group by
        s.Sucursal_Id, t.Tiempo_Cuatrimestre, tm.TipoMaterial_Descripcion;
GO
