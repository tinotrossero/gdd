USE [GD1C2025]
GO

CREATE SCHEMA [tp_sandbox]
GO

/* Gestión de Pedidos*/
SELECT
--Pedido
Pedido_Numero,
Pedido_Fecha, --Fecha y Hora
Pedido_Estado, --Estado
Pedido_Total, --Total
--Sucursal
Sucursal_NroSucursal,
Sucursal_Provincia,
Sucursal_Localidad,
Sucursal_Direccion,
Sucursal_telefono,
Sucursal_mail,
--Cliente
Cliente_Provincia,
Cliente_Localidad,
Cliente_Dni,
Cliente_Nombre,
Cliente_Apellido,
Cliente_FechaNacimiento,
Cliente_Mail,
Cliente_Direccion,
Cliente_Telefono,
--Detalle del pedido
Detalle_Pedido_Cantidad,
Detalle_Pedido_Precio,
Detalle_Pedido_SubTotal,
Sillon_Modelo_Codigo,
Sillon_Modelo,
Sillon_Modelo_Descripcion,
Sillon_Modelo_Precio,
Sillon_Codigo,
Sillon_Medida_Alto,
Sillon_Medida_Ancho,
Sillon_Medida_Profundidad,
Sillon_Medida_Precio,
Material_Tipo,
Material_Nombre,
Material_Descripcion,
Material_Precio,
Tela_Color,
Tela_Textura,
Madera_Color,
Madera_Dureza,
Relleno_Densidad
INTO tp_sandbox.GestionPedido
FROM gd_esquema.Maestra
WHERE Pedido_Numero is not null
GO


/* Facturación*/
SELECT
--Factura
Factura_Numero,
Factura_Fecha,
Factura_Total,
--Cliente
Cliente_Dni,
Cliente_Nombre,
Cliente_Apellido,
--Sucursal.
Sucursal_NroSucursal,
--Detalle
Pedido_Numero,
Sillon_Codigo,
Detalle_Factura_Precio,
Detalle_Factura_Cantidad,
Detalle_Factura_SubTotal
INTO tp_sandbox.Facturacion
FROM gd_esquema.Maestra
WHERE Factura_Numero is not null
GO

/*Gestión de Envíos*/
SELECT
--Factura
Factura_Numero,
--Envio
Envio_Numero,
Envio_Fecha_Programa,
Envio_Fecha,
Envio_ImporteTraslado,
Envio_importeSubida,
Envio_Total
INTO tp_sandbox.GestionEnvios
FROM gd_esquema.Maestra
WHERE Envio_Numero IS NOT NULL
GO


/*Gestión de Compras*/

SELECT
--Compra
Compra_Numero,
Compra_Fecha,
Compra_Total,
-- Detalle Compra
Detalle_Compra_Precio,
Detalle_Compra_Cantidad,
Detalle_Compra_SubTotal,
--Material
Material_Tipo,
Material_Nombre,
Material_Descripcion,
Material_Precio,
--Sucursal
Sucursal_NroSucursal,
--Proveedor
Proveedor_Provincia,
Proveedor_Localidad,
Proveedor_RazonSocial,
Proveedor_Cuit,
Proveedor_Direccion,
Proveedor_Telefono,
Proveedor_Mail
INTO tp_sandbox.GestionCompras
FROM gd_esquema.Maestra
WHERE Compra_Numero IS NOT NULL
GO
