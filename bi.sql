CREATE TABLE GD1C2025.sincronizados.BI_D_Ubicacion (
    Ubicacion_Id INT IDENTITY(1,1) PRIMARY KEY,
    Ubicacion_Provincia NVARCHAR(255) NOT NULL,
    Ubicacion_Localidad NVARCHAR(255) NOT NULL
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_Rango_Etario {
    RangoEtario_Id INT IDENTITY(1,1) PRIMARY KEY,
    RangoEtario_Descripcion NVARCHAR(255)
};

GO
CREATE TABLE GD1C2025.sincronizados.BI_D_Sucursal{
 Sucursal_Id INT PRIMARY KEY,
 Sucursal_Ubicacion INT FOREIGN KEY REFERENCES BI_D_Ubicacion(Ubicacion_Id)
};
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_Cliente{
    Cliente_Id INT PRIMARY KEY,
    Cliente_Rango_Etario INT FOREIGN KEY BI_D_Rango_Etario(RangoEtario_Id)
};
GO
CREATE TABLE GD1C2025.sincronizados.BI_D_Envio{
    Envio_Id INT PRIMARY KEY,
    Envio_Fecha DATE,
    Envio_Fecha_Programada DATE
    Envio_Total DECIMAL(10,2)
};
GO
CREATE TABLE GD1C2025.sincronizados.BI_D_EstadoPedido{
EstadoPedido_Id INT PRIMARY KEY,
EstadoPedido_Descripcion NVARCHAR(255) Not null unique CHECK (
 EstadoPedido_Descripcion IN ('ENTREGADO', 'CANCELADO')
};
GO
CREATE TABLE GD1C2025.sincronizados.BI_D_Pedido{
Pedido_Id INT PRIMARY KEY,
PedidoFecha DATE,
Pedido_Estado INT FOREIGN KEY BI_D_EstadoPedido
};
GO

CREATE TABLE GD1C2025.sincronizados.Envio (
    Envio_Numero DECIMAL(18,0) PRIMARY KEY,
    Envio_FechaProgramada DATETIME2(6),
    Envio_Fecha DATETIME2(6),
    Envio_ImporteTraslado DECIMAL(18,2),
    Envio_ImporteSubida DECIMAL(18,2),
    Envio_Total DECIMAL(18,2),
    Envio_Factura BIGINT NOT NULL,
    FOREIGN KEY (Envio_Factura) REFERENCES GD1C2025.sincronizados.Factura(Factura_Numero)
)
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_Tiempo (
    Tiempo_Id INT IDENTITY(1,1) PRIMARY KEY,
    Tiempo_Mes INT,
    Tiempo_Cuatrimestre INT,
    Tiempo_Anio INT
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_ModeloSillon(
    ModeloSillon_Id INT PRIMARY KEY,
    ModeloSillon_Descripcion VARCHAR(50)
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_TurnosVentas(
    TurnoVentas_Id INT IDENTITY(1,1) PRIMARY KEY,
    TurnoVentas_Descripcion VARCHAR(50)
);
GO
CREATE TABLE GD1C2025.sincronizados.BI_D_TipoMaterial(
    TipoMaterial_Id INT PRIMARY KEY,
    TipoMaterial_Descripcion VARCHAR(50)
);
GO

CREATE TABLE GD1C2025.sincronizados.BI_D_Factura(
    Factura_Id INT PRIMARY KEY,
    Factura_Fecha SMALLDATETIME,
    Factura_Total Decimal(12,2),
    Factura_Sucursal
);
GO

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
        Pedido_Sucursal BIGINT,
        Pedido_Fecha DATETIME2(6),
        Pedido_Tiempo BIGINT,
        Pedido_ModeloSillon BIGINT,
        Pedido_ClienteId BIGINT,
        Pedido_SubTotal DECIMAL(18,2) DEFAULT 0.0,
        Pedido_Turno INT,
        Venta_FacturaId BIGINT,
        Factura_Fecha DATETIME2(6),
        Factura_Tiempo BIGINT,
        Factura_SubTotal DECIMAL(18,2) DEFAULT 0.0,
        Factura_Sucursal BIGINT, -- No es redundante tener Factura_Sucursal si ya tenemos Venta_Sucursal?
        Venta_EnvioId DECIMAL(18,0),
        Envio_Fecha DATETIME2(6),
        Envio_Tiempo BIGINT,
        Envio_Fecha_Programada BIGINT,
        Envio_SubTotal DECIMAL(18,2) DEFAULT 0.0,
        FOREIGN KEY (Pedido_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id),
        FOREIGN KEY (Pedido_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Fecha_Id),
        FOREIGN KEY (Factura_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Fecha_Id),
        FOREIGN KEY (Envio_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Fecha_Id),
        FOREIGN KEY (Pedido_ModeloSillon) REFERENCES GD1C2025.sincronizados.BI_D_ModeloSillon(ModeloSillon_Id)
        FOREIGN KEY (Pedido_ClienteId) REFERENCES GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id),
        FOREIGN KEY (Pedido_Turno) REFERENCES GD1C2025.sincronizados.BI_D_VentaTurno(VentaTurno_Id),
        FOREIGN KEY (Venta_Factura) REFERENCES GD1C2025.sincronizados.BI_D_Factura(Factura_Id)
        FOREIGN KEY (Venta_PedidoId) REFERENCES GD1C2025.sincronizados.BI_D_Pedido(Pedido_Id),
        FOREIGN KEY (Venta_EnvioId) REFERENCES GD1C2025.sincronizados.BI_D_Envio(Envio_Id)
        );
        GO


-- INSERT TABLA BI_D_TipoMaterial
INSERT INTO GD1C2025.sincronizados.BI_D_TipoMaterial (TipoMaterial_Descripcion)
SELECT
    TipoMaterial_Descripcion
FROM GD1C2025.sincronizados.TipoMaterial;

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
CREATE TABLE GD1C2025.sincronizados.BI_D_Rango_Etario (
    RangoEtario_Id INT IDENTITY(1,1) PRIMARY KEY,
    RangoEtario_Descripcion NVARCHAR(10) NOT NULL UNIQUE CHECK (
        RangoEtario_Descripcion IN ('<25', '25-35', '35-50', '>50')
    )
);


-- INSERT TABLA BI_D_Ubicacion
INSERT INTO GD1C2025.sincronizados.BI_D_Ubicacion (Ubicacion_Provincia,Ubicacion_Localidad)
SELECT DISTINCT p.Provincia_Nombre, l.Localidad_Nombre
    from GD1C2025.sincronizados.Localidad l
    join GD1C2025.sincronizados.Provincia p on l.Localidad_Provincia = p.Provincia_Nombre;
GO

-- INSERT TABLA BI_D_Cliente
INSERT INTO GD1C2025.sincronizados.BI_D_Cliente(Cliente_Id,Cliente_Rango_Etario)
SELECT c.Cliente_Dni,
CASE WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) < 25 then 1,
CASE WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 25 AND 34 then 2,
CASE WHEN DATEDIFF(YEAR, c.Cliente_FechaNacimiento,GETDATE()) BETWEEN 35 AND 50 then 3,
ELSE 4
END AS RangoEtario_Id
FROM Cliente c


-- INSERT INTO BI_D_Sucursal
INSERT INTO GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id,Sucursal_Ubicacion)
SELECT s.Sucursal_NroSucursal, su.Ubicacion_Id
FROM SUCURSAL s
JOIN Localidad l on l.Localidad_Id = s.Sucursal_Localidad
JOIN Sucursal_Ubicacion su on su.Localidad = l.Ubicacion_Localidad


-- INSERT INTO TURNOS Tiempo
BEGIN
    DECLARE @min_mes INT = 1;
    DECLARE @max_mes INT = 12;
    DECLARE @min_anio INT = (SELECT MIN(YEAR(fact_fecha)) FROM Factura);
    DECLARE @max_anio INT = (SELECT MAX(YEAR(fact_fecha)) FROM Factura);

    DECLARE @anio INT = @min_anio;
    DECLARE @mes INT = @min_mes;

    WHILE @anio <= @max_anio;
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


-- INSERT INTO TURNOS ENVIO
INSERT INTO BI_D_Envio(Envio_Fecha,Envio_Fecha_Programada,Envio_Total)
SELECT Envio_Fecha,Envio_Fecha_Programada,Envio_Total
FROM Envio


-- INSERT INTO ESTADO PEDIDO
INSERT INTO BI_D_EstadoPedido(EstadoPedido_Descripcion)
VALUES ('ENTREGADO'), ('CANCELADO');
};

-- INERT INTO PEDIDO
INSERT INTO BI_D_Pedido(Pedido_Fecha,Pedido_Estado)
SELECT

--INSERT INTO PARA COMPRAS
    CREATE TABLE GD1C2025.sincronizados.BI_F_Compras(
    Compras_Id INT IDENTITY(1,1) PRIMARY KEY,
    Compra_Numero BIGINT,
    Compra_SubTotal Decimal(12,2),
    Compra_Fecha DATETIME2(6),
    Compra_Tiempo BIGINT,
    Compra_TipoMaterial  INT ,
    Compra_Material INT,
    Compra_Sucursal,
    FOREIGN KEY (Compra_Tiempo) REFERENCES GD1C2025.sincronizados.BI_D_Tiempo(Tiempo_Id),
    FOREIGN KEY (Compra_TipoMaterial) REFERENCES GD1C2025.sincronizados.BI_D_TipoMaterial(TipoMaterial_Id),
    FOREIGN KEY (Compra_Sucursal) REFERENCES GD1C2025.sincronizados.BI_D_Sucursal(Sucursal_Id)
    );
    GO

    INSERT INTO GD1C2025.sincronizados.BI_F_Compras(Compra_Numero, Compra_SubTotal, Compra_Fecha, Compra_Tiempo, Compra_TipoMaterial, Compra_Material Compra_Sucursal)
    SELECT
        d.DetalleCompra_Compra,
        d.Compra_SubTotal,
        c.Compra_Fecha,
        tf.Tiempo_Id,
        t.TipoMaterial_Id,
        d.DetalleCompra_Material,
        d.Compra_Sucursal
    from GD1C2025.sincronizados.Compra c
    join GD1C2025.sincronizados.BI_D_Tiempo tf on month(c.Compra_Fecha) = tf.Tiempo_Mes and year(c.Compra_fecha) = tf.Tiempo_Anio
    join GD1C2025.sincronizados.DetalleCompra d on d.DetalleCompra_Compra = c.Compra_Numero
    join GD1C2025.sincronizados.Material m on d.DetalleCompra_Material = m.Material_Id
    join GD1C2025.sincronizados.TipoMaterial t on m.Material_TipoMaterial = t.TipoMaterial_Id
    ;
    GO

--- VISTAS

--2-
CREATE VIEW BI_V_FACTURA_PROMEDIO_MENSUAL AS
SELECT
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_NroSucursal,
u.Ubicacion_Provincia,
--El promedio de los subtotales es igual a hacer el promedio de los totales de las distintas facturas
AVG(f.Factura_SubTotal) as 'Promedio factura'
FROM GD1C2025.sincronizados.BI_D_Factura f
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = f.Factura_Tiempo
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id = f.Factura_Sucursal
JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON s.Sucursal_Ubicacion = u.Ubicacion_Id
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_NroSucursal,
u.Ubicacion_Provincia;
GO


--3-
CREATE VIEW BI_V_REND_MODELO AS
    select top 3
        sum(v.Ventas_FacturaTotal),
        t.Tiempo_Cuatrimestre,
        t.Tiempo_Anio,
        u.Ubicacion_Localidad,
        r.RangoEtario_Descripcion
    from
        G1C2025.sincronizados.BI_F_Ventas v
    join
        G1C2025.sincronizados.BI_D_Cliente c on c.Cliente_Id = v.Ventas_ClienteId
    join
        G1C2025.sincronizados.BI_D_RangoEtario r on c.Cliente_RangoEtario = r.RangoEtario_Id
    join
        G1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = v.Ventas_Tiempo
    join
        G1C2025.sincronizados.BI_D_Sucursal s on s.Sucursal_Id = v.Venta_Sucursal
    join
        G1C2025.sincronizados.BI_D_Ubicacion u on u.Ubicacion_Id = s.Sucursal_Ubicacion
    group by
        t.Tiempo_Anio, t.Tiempo_Cuatrimestre, u.Ubicacion_Localidad,r.RangoEtario_Descripcion
    order by
        sum(v.Ventas_FacturaTotal) desc;
    GO


--4-
CREATE VIEW BI_V_VOL_PEDIDOS AS
    select
        v.Venta_Turno,
        v.Venta_Sucursal,
        t.Tiempo_Anio,
        t.Tiempo_Mes,
        count(v.Ventas_PedidoId)
    from
        G1C2025.sincronizados.BI_F_Ventas v
    join
        G1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = v.Ventas_Tiempo
    join
        G1C2025.sincronizados.BI_D_Sucursal s on s.Sucursal_Id = v.Venta_Sucursal
    join
        G1C2025.sincronizados.BI_D_TurnoVentas t on t.TurnoVentas_Id = v.Ventas_Turno
    group by
        t.Tiempo_Anio, t.Tiempo_Mes, v.Ventas_Sucursal, v.Venta_Turno;
    GO

--5-
CREATE VIEW BI_V_CONV_PEDIDOS (anio) AS
    select
        t.Tiempo_Cuatrimestre as 'Cuatrimestre',
        v.Ventas_Sucursal as 'Sucursal',
        (count(e.EstadoPedido_Descripcion == 'CANCELADO')/count(v.Venta_PedidoId))*100 as 'PCJE CANCELADO',
        (count(e.EstadoPedido_Descripcion == 'ENTREGADO')/count(v.Venta_PedidoId))*100 as 'PCJE ENTREGADO'
    from
        G1C2025.sincronizados.BI_F_Ventas v
    join
        G1C2025.sincronizados.BI_D_Tiempo t on t.Tiempo_Id = v.Ventas_Tiempo and t.Tiempo_Anio = anio
    join
        G1C2025.sincronizados.BI_D_Sucursal s on s.Sucursal_Id = v.Ventas_Sucursal
    join
        G1C2025.sincronizados.BI_D_EstadoPedido e on p.Pedido_EstadoPedido = v.Ventas_EstadoPedido
    group by
        v.Ventas_Tiempo, v.Ventas_Sucursal, t.Tiempo_Anio;
    GO






--6-
CREATE VIEW BI_V_TIEMPO_PROMEDIO_FABRICACION AS
SELECT
AVG(DATEDIFF(DAY,v.Pedido_Fecha,v.Factura_Fecha)) as 'Días de fabricacion promedio',
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_NroSucursal
FROM GD1C2025.sincronizados.BI_F_Ventas v
JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = v.Factura_Tiempo
JOIN GD1C2025.sincronizados.BI_D_Sucursal s ON s.Sucursal_Id = v.Venta_Sucursal
GROUP BY
t.Tiempo_Cuatrimestre,
t.Tiempo_Anio,
s.Sucursal_NroSucursal;
GO


--7-
CREATE VIEW BI_V_PROM_COMPRAS as
    select
        avg(c.Compra_SubTotal),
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
CREATE VIEW BI_V_COMP_POR_TIPO_MAT (anio) as
    select
        sum(c.Compra_SubTotal),
        s.Sucursal_Id,
        t.Tiempo_Cuatrimestre,
        c.Tipo_MaterialBI_F_Compras
    from
        GD1C2025.sincronizados.BI_F_Compras c
    join
        GD1C2025.sincronizados.BI_D_Tiempo t  on c.Compra_Tiempo = t.Tiempo_Id
    join
        GD1C2025.sincronizados.BI_D_Sucursal s on c.Compra_Sucursal = s.Sucursal_Id
    group by
        s.Sucursal_Id, t.Tiempo_Cuatrimestre, c.Tipo_Material;
    GO


--9-
CREATE VIEW BI_V_PORCENTAJE_CUMPLIMIENTO_ENVIO AS
    SELECT
    SUM(
    CASE
        WHEN e.Envio_Fecha <= e.Envio_FechaProgramada
        THEN 1.0
        ELSE 0.0
    END) / COUNT(e.Envio_Fecha) * 100.0 as porcentaje_cumplimiento_envio,
    t.Tiempo_Mes
    t.Tiempo_Anio
    FROM GD1C2025.sincronizados.BI_F_Envios v
    JOIN GD1C2025.sincronizados.BI_D_Tiempo t ON t.Tiempo_Id = e.Envio_Tiempo
    GROUP BY
    t.Tiempo_Mes,
    t.Tiempo_Anio;
GO



-- TODO: viendo esta vista, quizá sea mejor separar envíos de ventas
--10-
CREATE VIEW BI_V_LOCALIDADES_MAS_COSTOSAS AS
    SELECT
    u.Ubicacion_Localidad,
    SUM(v.Envio_Total) as 'Total de envíos'
    FROM GD1C2025.sincronizados.BI_F_Ventas v
    JOIN GD1C2025.sincronizados.BI_D_Cliente c ON c.Cliente_Id = v.Ventas_ClienteId
    JOIN GD1C2025.sincronizados.BI_D_Ubicacion u ON u.Ubicacion_Id = c.Cliente_Ubicacion
    GROUP BY
    u.Ubicacion_Localidad
    ORDER BY
    SUM(v.Envio_SubTotal) DESC;
    GO






