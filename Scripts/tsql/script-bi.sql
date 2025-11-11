/*Envíos*/
USE [GD1C2025];
GO
CREATE SCHEMA [bi_sandbox];
GO

CREATE TABLE GD1C2025.bi_sandbox.BI_D_Tiempo (
    Tiempo_Id INT IDENTITY(1,1) PRIMARY KEY,
    Tiempo_Mes INT,
    Tiempo_Cuatrimestre INT,
    Tiempo_Anio INT
);
GO

-- INSERT INTO TURNOS Tiempo
-- Procedure corregido: INSERT INTO TURNOS Tiempo
CREATE PROCEDURE bi_sandbox.InsertarTiempo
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
            INSERT INTO GD1C2025.bi_sandbox.BI_D_Tiempo (Tiempo_Mes, Tiempo_Cuatrimestre, Tiempo_Anio)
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

EXEC bi_sandbox.InsertarTiempo;
go

CREATE TABLE GD1C2025.bi_sandbox.BI_D_Ubicacion (
    Ubicacion_Id INT IDENTITY(1,1) PRIMARY KEY,
	Ubicacion_ProvinciaId INT,
    Ubicacion_Provincia NVARCHAR(255) NOT NULL,
	Ubicacion_LocalidadId INT NOT NULL UNIQUE,
    Ubicacion_Localidad NVARCHAR(255) NOT NULL 
);
GO



-- INSERT TABLA BI_D_Ubicacion
INSERT INTO GD1C2025.bi_sandbox.BI_D_Ubicacion (Ubicacion_ProvinciaId, Ubicacion_Provincia, Ubicacion_LocalidadId, Ubicacion_Localidad)
SELECT DISTINCT p.Provincia_Id,p.Provincia_Nombre,l.Localidad_Id,l.Localidad_Nombre
    from GD1C2025.sincronizados.Provincia p 
    join GD1C2025.sincronizados.Localidad l on p.Provincia_Id=l.Localidad_Provincia;
GO

CREATE TABLE GD1C2025.bi_sandbox.BI_D_Rango_Etario (
    RangoEtario_Id INT IDENTITY(1,1) PRIMARY KEY,
    RangoEtario_Descripcion NVARCHAR(10) NOT NULL UNIQUE CHECK (
        RangoEtario_Descripcion IN ('<25', '25-35', '35-50', '>50')
    )
);
GO

INSERT INTO GD1C2025.bi_sandbox.BI_D_Rango_Etario 
(RangoEtario_Descripcion)
VALUES
('<25'), ('25-35'), ('35-50'), ('>50');
GO

CREATE TABLE GD1C2025.bi_sandbox.BI_D_Cliente(
    Cliente_Id INT IDENTITY(1,1) PRIMARY KEY,
	Cliente_Dni BIGINT, 
    Cliente_Rango_Etario INT,
	Cliente_Ubicacion INT,
	FOREIGN KEY (Cliente_Rango_Etario) REFERENCES GD1C2025.bi_sandbox.BI_D_Rango_Etario(RangoEtario_Id),
	FOREIGN KEY (Cliente_Ubicacion) REFERENCES GD1C2025.bi_sandbox.BI_D_Ubicacion(Ubicacion_Id)
);
GO

INSERT INTO GD1C2025.bi_sandbox.BI_D_Cliente(Cliente_Dni,Cliente_Rango_Etario,Cliente_Ubicacion)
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
JOIN GD1C2025.bi_sandbox.BI_D_Ubicacion u ON u.Ubicacion_ProvinciaId = p.Provincia_Id and u.Ubicacion_LocalidadId = l.Localidad_Id
) AS Ubicacion_Id
FROM GD1C2025.sincronizados.Cliente c



CREATE TABLE GD1C2025.bi_sandbox.BI_F_Envios(
Envio_Id INT IDENTITY(1,1) PRIMARY KEY,
Envio_Numero DECIMAL(18,0),
Envio_Fecha DATETIME2(6),
Envio_TiempoEntrega INT,
Envio_FechaProgramada DATETIME2(6),
Envio_TiempoProgramado INT,
Envio_ImporteTraslado DECIMAL(18,2),
Envio_ImporteSubida DECIMAL(18,2),
Envio_Total DECIMAL(18,2),
Envio_Cliente INT,
FOREIGN KEY (Envio_TiempoEntrega) REFERENCES GD1C2025.bi_sandbox.BI_D_Tiempo (Tiempo_Id),
FOREIGN KEY (Envio_TiempoProgramado) REFERENCES GD1C2025.bi_sandbox.BI_D_Tiempo (Tiempo_Id),
FOREIGN KEY (Envio_Cliente) REFERENCES GD1C2025.bi_sandbox.BI_D_Cliente (Cliente_Id),
);
GO

INSERT INTO GD1C2025.bi_sandbox.BI_F_Envios (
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
(SELECT t.Tiempo_Id FROM bi_sandbox.BI_D_Tiempo t WHERE YEAR(e.Envio_Fecha)=t.Tiempo_Anio and MONTH(e.Envio_Fecha)=t.Tiempo_Mes)
AS TiempoEntrega,
e.Envio_FechaProgramada,
(SELECT t.Tiempo_Id FROM bi_sandbox.BI_D_Tiempo t WHERE YEAR(e.Envio_FechaProgramada)=t.Tiempo_Anio and MONTH(e.Envio_FechaProgramada)=t.Tiempo_Mes) 
AS TiempoProgramado,
e.Envio_ImporteTraslado,
e.Envio_ImporteSubida,
e.Envio_Total,
(SELECT DISTINCT c.Cliente_Id FROM bi_sandbox.BI_D_Cliente c JOIN sincronizados.Factura f ON c.Cliente_Dni = f.Factura_Cliente and e.Envio_Factura=f.Factura_Numero)
AS Cliente_Id
FROM GD1C2025.sincronizados.Envio e;
GO

CREATE VIEW BI_V_PORCENTAJE_CUMPLIMIENTO_ENVIO AS(
SELECT
SUM(
CASE
	WHEN v.Envio_Fecha <= v.Envio_FechaProgramada
	THEN 1.0
	ELSE 0.0
END) / COUNT(v.Envio_Fecha) * 100.0 as porcentaje_cumplimiento_envio,
t.Tiempo_Mes,
t.Tiempo_Anio
FROM GD1C2025.bi_sandbox.BI_F_Envios v
JOIN GD1C2025.bi_sandbox.BI_D_Tiempo t ON t.Tiempo_Id = v.Envio_TiempoEntrega
GROUP BY
t.Tiempo_Mes,
t.Tiempo_Anio
);
GO

CREATE VIEW BI_V_LOCALIDADES_MAS_COSTOSAS AS
SELECT top 3
--Agregamos provincia a la vista ya que hay varias localidades de diferentes provincias con el mismo nombre (por ej. 9 de Julio)
u.Ubicacion_Provincia,
u.Ubicacion_Localidad,
SUM(v.Envio_Total) as 'Total de envíos'
FROM GD1C2025.bi_sandbox.BI_F_Envios v
JOIN GD1C2025.bi_sandbox.BI_D_Cliente c ON c.Cliente_Id = v.Envio_Cliente
JOIN GD1C2025.bi_sandbox.BI_D_Ubicacion u ON u.Ubicacion_Id = c.Cliente_Ubicacion
GROUP BY
u.Ubicacion_Provincia,
u.Ubicacion_Localidad
ORDER BY
SUM(v.Envio_Total) DESC;
GO
