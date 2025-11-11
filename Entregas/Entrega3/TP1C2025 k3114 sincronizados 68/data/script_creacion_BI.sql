USE [GD1C2025];
GO

/* Creamos las Tablas dimensionales*/

CREATE TABLE GD1C2025.sincronizados.BI_D_Ubicacion (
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

CREATE TABLE GD1C2025.sincronizados.BI_D_EstadoPedido(
EstadoPedido_Id INT PRIMARY KEY,
EstadoPedido_Descripcion NVARCHAR(255) Not null unique CHECK (
 EstadoPedido_Descripcion IN ('ENTREGADO', 'CANCELADO'))
);
GO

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

-- Tras crear las tablas hacemos los inserts para cada una respecto del modelo transaccional

INSERT INTO GD1C2025.sincronizados.BI_D_TipoMaterial (TipoMaterial_Id, TipoMaterial_Descripcion)
SELECT
    TipoMaterial_Id,
    TipoMaterial_Nombre
FROM GD1C2025.sincronizados.TipoMaterial



INSERT INTO GD1C2025.sincronizados.BI_D_ModeloSillon (ModeloSillon_Id, ModeloSillon_Descripcion)
SELECT
    SillonModelo_Codigo,
    SillonModelo_Descripcion
FROM GD1C2025.sincronizados.SillonModelo;


INSERT INTO GD1C2025.sincronizados.BI_D_TurnosVentas (TurnoVentas_Descripcion)
VALUES ('8:00-14:00'), ('14:00-20:00')

INSERT INTO GD1C2025.sincronizados.BI_D_Rango_Etario (RangoEtario_Descripcion)
    VALUES('<25'),('25-35'), ('35-50'), ('>50')

INSERT INTO GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_ProvinciaId, Ubicacion_Provincia, Ubicacion_LocalidadId, Ubicacion_Localidad)
SELECT DISTINCT p.Provincia_Id,p.Provincia_Nombre,l.Localidad_Id,l.Localidad_Nombre
    from GD1C2025.sincronizados.Provincia p 
    join GD1C2025.sincronizados.Localidad l on p.Provincia_Id=l.Localidad_Provincia;
GO

INSERT INTO GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id,Cliente_Rango_Etario,Cliente_Ubicacion)
SELECT c.Cliente_Dni,
CASE 
WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) < 25 then 1
WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 25 AND 34 then 2
WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 35 AND 50 then 3
ELSE 4
END AS Cliente_Rango_Etario,
    (SELECT DISTINCT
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


INSERT INTO GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id,Sucursal_Ubicacion)
SELECT s.Sucursal_NroSucursal, su.Ubicacion_Id
FROM GD1C2025.sincronizados.Sucursal s
JOIN GD1C2025.sincronizados.Localidad l on l.Localidad_Id = s.Sucursal_Localidad
JOIN GD1C2025.sincronizados.BI_D_Ubicacion su on su.Ubicacion_LocalidadId = l.Localidad_Id;
GO



-- Para el caso de tiempo creamos un procedure que nos generará todas las combinaciones posibles de año, mes y cuatrimeste en base a la ventana de fechas registrada
CREATE PROCEDURE  sincronizados.InsertarTiempo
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
                    WHEN @mes <= 4 THEN 1
                    WHEN @mes <= 8 THEN 2
                    ELSE 3
                END,
                @anio
            );
            SET @mes = @mes + 1;
        END
        SET @anio = @anio + 1;
    END
END;
GO
-- Ejecutamos el procedure creado
EXEC sincronizados.InsertarTiempo

--Continuamos con el resto de inserts
INSERT INTO GD1C2025.sincronizados.BI_D_EstadoPedido(EstadoPedido_Id ,EstadoPedido_Descripcion)
SELECT 
    Estado_Id, Estado_Descripcion
FROM GD1C2025.sincronizados.PedidoEstado;
GO




/*Creamos las Tablas de hechos*/

CREATE TABLE GD1C2025.sincronizados.BI_F_Ventas(
    Ventas_Id              INT IDENTITY(1,1) PRIMARY KEY,
    Venta_PedidoId         DECIMAL(18, 0),
    Venta_EstadoPedidoId INT,
    Venta_SucursalId        BIGINT,
    Venta_ClienteId       BIGINT,
    Venta_FacturaId        BIGINT,
    Venta_ModeloSillonId   BIGINT,
    Venta_TurnoId       INT,
    Pedido_Fecha           DATETIME2(6),
    Pedido_TiempoId          INT,
    Pedido_SubTotal        DECIMAL(18, 2) DEFAULT 0.0,
    Factura_Fecha          DATETIME2(6),
    Factura_TiempoId         INT,
    Factura_SubTotal       DECIMAL(18, 2) DEFAULT 0.0,
    FOREIGN KEY (Venta_SucursalId) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal (Sucursal_Id),
    FOREIGN KEY (Pedido_TiempoId) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
    FOREIGN KEY (Factura_TiempoId) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
    FOREIGN KEY (Venta_ModeloSillonId) REFERENCES GD1C2025.sincronizados.BI_D_ModeloSillon (ModeloSillon_Id),
    FOREIGN KEY (Venta_ClienteId) REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id),
    FOREIGN KEY (Venta_TurnoId) REFERENCES GD1C2025.sincronizados.BI_D_TurnosVentas (TurnoVentas_Id),
    FOREIGN KEY (Venta_EstadoPedidoId) REFERENCES GD1C2025.sincronizados.BI_D_EstadoPedido(EstadoPedido_Id)
);
GO


CREATE TABLE GD1C2025.sincronizados.BI_F_Compras(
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
FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.sincronizados.BI_D_TipoMaterial(TipoMaterial_Id),
FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id)
);
GO


CREATE TABLE GD1C2025.sincronizados.BI_F_Envios(
Envio_Id INT IDENTITY(1,1) PRIMARY KEY,
Envio_Numero DECIMAL(18,0),
Envio_Fecha DATETIME2(6),
Envio_TiempoEntrega INT,
Envio_FechaProgramada DATETIME2(6),
Envio_TiempoProgramado INT,
Envio_ImporteTraslado DECIMAL(18,2),
Envio_ImporteSubida DECIMAL(18,2),
Envio_Total DECIMAL(18,2),
Envio_Cliente BIGINT,
FOREIGN KEY (Envio_TiempoEntrega) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
FOREIGN KEY (Envio_TiempoProgramado) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
FOREIGN KEY (Envio_Cliente) REFERENCES GD1C2025.sincronizados.BI_D_Cliente (Cliente_Id),
);
GO


--Generamos los inserts para las tablas de hechos a partir de los datos del modelo transaccional

INSERT INTO GD1C2025.sincronizados.BI_F_Ventas(Venta_PedidoId,Venta_EstadoPedidoId ,Venta_SucursalId, Venta_ClienteId, Venta_FacturaId, Venta_ModeloSillonId,
                                                Venta_TurnoId, Pedido_Fecha, Pedido_TiempoId, Pedido_SubTotal,Factura_Fecha,
                                                Factura_TiempoId, Factura_SubTotal)
select
    p.Pedido_Numero,p.Pedido_Estado, s.Sucursal_NroSucursal, f.Factura_Cliente, f.Factura_Numero, 
    sill.Sillon_ModeloSillon,
    (Select Case 
    when CAST(f2.Factura_fecha AS TIME) between '08:00' and '14:00' then 1
    when CAST(f2.Factura_fecha AS TIME) between '14:00' and '20:00' then 2
    else null
    end
    from GD1C2025.sincronizados.factura f2
    where f2.Factura_Numero = f.Factura_Numero
    ) as TurnoVenta, p.Pedido_Fecha,
    (SELECT t.Tiempo_Id
    FROM GD1C2025.sincronizados.BI_D_Tiempo t
    JOIN GD1C2025.sincronizados.Pedido p1 on MONTH(CAST(p1.Pedido_fecha AS DATE))= t.Tiempo_Mes
    and YEAR(CAST(p1.Pedido_fecha AS DATE))= t.Tiempo_Anio
    where p1.Pedido_Numero = p.Pedido_Numero
    ) as PedidoTiempo, 
    dp.DetallePedido_SubTotal,
    f.Factura_Fecha,
   (SELECT  t.Tiempo_Id
    FROM GD1C2025.sincronizados.BI_D_Tiempo t
    JOIN GD1C2025.sincronizados.Factura f1 on MONTH(CAST(f1.Factura_Fecha AS DATE))= t.Tiempo_Mes
    and YEAR(CAST(f1.Factura_Fecha AS DATE))= t.Tiempo_Anio
    where f1.Factura_Numero = f.Factura_Numero
    )as FacturaTiempo, df.DetalleFactura_SubTotal
from
    GD1C2025.sincronizados.Factura f
FULL OUTER join
    GD1C2025.sincronizados.Cliente c on c.Cliente_Dni = f.Factura_Cliente
FULL OUTER join
    GD1C2025.sincronizados.Pedido p on c.Cliente_Dni = p.Pedido_Cliente
FULL OUTER join
    GD1C2025.sincronizados.DetallePedido dp on dp.DetallePedido_Pedido = p.Pedido_Numero
FULL OUTER join
    GD1C2025.sincronizados.Sucursal s on s.Sucursal_NroSucursal = p.Pedido_Sucursal
FULL OUTER join 
    GD1C2025.sincronizados.Sillon sill on sill.Sillon_Codigo = dp.DetallePedido_Sillon
FULL OUTER join 
    GD1C2025.sincronizados.DetalleFactura df on df.DetalleFactura_Factura = f.Factura_Numero
group by
    p.Pedido_Numero, s.Sucursal_NroSucursal, f.Factura_Cliente, f.Factura_Numero, 
    p.Pedido_Fecha,f.Factura_Fecha,p.Pedido_Estado,
    dp.DetallePedido_SubTotal, df.DetalleFactura_SubTotal,sill.Sillon_ModeloSillon


INSERT INTO GD1C2025.sincronizados.BI_F_Compras(Compra_Numero,Compra_Total, Compra_SubTotal, Compra_Fecha, Compra_Tiempo, Compra_TipoMaterial, Compra_Material, Compra_Cantidad ,Compra_Sucursal)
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
         join GD1C2025.sincronizados.BI_D_Tiempo tf on month(c.Compra_Fecha) = tf.Tiempo_Mes and year(c.Compra_fecha) = tf.Tiempo_Anio
    join GD1C2025.sincronizados.DetalleCompra d on d.DetalleCompra_Compra = c.Compra_Numero
    join GD1C2025.sincronizados.Material m on d.DetalleCompra_Material = m.Material_Id
    join GD1C2025.sincronizados.TipoMaterial t on m.Material_TipoMaterial = t.TipoMaterial_Id;
GO



INSERT INTO GD1C2025.sincronizados.BI_F_Envios (
Envio_Numero,
Envio_Fecha,
Envio_TiempoEntrega,
Envio_FechaProgramada,
Envio_TiempoProgramado,
Envio_ImporteTraslado,
Envio_ImporteSubida,
Envio_Total,
Envio_Cliente
) 
SELECT
e.Envio_Numero,
e.Envio_Fecha,
(SELECT t.Tiempo_Id FROM sincronizados.BI_D_Tiempo t WHERE YEAR(e.Envio_Fecha)=t.Tiempo_Anio and MONTH(e.Envio_Fecha)=t.Tiempo_Mes)
AS TiempoEntrega,
e.Envio_FechaProgramada,
(SELECT t.Tiempo_Id FROM sincronizados.BI_D_Tiempo t WHERE YEAR(e.Envio_FechaProgramada)=t.Tiempo_Anio and MONTH(e.Envio_FechaProgramada)=t.Tiempo_Mes) 
AS TiempoProgramado,
e.Envio_ImporteTraslado,
e.Envio_ImporteSubida,
e.Envio_Total,
(SELECT DISTINCT c.Cliente_Id FROM sincronizados.BI_D_Cliente c JOIN sincronizados.Factura f ON c.Cliente_Id = f.Factura_Cliente and e.Envio_Factura=f.Factura_Numero)
AS Cliente_Id
FROM GD1C2025.sincronizados.Envio e;
GO





/*Creamos las Vistas*/
--1-
CREATE OR ALTER VIEW sincronizados.BI_V_GANANCIAS AS
SELECT
t.Tiempo_Id,
t.Tiempo_Anio,
t.Tiempo_Mes,
s.Sucursal_Id,
--Hacemos la diferencia entre las facturas registradas en las ventas y la subquery que trae las compras respecto de los filtros del group by.
ISNULL(SUM(v.Factura_SubTotal),0) -
(
SELECT ISNULL(SUM(c.Compra_SubTotal) ,0)
FROM sincronizados.BI_F_Compras c
--En el WHERE filtramos por los registros involucrados en la query principal
WHERE t.Tiempo_Id = c.Compra_Tiempo AND
s.Sucursal_Id = c.Compra_Sucursal
) as 'Ganancias'
FROM sincronizados.BI_F_Ventas v
JOIN sincronizados.BI_D_Tiempo t ON v.Factura_TiempoId= t.Tiempo_Id 
JOIN sincronizados.BI_D_Sucursal s ON v.Venta_SucursalId = s.Sucursal_Id
GROUP BY 
t.Tiempo_Id,
t.Tiempo_Anio,
t.Tiempo_Mes,
s.Sucursal_Id
;
GO


--2- 
CREATE OR ALTER VIEW sincronizados.BI_V_FACTURA_PROMEDIO_MENSUAL AS
SELECT
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id,
u.Ubicacion_Provincia,
-- Sacamos el promedio de todas las transacciones registradas en la agrupación de tiempo, sucursal y ubicación correspondiente
-- La suma de todos los subtotales es lo mismo que hacer la suma de todas los totales de cada factura regsitrada.
AVG(v.Factura_SubTotal) as 'Promedio factura'
FROM GD1C2025.sincronizados.BI_F_Ventas v 
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Factura_TiempoId
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id = v.Venta_SucursalId
JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON s.Sucursal_Ubicacion = u.Ubicacion_Id
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id,
u.Ubicacion_Provincia;
GO


--3--
CREATE OR ALTER VIEW sincronizados.BI_V_REND_MODELO AS
WITH VentasPorLocalidad AS (
    SELECT 
        COUNT(distinct v.Venta_FacturaId) AS VolumenVentas,
		ModeloSillon_Descripcion,
        t.Tiempo_Cuatrimestre,
        t.Tiempo_Anio,
        u.Ubicacion_Localidad,
        r.RangoEtario_Descripcion,
        s.Sucursal_Id,
        -- Ranking por rango etario y sucursal
        ROW_NUMBER() OVER (
            PARTITION BY r.RangoEtario_Descripcion, s.Sucursal_Id 
            ORDER BY COUNT(v.Factura_SubTotal) DESC
        ) AS rn
    FROM 
        GD1C2025.sincronizados.BI_F_Ventas v
    JOIN 
        GD1C2025.sincronizados.BI_D_Cliente c ON c.Cliente_Id = v.Venta_ClienteId
    JOIN 
        GD1C2025.sincronizados.BI_D_Rango_Etario r ON c.Cliente_Rango_Etario = r.RangoEtario_Id
    JOIN 
        GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Factura_TiempoId
    JOIN 
        GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id = v.Venta_SucursalId
    JOIN 
        GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_Id = s.Sucursal_Ubicacion
	JOIN
		GD1C2025.sincronizados.BI_D_ModeloSillon ms ON v.Venta_ModeloSillonId = ms.ModeloSillon_Id

    GROUP BY 
		ms.ModeloSillon_Descripcion,
        t.Tiempo_Anio, 
        t.Tiempo_Cuatrimestre, 
        u.Ubicacion_Localidad,
        r.RangoEtario_Descripcion,
        s.Sucursal_Id
)
SELECT 
	ModeloSillon_Descripcion,
	VolumenVentas,
    Ubicacion_Localidad,
    Tiempo_Cuatrimestre,
    Tiempo_Anio,
    RangoEtario_Descripcion
FROM 
    VentasPorLocalidad
WHERE 
    rn <= 3
	;
GO


--4- 
CREATE OR ALTER VIEW sincronizados.BI_V_VOL_PEDIDOS AS
    select
        tv.TurnoVentas_Descripcion,
        s.Sucursal_Id,
        t.Tiempo_Anio,
        t.Tiempo_Mes,
        -- Contamos los distintos pedidos existentes
        count(distinct v.Venta_PedidoId) as VolumenPedidos
    from
        GD1C2025.sincronizados.BI_F_Ventas v
    join
        GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = v.Factura_TiempoId
    join
        GD1C2025.sincronizados.BI_D_Sucursal s on s.Sucursal_Id = v.Venta_SucursalId
    join
        GD1C2025.sincronizados.BI_D_TurnosVentas tv on tv.TurnoVentas_Id = v.Venta_TurnoId
    group by
        t.Tiempo_Anio, t.Tiempo_Mes, s.Sucursal_Id, tv.TurnoVentas_Descripcion;
    GO


--5- LISTO
CREATE OR ALTER VIEW sincronizados.BI_V_CONV_PEDIDOS AS
    select
        t.Tiempo_Cuatrimestre as 'Cuatrimestre',
        t.Tiempo_Anio as 'A�o',
        v.Venta_SucursalId as 'Sucursal',
        --Contamos los distintos pedidos existentes
		COUNT(distinct v.Venta_PedidoId) AS 'Total pedidos',
		--Hacemos las subqueries para obtener la población de los pedidos filtrada por estado y así sacar el promedio respecto del total
           (
		SELECT CAST(COUNT(distinct v2.Venta_PedidoId)AS decimal(18,2)) / CAST(COUNT(distinct v.Venta_PedidoId) AS decimal(18,2))*100.00
		FROM sincronizados.BI_F_Ventas v2
		JOIN sincronizados.BI_D_EstadoPedido ep1 ON v2.Venta_EstadoPedidoId = ep1.EstadoPedido_Id
		JOIN sincronizados.BI_D_Tiempo t2 ON t2.Tiempo_Id = v2.Pedido_TiempoId
		WHERE ep1.EstadoPedido_Descripcion='Entregado' AND 
		t2.Tiempo_Anio=t.Tiempo_Anio AND 
		t2.Tiempo_Cuatrimestre=t.Tiempo_Cuatrimestre AND
		v2.Venta_SucursalId = v.Venta_SucursalId
		)as 'PCJE Entregado',
        (
		SELECT CAST(COUNT(distinct v2.Venta_PedidoId)AS decimal(18,2)) / CAST(COUNT(distinct v.Venta_PedidoId) AS decimal(18,2))*100.00
		FROM sincronizados.BI_F_Ventas v2
		JOIN sincronizados.BI_D_EstadoPedido ep1 ON v2.Venta_EstadoPedidoId = ep1.EstadoPedido_Id
		JOIN sincronizados.BI_D_Tiempo t2 ON t2.Tiempo_Id = v2.Pedido_TiempoId
		WHERE ep1.EstadoPedido_Descripcion='Cancelado' AND 
		t2.Tiempo_Anio=t.Tiempo_Anio AND 
		t2.Tiempo_Cuatrimestre=t.Tiempo_Cuatrimestre AND
		v2.Venta_SucursalId = v.Venta_SucursalId
		)as 'PCJE Cancelado'
    from
        GD1C2025.sincronizados.BI_F_Ventas v
    join
        GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = v.Pedido_TiempoId 
    join
        GD1C2025.sincronizados.BI_D_Sucursal s on s.Sucursal_Id = v.Venta_SucursalId
    group by
       t.Tiempo_Cuatrimestre, v.Venta_SucursalId, t.Tiempo_Anio;
    GO


--6- 
CREATE OR ALTER VIEW sincronizados.BI_V_TIEMPO_PROMEDIO_FABRICACION AS
SELECT
--Hacemos el promedio de la diferencia de fechas
AVG(DATEDIFF(DAY,v.Pedido_Fecha,v.Factura_Fecha)) as 'Dias de fabricacion promedio',
--El tiempo que tomamos fue el que se calcula en base a la fecha de entrega.
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id
FROM GD1C2025.sincronizados.BI_F_Ventas v
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Factura_TiempoId
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id= v.Venta_SucursalId
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id;
GO

--7-
CREATE VIEW sincronizados.BI_V_PROM_COMPRAS as
select
    round(avg(c.Compra_SubTotal),2) as 'Importe Promedio Compras',
    t.Tiempo_mes,
    t.Tiempo_Anio
from
    GD1C2025.sincronizados.BI_F_Compras c
join
    GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = c.Compra_Tiempo
group by
    t.Tiempo_mes,
    t.Tiempo_Anio
    ;
    GO

--8-
CREATE VIEW sincronizados.BI_V_COMP_POR_TIPO_MAT as
    select
    --Hacemos la suma de todas las transacciones registradas en el período
        sum(c.Compra_SubTotal) as 'Importe Total',
        s.Sucursal_Id,
        t.Tiempo_Cuatrimestre,
        tm.TipoMaterial_Descripcion
    from
        GD1C2025.sincronizados.BI_F_Compras c
    join
        GD1C2025.sincronizados.BI_D_Tiempo t  on c.Compra_Tiempo = t.Tiempo_Id
    join
        GD1C2025.sincronizados.BI_D_Sucursal s on c.Compra_Sucursal = s.Sucursal_Id
    join
    	GD1C2025.sincronizados.BI_D_TipoMaterial tm on c.Compra_TipoMaterial = tm.TipoMaterial_Id
    group by
        s.Sucursal_Id, t.Tiempo_Cuatrimestre, tm.TipoMaterial_Descripcion;
GO

--9-
CREATE VIEW sincronizados.BI_V_PORCENTAJE_CUMPLIMIENTO_ENVIO AS(
SELECT
--Sumamos los casos que cumplen con la fecha en tiempo
SUM(
CASE
	WHEN v.Envio_Fecha <= v.Envio_FechaProgramada
	THEN 1.0
	ELSE 0.0
END) / COUNT(v.Envio_Fecha) * 100.0 as porcentaje_cumplimiento_envio,
t.Tiempo_Mes,
t.Tiempo_Anio
FROM GD1C2025.sincronizados.BI_F_Envios v
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Envio_TiempoEntrega
GROUP BY
t.Tiempo_Mes,
t.Tiempo_Anio
);
GO


--10-
CREATE VIEW sincronizados.BI_V_LOCALIDADES_MAS_COSTOSAS AS
SELECT top 3
--Agregamos provincia a la vista para que el usuario pueda diferenciar
--ya que hay varias localidades de diferentes provincias con el mismo nombre (por ej. 9 de Julio)
u.Ubicacion_Provincia,
u.Ubicacion_Localidad,
AVG(v.Envio_Total) as 'Promedio de costo de envíos'
FROM GD1C2025.sincronizados.BI_F_Envios v
JOIN GD1C2025.sincronizados.BI_D_Cliente c ON c.Cliente_Id = v.Envio_Cliente
JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_Id = c.Cliente_Ubicacion
GROUP BY
u.Ubicacion_Provincia,
u.Ubicacion_Localidad
ORDER BY
AVG(v.Envio_Total) DESC;
GO
