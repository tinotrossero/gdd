USE [GD1C2025];
GO

/* Creamos las Tablas dimensionales*/

CREATE TABLE GD1C2025.sincronizados.BI_D_Ubicacion (
    Ubicacion_Id INT IDENTITY(1,1) PRIMARY KEY,
    Ubicacion_Provincia NVARCHAR(255) NOT NULL,
    Ubicacion_Localidad NVARCHAR(255) NOT NULL 
);
GO


INSERT INTO GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_Provincia,Ubicacion_Localidad)
SELECT DISTINCT p.Provincia_Nombre,l.Localidad_Nombre
    from GD1C2025.sincronizados.Localidad l
    join GD1C2025.sincronizados.Provincia p on p.Provincia_Id=l.Localidad_Provincia;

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
    Cliente_Dni BIGINT PRIMARY KEY,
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
FROM GD1C2025.sincronizados.TipoMaterial;




INSERT INTO GD1C2025.sincronizados.BI_D_ModeloSillon (ModeloSillon_Id, ModeloSillon_Descripcion)
SELECT
    SillonModelo_Codigo,
    SillonModelo_Descripcion
FROM GD1C2025.sincronizados.SillonModelo;


INSERT INTO GD1C2025.sincronizados.BI_D_TurnosVentas (TurnoVentas_Descripcion)
VALUES ('8:00-14:00'), ('14:00-20:00')

INSERT INTO GD1C2025.sincronizados.BI_D_Rango_Etario (RangoEtario_Descripcion)
    VALUES('<25'),('25-35'), ('35-50'), ('>50')


GO

INSERT INTO GD1C2025.sincronizados.BI_D_Cliente(Cliente_Dni,Cliente_Rango_Etario,Cliente_Ubicacion)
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
    JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_Provincia = p.Provincia_Nombre  and u.Ubicacion_Localidad = l.Localidad_Nombre 
    ) AS Ubicacion_Id
FROM GD1C2025.sincronizados.Cliente c;
GO


INSERT INTO GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id,Sucursal_Ubicacion)
SELECT s.Sucursal_NroSucursal, su.Ubicacion_Id
FROM GD1C2025.sincronizados.Sucursal s
JOIN GD1C2025.sincronizados.Localidad l on l.Localidad_Id = s.Sucursal_Localidad
JOIN GD1C2025.sincronizados.Provincia p ON p.Provincia_Id = l.Localidad_Provincia
JOIN GD1C2025.sincronizados.BI_D_Ubicacion su on su.Ubicacion_Localidad = l.Localidad_Nombre and su.Ubicacion_Provincia = p.Provincia_Nombre;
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
EXEC sincronizados.InsertarTiempo;
GO

--Continuamos con el resto de inserts
INSERT INTO GD1C2025.sincronizados.BI_D_EstadoPedido(EstadoPedido_Id ,EstadoPedido_Descripcion)
SELECT 
    Estado_Id, Estado_Descripcion
FROM GD1C2025.sincronizados.PedidoEstado;
GO




/*Creamos las Tablas de hechos*/



CREATE TABLE GD1C2025.sincronizados.BI_F_Compras(
Compra_Tiempo  INT NOT NULL,
Compra_TipoMaterial INT NOT NULL,
Compra_Sucursal BIGINT NOT NULL,
Compra_Monto DECIMAL(18, 2) DEFAULT 0.0,
Compra_Cantidad INT,
FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.sincronizados.BI_D_TipoMaterial(TipoMaterial_Id),
FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id)
);
GO

ALTER TABLE GD1C2025.sincronizados.BI_F_Compras ADD PRIMARY KEY (Compra_Tiempo,Compra_TipoMaterial,Compra_Sucursal);
GO

CREATE TABLE GD1C2025.sincronizados.BI_F_Ventas(
	Venta_Sucursal        BIGINT NOT NULL,
    Venta_Cliente       BIGINT NOT NULL,
    Venta_Tiempo          INT NOT NULL,
    Venta_ModeloSillon   BIGINT NOT NULL,
    Venta_Ubicacion INT NOT NULL,
    Venta_Factura_Cantidad INT,
    Venta_Factura_Monto    DECIMAL(18, 2) DEFAULT 0.0,
    Venta_Tiempo_Promedio DECIMAL(18, 2) DEFAULT 0.0,
    FOREIGN KEY (Venta_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal (Sucursal_Id),
    FOREIGN KEY (Venta_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
    FOREIGN KEY (Venta_ModeloSillon) REFERENCES GD1C2025.sincronizados.BI_D_ModeloSillon (ModeloSillon_Id),
    FOREIGN KEY (Venta_Cliente) REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Dni),
    FOREIGN KEY (Venta_Ubicacion) REFERENCES GD1C2025.sincronizados.BI_D_Ubicacion(Ubicacion_Id)
);
GO

ALTER TABLE GD1C2025.sincronizados.BI_F_Ventas ADD PRIMARY KEY (Venta_Sucursal,Venta_Tiempo,Venta_ModeloSillon,Venta_Cliente);
GO




CREATE TABLE GD1C2025.sincronizados.BI_F_Envios(
Envio_UbicacionDest INT NOT NULL,
Envio_Cliente BIGINT NOT NULL,
Envio_Tiempo INT NOT NULL,
Envio_Cantidad INT,
Envio_Cantidad_Cumplidos INT,
Envio_Total DECIMAL(18,2),
FOREIGN KEY (Envio_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
FOREIGN KEY (Envio_Cliente) REFERENCES GD1C2025.sincronizados.BI_D_Cliente (Cliente_Dni),
FOREIGN KEY (Envio_UbicacionDest) REFERENCES GD1C2025.sincronizados.BI_D_Ubicacion (Ubicacion_Id),
);
GO

ALTER TABLE GD1C2025.sincronizados.BI_F_Envios ADD PRIMARY KEY (Envio_UbicacionDest, Envio_Cliente, Envio_Tiempo);
GO


CREATE TABLE GD1C2025.sincronizados.BI_F_Pedidos(
Pedido_Turno INT NOT NULL FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_TurnosVentas (TurnoVentas_Id),
Pedido_Sucursal BIGINT NOT NULL FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Sucursal (Sucursal_Id),
Pedido_Tiempo INT NOT NULL FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_Tiempo (Tiempo_Id),
Pedido_EstadoPedido INT NOT NULL FOREIGN KEY REFERENCES GD1C2025.sincronizados.BI_D_EstadoPedido (EstadoPedido_Id),
Pedido_Cantidad INT,
);
GO
ALTER TABLE GD1C2025.sincronizados.BI_F_Pedidos ADD PRIMARY KEY (Pedido_Turno,Pedido_Sucursal,Pedido_Tiempo,Pedido_EstadoPedido);
GO

--Generamos los inserts para las tablas de hechos a partir de los datos del modelo transaccional
INSERT INTO GD1C2025.sincronizados.BI_F_Compras
(Compra_Tiempo,Compra_TipoMaterial,Compra_Sucursal,Compra_Monto,Compra_Cantidad)
select
tie.Tiempo_Id,
tm.TipoMaterial_Id,
suc.Sucursal_Id,
sum(dc.DetalleCompra_Subtotal),
sum(dc.DetalleCompra_Cantidad)
from GD1C2025.sincronizados.Compra c
JOIN GD1C2025.sincronizados.DetalleCompra dc on dc.DetalleCompra_Compra = c.Compra_Numero
JOIN GD1C2025.sincronizados.Material m on m.Material_Id = dc.DetalleCompra_Material
JOIN GD1C2025.sincronizados.BI_D_TipoMaterial tm on tm.TipoMaterial_Id = m.Material_TipoMaterial
JOIN GD1C2025.sincronizados.BI_D_Sucursal suc ON c.Compra_Sucursal = suc.Sucursal_Id
JOIN GD1C2025.sincronizados.BI_D_Tiempo tie ON YEAR(c.Compra_Fecha) = tie.Tiempo_Anio AND MONTH(c.Compra_Fecha) = tie.Tiempo_Mes
group by 
tie.Tiempo_Id,
tm.TipoMaterial_Id,
suc.Sucursal_Id
GO


INSERT INTO GD1C2025.sincronizados.BI_F_Envios
(Envio_UbicacionDest, Envio_Cliente, Envio_Tiempo, Envio_Cantidad, Envio_Cantidad_Cumplidos, Envio_Total)
SELECT 
ubi.Ubicacion_Id,
cli.Cliente_Dni,
tie.Tiempo_Id,
COUNT(e.Envio_Numero),
SUM(
CASE
	WHEN e.Envio_Fecha <= e.Envio_FechaProgramada
	THEN 1
	ELSE 0
END
),
SUM(e.Envio_Total)
FROM GD1C2025.sincronizados.Envio e 
JOIN GD1C2025.sincronizados.Factura f ON e.Envio_Factura = f.Factura_Numero
JOIN GD1C2025.sincronizados.BI_D_Cliente cli ON f.Factura_Cliente = cli.Cliente_Dni
JOIN GD1C2025.sincronizados.BI_D_Ubicacion ubi ON cli.Cliente_Ubicacion = ubi.Ubicacion_Id
JOIN GD1C2025.sincronizados.BI_D_Tiempo tie ON YEAR(e.Envio_Fecha) = tie.Tiempo_Anio AND MONTH(e.Envio_Fecha) = tie.Tiempo_Mes
GROUP BY ubi.Ubicacion_Id,
cli.Cliente_Dni,
tie.Tiempo_Id
;
GO

INSERT INTO GD1C2025.sincronizados.BI_F_Ventas
(Venta_Sucursal, Venta_Cliente, Venta_Tiempo, Venta_ModeloSillon,Venta_Ubicacion, Venta_Factura_Cantidad, Venta_Factura_Monto, Venta_Tiempo_Promedio)
SELECT
suc.Sucursal_Id,
cli.Cliente_Dni,
tie.Tiempo_Id,
sim.ModeloSillon_Id,
ubi.Ubicacion_Id,
SUM(df.DetalleFactura_Cantidad),
SUM(df.DetalleFactura_Subtotal),
AVG(DATEDIFF(DAY,p.Pedido_Fecha, f.Factura_Fecha))
FROM GD1C2025.sincronizados.Factura f
LEFT JOIN GD1C2025.sincronizados.DetalleFactura df ON f.Factura_Numero = df.DetalleFactura_Factura 
LEFT JOIN GD1C2025.sincronizados.DetallePedido dp ON df.DetalleFactura_DetallePedido_Pedido = dp.DetallePedido_Pedido AND
df.DetalleFactura_DetallePedido_Sillon = dp.DetallePedido_Sillon
LEFT JOIN GD1C2025.sincronizados.Pedido p ON dp.DetallePedido_Pedido = p.Pedido_Numero
LEFT JOIN GD1C2025.sincronizados.Sillon s ON dp.DetallePedido_Sillon  = s.Sillon_Codigo
LEFT JOIN GD1C2025.sincronizados.BI_D_Tiempo tie ON YEAR(f.Factura_Fecha) = tie.Tiempo_Anio AND MONTH(f.Factura_Fecha) = tie.Tiempo_Mes
LEFT JOIN GD1C2025.sincronizados.BI_D_ModeloSillon sim ON s.Sillon_ModeloSillon  = sim.ModeloSillon_Id 
LEFT JOIN GD1C2025.sincronizados.BI_D_Sucursal suc ON f.Factura_Sucursal = suc.Sucursal_Id
LEFT JOIN GD1C2025.sincronizados.BI_D_Cliente cli ON f.Factura_Cliente = cli.Cliente_Dni
LEFT JOIN GD1C2025.sincronizados.BI_D_Ubicacion ubi ON suc.Sucursal_Ubicacion = ubi.Ubicacion_Id
GROUP BY 
suc.Sucursal_Id,
cli.Cliente_Dni,
tie.Tiempo_Id,
sim.ModeloSillon_Id,
ubi.Ubicacion_Id;
GO



INSERT INTO GD1C2025.sincronizados.BI_F_Pedidos(Pedido_Turno,Pedido_Sucursal,Pedido_Tiempo,Pedido_EstadoPedido,Pedido_Cantidad)
SELECT tur.TurnoVentas_Id,
        suc.Sucursal_Id,
        tf.Tiempo_Id,
        est.EstadoPedido_Id,
        COUNT(DISTINCT ped.Pedido_Numero)
FROM GD1C2025.sincronizados.Pedido ped
JOIN GD1C2025.sincronizados.BI_D_Tiempo tf on month(ped.Pedido_Fecha) = tf.Tiempo_Mes and year(ped.Pedido_Fecha) = tf.Tiempo_Anio
JOIN GD1C2025.sincronizados.BI_D_Sucursal suc on ped.Pedido_Sucursal = suc.Sucursal_Id
JOIN GD1C2025.sincronizados.BI_D_EstadoPedido est on est.EstadoPedido_Id = ped.Pedido_Estado
JOIN GD1C2025.sincronizados.BI_D_TurnosVentas tur on tur.TurnoVentas_Id = (Case 
                                                                            when CAST(ped.Pedido_Fecha AS TIME) between '08:00' and '14:00' then 1
                                                                            when CAST(ped.Pedido_Fecha AS TIME) between '14:00' and '20:00' then 2
                                                                            else 0 
                                                                            end) 
GROUP BY tur.TurnoVentas_Id,
    suc.Sucursal_Id,
    tf.Tiempo_Id,
    est.EstadoPedido_Id;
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
ISNULL(SUM(v.Venta_Factura_Monto),0) -
(
SELECT ISNULL(SUM(c.Compra_Monto) ,0)
FROM sincronizados.BI_F_Compras c
--En el WHERE filtramos por los registros involucrados en la query principal
WHERE t.Tiempo_Id = c.Compra_Tiempo AND
s.Sucursal_Id = c.Compra_Sucursal
) as 'Ganancias'
FROM sincronizados.BI_F_Ventas v
JOIN sincronizados.BI_D_Tiempo t ON v.Venta_Tiempo= t.Tiempo_Id 
JOIN sincronizados.BI_D_Sucursal s ON v.Venta_Sucursal = s.Sucursal_Id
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
-- Sacamos el promedio por cada registro en particular mediante la división, y luego aplicamos AVG() para hacer el promedio del
-- conjunto de registros que se agrupan
AVG(v.Venta_Factura_Monto / v.Venta_Factura_Cantidad ) as 'Promedio factura'
FROM GD1C2025.sincronizados.BI_F_Ventas v 
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Venta_Tiempo
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id = v.Venta_Sucursal
JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON v.Venta_Ubicacion = u.Ubicacion_Id
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id,
u.Ubicacion_Provincia;
GO


--3--

CREATE OR ALTER VIEW sincronizados.BI_V_REND_MODELO AS
WITH VentasAgrupadas AS (
    SELECT
        v.Venta_ModeloSillon,
        t.Tiempo_Anio,
        t.Tiempo_Cuatrimestre,
        u.Ubicacion_Localidad,
        re.RangoEtario_Descripcion,
        SUM(v.Venta_Factura_Cantidad) AS CantidadVentas
    FROM GD1C2025.sincronizados.BI_F_Ventas v
    JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON v.Venta_Tiempo = t.Tiempo_Id
    JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON v.Venta_Ubicacion = u.Ubicacion_Id
    JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON v.Venta_Sucursal = s.Sucursal_Id
    JOIN GD1C2025.sincronizados.BI_D_Cliente c ON v.Venta_Cliente = c.Cliente_Dni
    JOIN GD1C2025.sincronizados.BI_D_Rango_Etario re ON c.Cliente_Rango_Etario = re.RangoEtario_Id
    GROUP BY
        v.Venta_ModeloSillon,
        t.Tiempo_Anio,
        t.Tiempo_Cuatrimestre,
        u.Ubicacion_Localidad,
        re.RangoEtario_Descripcion
),
VentasConRanking AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (
            PARTITION BY 
                Tiempo_Anio,
                Tiempo_Cuatrimestre,
                Ubicacion_Localidad,
                RangoEtario_Descripcion
            ORDER BY CantidadVentas DESC
        ) AS rn
    FROM VentasAgrupadas
)
SELECT
    Venta_ModeloSillon as 'ModeloSillon',
    Tiempo_Anio,
    Tiempo_Cuatrimestre,
    Ubicacion_Localidad,
    RangoEtario_Descripcion,
    CantidadVentas
FROM VentasConRanking
WHERE rn <= 3;
GO


--4- 
-- Cantidad de pedidos registrados por turno, por sucursal, segun mes de cada año

CREATE OR ALTER VIEW sincronizados.BI_V_VOL_PEDIDOS AS
    select
        tv.TurnoVentas_Descripcion,
        ped.Pedido_Sucursal,
        t.Tiempo_Anio,
        t.Tiempo_Mes,
        SUM(ped.Pedido_Cantidad) as Cantidad
    from
        GD1C2025.sincronizados.BI_F_Pedidos ped
    join
        GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = ped.Pedido_Tiempo
    join
        GD1C2025.sincronizados.BI_D_TurnosVentas tv on tv.TurnoVentas_Id = ped.Pedido_Turno
    group by
        t.Tiempo_Anio, t.Tiempo_Mes, ped.Pedido_Sucursal, tv.TurnoVentas_Descripcion;
    GO



 
--5-
-- Porcentaje de pedidos segun estado, cuatrimestre y sucursal
CREATE OR ALTER VIEW sincronizados.BI_V_CONV_PEDIDOS AS
    select 
        e.EstadoPedido_Descripcion as 'Estado',
        t.Tiempo_Anio as 'Anio',
        t.Tiempo_Cuatrimestre as 'Cuatrimestre',
        ped.Pedido_Sucursal,
        CAST((((select
            SUM(ped2.Pedido_Cantidad)
            FROM GD1C2025.sincronizados.BI_F_Pedidos ped2
            join
            GD1C2025.sincronizados.BI_D_Tiempo t2 on t2.Tiempo_Id = ped2.Pedido_Tiempo
            where ped2.Pedido_Sucursal = ped.Pedido_Sucursal and t2.Tiempo_Cuatrimestre = t.Tiempo_Cuatrimestre and t2.Tiempo_Anio = t.Tiempo_Anio and ped2.Pedido_EstadoPedido = ped.Pedido_EstadoPedido
            group by
            t2.Tiempo_Anio, t2.Tiempo_Cuatrimestre, ped2.Pedido_Sucursal,ped2.Pedido_EstadoPedido)* 1.0 --PARA FORZAR DIVISION DECIMAL
        /
        (select
        SUM(ped3.Pedido_Cantidad)  
        from
        GD1C2025.sincronizados.BI_F_Pedidos ped3
        join
        GD1C2025.sincronizados.BI_D_Tiempo t3 on t3.Tiempo_Id = ped3.Pedido_Tiempo
        where ped3.Pedido_Sucursal = ped.Pedido_Sucursal and t3.Tiempo_Cuatrimestre = t.Tiempo_Cuatrimestre and t3.Tiempo_Anio = t.Tiempo_Anio
        group by
        t3.Tiempo_Anio, t3.Tiempo_Cuatrimestre, ped3.Pedido_Sucursal)) *100) AS DECIMAL(10,2))as 'Porcentaje'
        FROM GD1C2025.sincronizados.BI_F_Pedidos ped
        join
            GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = ped.Pedido_Tiempo
        join 
            GD1C2025.sincronizados.BI_D_EstadoPedido e on e.EstadoPedido_Id = ped.Pedido_EstadoPedido
        group by e.EstadoPedido_Descripcion,
            ped.Pedido_EstadoPedido,
            t.Tiempo_Cuatrimestre,
            t.Tiempo_Anio,
            ped.Pedido_Sucursal;
GO


--6-
CREATE OR ALTER VIEW sincronizados.BI_V_TIEMPO_PROMEDIO_FABRICACION AS
SELECT
--Hacemos el promedio de la diferencia de fechas
AVG(v.Venta_Tiempo_Promedio) as 'Dias de fabricacion promedio',
--El tiempo que tomamos fue el que se calcula en base a la fecha de entrega.
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id
FROM GD1C2025.sincronizados.BI_F_Ventas v
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Venta_Tiempo
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id= v.Venta_Sucursal
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_Id;
GO



--7-
CREATE OR ALTER VIEW sincronizados.BI_V_PROM_COMPRAS as
select
   t.Tiempo_mes,
   t.Tiempo_Anio,
   avg(c.Compra_Monto / c.Compra_Cantidad) as ImportePromedio
from
    GD1C2025.sincronizados.BI_F_Compras c
join
    GD1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = c.Compra_Tiempo
group by
    t.Tiempo_mes,
    t.Tiempo_Anio;

    GO


--8-
CREATE OR ALTER VIEW sincronizados.BI_V_COMP_POR_TIPO_MAT as
    select
    --Hacemos la suma de todas las transacciones registradas en el período
        sum(c.Compra_Monto) as 'Importe Total',
        s.Sucursal_Id,
        t.Tiempo_Cuatrimestre,
        t.Tiempo_Anio,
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
        s.Sucursal_Id, t.Tiempo_Cuatrimestre,t.Tiempo_Anio, tm.TipoMaterial_Descripcion;
GO



--9-

CREATE OR ALTER VIEW sincronizados.BI_V_PORCENTAJE_CUMPLIMIENTO_ENVIO AS
SELECT
--Sumamos los casos que cumplen con la fecha en tiempo
CAST(SUM(v.Envio_Cantidad_Cumplidos) AS FLOAT) / CAST(SUM(v.Envio_Cantidad) AS FLOAT) * 100.0 as porcentaje_cumplimiento_envio,
t.Tiempo_Mes,
t.Tiempo_Anio
FROM GD1C2025.sincronizados.BI_F_Envios v
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Envio_Tiempo
GROUP BY
t.Tiempo_Mes,
t.Tiempo_Anio;
GO




--10-

CREATE OR ALTER VIEW sincronizados.BI_V_LOCALIDADES_MAS_COSTOSAS AS
SELECT top 3
--Agregamos provincia a la vista para que el usuario pueda diferenciar
--ya que hay varias localidades de diferentes provincias con el mismo nombre (por ej. 9 de Julio)
u.Ubicacion_Provincia,
u.Ubicacion_Localidad,
CAST(SUM(v.Envio_Total) AS FLOAT) / CAST(SUM(v.Envio_Cantidad) AS FLOAT) as 'Promedio de costo de envíos'
FROM GD1C2025.sincronizados.BI_F_Envios v
JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_Id = v.Envio_UbicacionDest
GROUP BY
u.Ubicacion_Provincia,
u.Ubicacion_Localidad
ORDER BY
CAST(SUM(v.Envio_Total) AS FLOAT) / CAST(SUM(v.Envio_Cantidad) AS FLOAT) DESC;
GO