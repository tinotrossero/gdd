USE GD1C2025
GO


CREATE SCHEMA sincronizados
GO



CREATE TABLE sincronizados.Provincia(
                          provincia_id INT PRIMARY KEY,
                          provincia_nombre varchar(20) not null
)GO


CREATE TABLE sincronizados.Localidad (
                           localidad_id INT PRIMARY KEY,
                           localidad_nombre varchar(30) not null,
                           localidad_provincia INT NOT NULL,
                           FOREIGN KEY (localidad_provincia) REFERENCES Provincia(provincia_id)
)GO

CREATE TABLE sincronizados.Material (
                          Material_Id INT PRIMARY KEY,
                          Material_Tipo NVARCHAR(50) NOT NULL,
                          Material_Nombre NVARCHAR(100),
                          Material_Descripcion NVARCHAR(255),
                          Material_Precio DECIMAL(10,2),
                          CONSTRAINT CHK_Material_Tipo CHECK (Material_Tipo IN ('Tela', 'Madera', 'Relleno'))
)GO

CREATE TABLE sincronizados.Sucursal (
                          Sucursal_NroSucursal INT PRIMARY KEY,
                          Sucursal_Direccion VARCHAR(255),
                          Sucursal_Telefono VARCHAR(50),
                          Sucursal_Mail VARCHAR(100),
                          Sucursal_Localidad INT FOREIGN KEY REFERENCES sincronizados.Localidad(Localidad_Id)
)GO

CREATE TABLE sincronizados.Cliente (
                         Cliente_Dni VARCHAR(20) PRIMARY KEY,
                         Cliente_Nombre VARCHAR(100),
                         Cliente_Apellido VARCHAR(100),
                         Cliente_FechaNacimiento DATE,
                         Cliente_Direccion VARCHAR(255),
                         Cliente_Mail VARCHAR(100),
                         Cliente_Telefono VARCHAR(50),
                         Cliente_Localidad INT FOREIGN KEY REFERENCES sincronizados.Localidad(Localidad_Id)
)GO

CREATE TABLE sincronizados.PedidoEstado (
                              Estado_Id INT PRIMARY KEY,
                              Estado_Descripcion VARCHAR(100)
)GO

CREATE TABLE sincronizados.Pedido (
                        Pedido_Numero INT PRIMARY KEY,
                        Pedido_Fecha DATE,
                        Pedido_Total DECIMAL(10,2),
                        Pedido_CancelacionFecha DATE,
                        Pedido_CancelacionMotivo TEXT,
                        Pedido_Sucursal INT FOREIGN KEY REFERENCES sincronizados.Sucursal(Sucursal_NroSucursal),
                        Pedido_Cliente VARCHAR(20) FOREIGN KEY REFERENCES sincronizados.Cliente(Cliente_Dni),
                        Pedido_Estado INT FOREIGN KEY REFERENCES sincronizados.PedidoEstado(Estado_Id)
)GO

CREATE TABLE sincronizados.SillonModelo (
                              SillonModelo_Codigo VARCHAR(20) PRIMARY KEY,
                              SillonModelo_Modelo VARCHAR(100),
                              SillonModelo_Descripcion TEXT,
                              SillonModelo_Precio DECIMAL(10,2)
)GO

CREATE TABLE sincronizados. Medida (
                        Medida_Id INT PRIMARY KEY,
                        Medida_Alto DECIMAL(10,2),
                        Medida_Ancho DECIMAL(10,2),
                        Medida_Profundidad DECIMAL(10,2),
                        Medida_Precio DECIMAL(10,2)
)GO



CREATE TABLE sincronizados.Sillon (
                        Sillon_Codigo VARCHAR(20) PRIMARY KEY,
                        Sillon_ModeloSillon VARCHAR(20) FOREIGN KEY REFERENCES sincronizados.SillonModelo(SillonModelo_Codigo),
                        Sillon_Medidas INT FOREIGN KEY REFERENCES sincronizados.Medida(Medida_Id)
)GO

CREATE TABLE sincronizados.DetallePedido (
                               DetallePedido_Pedido INT,
                               DetallePedido_Sillon VARCHAR(20),
                               DetallePedido_Precio DECIMAL(10,2),
                               DetallePedido_Cantidad INT,
                               DetallePedido_SubTotal DECIMAL(10,2),
                               PRIMARY KEY (DetallePedido_Pedido, DetallePedido_Sillon),
                               FOREIGN KEY (DetallePedido_Pedido) REFERENCES sincronizados.Pedido(Pedido_Numero),
                               FOREIGN KEY (DetallePedido_Sillon) REFERENCES sincronizados.Sillon(Sillon_Codigo)
)GO

CREATE TABLE sincronizados.Factura (
                         Factura_Numero INT PRIMARY KEY,
                         Factura_Fecha DATE,
                         Factura_Total DECIMAL(10,2),
                         Factura_Pedido INT FOREIGN KEY REFERENCES sincronizados.Pedido(Pedido_Numero)
)GO

CREATE TABLE sincronizados.DetalleFactura (
                                DetalleFactura_Factura INT,
                                DetalleFactura_DetallePedido_Pedido INT,
                                DetalleFactura_DetallePedido_Sillon VARCHAR(20),
                                DetalleFactura_Precio DECIMAL(10,2),
                                DetalleFactura_Cantidad INT,
                                DetalleFactura_Subtotal DECIMAL(10,2),
                                PRIMARY KEY (DetalleFactura_Factura, DetalleFactura_DetallePedido_Pedido, DetalleFactura_DetallePedido_Sillon),
                                FOREIGN KEY (DetalleFactura_Factura) REFERENCES sincronizados.Factura(Factura_Numero),
                                FOREIGN KEY (DetalleFactura_DetallePedido_Pedido, DetalleFactura_DetallePedido_Sillon) REFERENCES sincronizados.DetallePedido(DetallePedido_Pedido, DetallePedido_Sillon)
)GO

CREATE TABLE sincronizados.Envio (
                       Envio_Numero INT PRIMARY KEY,
                       Envio_FechaProgramada DATE,
                       Envio_Fecha DATE,
                       Envio_ImporteTraslado DECIMAL(10,2),
                       Envio_ImporteSubida DECIMAL(10,2),
                       Envio_Total DECIMAL(10,2),
                       Envio_Factura INT FOREIGN KEY REFERENCES sincronizados.Factura(Factura_Numero)
)GO

CREATE TABLE sincronizados.Proveedor (
                           Proveedor_Cuit VARCHAR(20) PRIMARY KEY,
                           Proveedor_RazonSocial VARCHAR(100),
                           Proveedor_Telefono VARCHAR(50),
                           Proveedor_Mail VARCHAR(100),
                           Proveedor_Direccion VARCHAR(255),
                           Proveedor_Localidad INT FOREIGN KEY REFERENCES sincronizados.Localidad(Localidad_Id)
)GO

CREATE TABLE sincronizados.Compra (
                        Compra_Numero INT PRIMARY KEY,
                        Compra_Fecha DATE,
                        Compra_Total DECIMAL(10,2)
)GO

CREATE TABLE sincronizados.DetalleCompra (
                               DetalleCompra_Compra INT,
                               DetalleCompra_Material INT,
                               DetalleCompra_Precio DECIMAL(10,2),
                               DetalleCompra_Subtotal DECIMAL(10,2),
                               DetalleCompra_Cantidad INT,
                               PRIMARY KEY (DetalleCompra_Compra, DetalleCompra_Material),
                               FOREIGN KEY (DetalleCompra_Compra) REFERENCES sincronizados.Compra(Compra_Numero),
                               FOREIGN KEY (DetalleCompra_Material) REFERENCES sincronizados.Material(Material_Id)
)GO

CREATE TABLE sincronizados.Material_por_Sillon (
                                     Sillon_Codigo VARCHAR(20),
                                     Material_Id INT,
                                     PRIMARY KEY (Sillon_Codigo, Material_Id),
                                     FOREIGN KEY (Sillon_Codigo) REFERENCES sincronizados.Sillon(Sillon_Codigo),
                                     FOREIGN KEY (Material_Id) REFERENCES sincronizados.Material(Material_Id)
)GO



CREATE TABLE sincronizados.Tela (
                      Tela_Id INT PRIMARY KEY,
                      Tela_Material_Id INT NOT NULL,
                      Tela_Color NVARCHAR(50),
                      Tela_Textura NVARCHAR(50),
                      FOREIGN KEY (Tela_Material_Id) REFERENCES sincronizados.Material(Material_Id)
)GO


CREATE TABLE sincronizados.Madera (
                        Madera_Id INT PRIMARY KEY,
                        Madera_Material_Id INT NOT NULL,
                        Madera_Color NVARCHAR(50),
                        Madera_Dureza NVARCHAR(50),
                        FOREIGN KEY (Madera_Material_Id) REFERENCES sincronizados.Material(Material_Id)
)GO

CREATE TABLE sincronizados.Relleno (
                         Relleno_Id INT PRIMARY KEY,
                         Relleno_Material_Id INT NOT NULL,
                         Relleno_Densidad DECIMAL(5,2),
                         FOREIGN KEY (Relleno_Material_Id) REFERENCES sincronizados.Material(Material_Id)
)GO
