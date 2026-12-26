/* ============================================================================
   MODELAMIENTO DE BASE DE DATOS - SEMANA 05
   MOTOR: SQL SERVER (T-SQL) - Compatible con SQL Server Express / Developer
   NOTA: Este script contiene los 5 ejercicios de Tablas (pp. 55-66) y los
         4 ejercicios de Vistas (pp. 78-85) con datos de prueba para probar.
   ============================================================================ */

/* ============================================================================
   EJERCICIO 1 (TABLAS): SISTEMA "TAXI RÁPIDO" - TaxiRapidoDB
   ============================================================================ */
CREATE DATABASE TaxiRapidoDB;
GO
USE TaxiRapidoDB;
GO

CREATE TABLE Vehiculo (
    id_vehiculo INT IDENTITY(1,1) PRIMARY KEY,
    placa       VARCHAR(10) NOT NULL UNIQUE,
    marca       VARCHAR(50) NOT NULL,
    modelo      VARCHAR(50) NOT NULL,
    anio        INT NULL
);
GO

CREATE TABLE Conductor (
    id_conductor INT IDENTITY(1,1) PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    dni          CHAR(8) NOT NULL UNIQUE,
    licencia     VARCHAR(20) NOT NULL,
    telefono     VARCHAR(15) NULL,
    id_vehiculo  INT NOT NULL UNIQUE, -- 1:1 cada conductor maneja un vehículo
    CONSTRAINT FK_Conductor_Vehiculo
        FOREIGN KEY (id_vehiculo) REFERENCES Vehiculo(id_vehiculo)
);
GO

CREATE TABLE Cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    dni        CHAR(8) NOT NULL UNIQUE,
    telefono   VARCHAR(15) NULL,
    email      VARCHAR(100) NULL
);
GO

CREATE TABLE Servicio (
    id_servicio    INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente     INT NOT NULL,
    id_conductor   INT NOT NULL,
    fecha_servicio DATETIME NOT NULL DEFAULT GETDATE(),
    origen         VARCHAR(150) NOT NULL,
    destino        VARCHAR(150) NOT NULL,
    costo          DECIMAL(8,2) NOT NULL,
    CONSTRAINT FK_Servicio_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT FK_Servicio_Conductor
        FOREIGN KEY (id_conductor) REFERENCES Conductor(id_conductor),
    CONSTRAINT CK_Servicio_Costo
        CHECK (costo > 0)
);
GO

-- Actividad 4: Modificar Servicio agregando forma_pago (Efectivo, Yape, Tarjeta)
ALTER TABLE Servicio
ADD forma_pago VARCHAR(20) NULL;
GO

ALTER TABLE Servicio
ADD CONSTRAINT CK_Servicio_FormaPago
    CHECK (forma_pago IN ('Efectivo', 'Yape', 'Tarjeta'));
GO

-- Actividad 5: Eliminar la tabla Vehiculo (simulación de error de diseño)
-- IMPORTANTE: Como Conductor tiene una FK hacia Vehiculo, primero eliminamos la FK.
/*
ALTER TABLE Conductor DROP CONSTRAINT FK_Conductor_Vehiculo;
GO
DROP TABLE Vehiculo;
GO
*/


/* ============================================================================
   EJERCICIO 2 (TABLAS + VISTAS): RESTAURANTE AYACUCHANO - RestauranteAyacuchoDB
   ============================================================================ */
CREATE DATABASE RestauranteAyacuchoDB;
GO
USE RestauranteAyacuchoDB;
GO

CREATE TABLE Cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    dni        CHAR(8) NULL UNIQUE,
    direccion  VARCHAR(150) NULL
);
GO

CREATE TABLE Plato (
    id_plato    INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    descripcion VARCHAR(250) NULL,
    precio      DECIMAL(8,2) NOT NULL,
    CONSTRAINT UQ_Plato_Nombre UNIQUE (nombre),
    CONSTRAINT CK_Plato_Precio CHECK (precio > 0)
);
GO

CREATE TABLE Pedido (
    id_pedido    INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente   INT NOT NULL,
    fecha_pedido DATETIME NOT NULL DEFAULT GETDATE(),
    estado       VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    CONSTRAINT FK_Pedido_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);
GO

CREATE TABLE DetallePedido (
    id_pedido INT NOT NULL,
    id_plato  INT NOT NULL,
    cantidad  INT NOT NULL,
    CONSTRAINT PK_DetallePedido PRIMARY KEY (id_pedido, id_plato),
    CONSTRAINT FK_DetallePedido_Pedido
        FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido),
    CONSTRAINT FK_DetallePedido_Plato
        FOREIGN KEY (id_plato) REFERENCES Plato(id_plato),
    CONSTRAINT CK_DetallePedido_Cantidad CHECK (cantidad > 0)
);
GO

-- Actividad 4 (Tablas): Modificar tabla Cliente agregando telefono
ALTER TABLE Cliente
ADD telefono VARCHAR(15) NULL;
GO

-- Datos de prueba para probar las vistas
INSERT INTO Cliente (nombre, dni, direccion, telefono) VALUES
('Lucía Huamán', '41234567', 'Jr. Lima 120', '966111222'),
('Marcos Quispe', '42345678', 'Av. Mariscal Cáceres 450', '966333444'),
('Elena Cárdenas', '43456789', 'Jr. 28 de Julio 310', '966555666');
GO

INSERT INTO Plato (nombre, descripcion, precio) VALUES
('Puca Picante', 'Papa con maní y beterraga, acompañado de chicharrón', 22.00),
('Mondongo Ayacuchano', 'Sopa tradicional de maíz mote y carnes', 18.00),
('Cuy Chactado', 'Cuy frito entero con papas doradas y ensalada', 45.00),
('Qapchi', 'Entrada fría de queso fresco, rocoto y huacatay', 15.00);
GO

INSERT INTO Pedido (id_cliente, fecha_pedido, estado) VALUES
(1, GETDATE(), 'Atendido'),
(2, GETDATE(), 'Atendido'),
(3, GETDATE(), 'Pendiente');
GO

INSERT INTO DetallePedido (id_pedido, id_plato, cantidad) VALUES
(1, 3, 2), -- 2 x 45 = 90.00
(1, 4, 1), -- 1 x 15 = 15.00
(2, 1, 2), -- 2 x 22 = 44.00
(3, 2, 3); -- 3 x 18 = 54.00
GO

-- --- VISTAS (EJERCICIO 1, pp. 78-79) ---
-- 1 y 2 y 3. Crear vista con JOIN entre 4 tablas y columna calculada Subtotal
CREATE OR ALTER VIEW vw_DetallePedidos AS
SELECT
    c.nombre AS Cliente,
    p.fecha_pedido AS FechaPedido,
    pl.nombre AS Plato,
    dp.cantidad AS Cantidad,
    (dp.cantidad * pl.precio) AS Subtotal
FROM DetallePedido dp
INNER JOIN Pedido p ON dp.id_pedido = p.id_pedido
INNER JOIN Cliente c ON p.id_cliente = c.id_cliente
INNER JOIN Plato pl ON dp.id_plato = pl.id_plato;
GO

-- 4. Segunda vista: solo pedidos (o subtotales) mayores a S/. 50
CREATE OR ALTER VIEW vw_PedidosMayores50 AS
SELECT
    p.id_pedido,
    c.nombre AS Cliente,
    p.fecha_pedido AS FechaPedido,
    SUM(dp.cantidad * pl.precio) AS TotalPedido
FROM DetallePedido dp
INNER JOIN Pedido p ON dp.id_pedido = p.id_pedido
INNER JOIN Cliente c ON p.id_cliente = c.id_cliente
INNER JOIN Plato pl ON dp.id_plato = pl.id_plato
GROUP BY p.id_pedido, c.nombre, p.fecha_pedido
HAVING SUM(dp.cantidad * pl.precio) > 50;
GO

-- Consultar vistas
SELECT * FROM vw_DetallePedidos;
SELECT * FROM vw_PedidosMayores50;
GO

-- 5. Eliminar una de las vistas creadas (descomentar para probar)
/*
DROP VIEW vw_PedidosMayores50;
GO
*/

-- Actividad 5 (Tablas): Eliminar tabla Plato (primero eliminar vista y FK)
/*
DROP VIEW vw_DetallePedidos;
DROP VIEW vw_PedidosMayores50;
ALTER TABLE DetallePedido DROP CONSTRAINT FK_DetallePedido_Plato;
GO
DROP TABLE Plato;
GO
*/


/* ============================================================================
   EJERCICIO 3 (TABLAS + VISTAS): EVENTOS INFANTILES - EventosInfantilesDB
   ============================================================================ */
CREATE DATABASE EventosInfantilesDB;
GO
USE EventosInfantilesDB;
GO

CREATE TABLE Cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    telefono   VARCHAR(15) NULL,
    email      VARCHAR(100) NULL
);
GO

CREATE TABLE Evento (
    id_evento    INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente   INT NOT NULL,
    fecha_evento DATE NOT NULL,
    lugar        VARCHAR(150) NOT NULL,
    costo_evento DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Evento_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT CK_Evento_Costo CHECK (costo_evento > 0)
);
GO

CREATE TABLE Animador (
    id_animador  INT IDENTITY(1,1) PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    especialidad VARCHAR(80) NULL,
    telefono     VARCHAR(15) NULL
);
GO

-- Tabla intermedia para relación muchos a muchos (Evento - Animador)
CREATE TABLE EventoAnimador (
    id_evento   INT NOT NULL,
    id_animador INT NOT NULL,
    CONSTRAINT PK_EventoAnimador PRIMARY KEY (id_evento, id_animador),
    CONSTRAINT FK_EA_Evento
        FOREIGN KEY (id_evento) REFERENCES Evento(id_evento),
    CONSTRAINT FK_EA_Animador
        FOREIGN KEY (id_animador) REFERENCES Animador(id_animador)
);
GO

-- Actividad 4 (Tablas): Modificar Evento agregando tipo_evento
ALTER TABLE Evento
ADD tipo_evento VARCHAR(30) NULL;
GO

ALTER TABLE Evento
ADD CONSTRAINT CK_Evento_Tipo
    CHECK (tipo_evento IN ('Cumpleaños', 'Bautizo', 'Show'));
GO

-- Datos de prueba para vistas
INSERT INTO Cliente (nombre, telefono, email) VALUES
('Sofía Paredes', '966001122', 'sofia@gmail.com'),
('Pedro Rojas', '966334455', 'pedro@gmail.com');
GO

INSERT INTO Evento (id_cliente, fecha_evento, lugar, costo_evento, tipo_evento) VALUES
(1, '2026-12-28', 'Salón El Jardín', 850.00, 'Cumpleaños'),
(1, '2027-01-10', 'Local Los Olivos', 600.00, 'Bautizo'),
(2, '2026-12-30', 'Parque Central', 500.00, 'Show');
GO

INSERT INTO Animador (nombre, especialidad, telefono) VALUES
('Payaso Chispita', 'Magia y globoflexia', '966778899'),
('Tía Lupita', 'Cuentacuentos y juegos', '966889900');
GO

INSERT INTO EventoAnimador (id_evento, id_animador) VALUES
(1, 1),
(1, 2),
(2, 2),
(3, 1);
GO

-- --- VISTAS (EJERCICIO 2, pp. 80-81) ---
CREATE OR ALTER VIEW vw_EventosProgramados AS
SELECT
    c.nombre AS Cliente,
    e.tipo_evento AS TipoEvento,
    e.fecha_evento AS Fecha,
    a.nombre AS Animador,
    e.costo_evento AS CostoEvento
FROM EventoAnimador ea
INNER JOIN Evento e ON ea.id_evento = e.id_evento
INNER JOIN Cliente c ON e.id_cliente = c.id_cliente
INNER JOIN Animador a ON ea.id_animador = a.id_animador;
GO

CREATE OR ALTER VIEW vw_TotalEventosPorCliente AS
SELECT
    c.id_cliente,
    c.nombre AS Cliente,
    COUNT(e.id_evento) AS TotalEventos
FROM Cliente c
LEFT JOIN Evento e ON c.id_cliente = e.id_cliente
GROUP BY c.id_cliente, c.nombre;
GO

SELECT * FROM vw_EventosProgramados;
SELECT * FROM vw_TotalEventosPorCliente;
GO

-- Actividad 5 (Tablas): Eliminar tabla Animador (descomentar para probar)
/*
ALTER TABLE EventoAnimador DROP CONSTRAINT FK_EA_Animador;
GO
DROP TABLE Animador;
GO
*/


/* ============================================================================
   EJERCICIO 4 (TABLAS + VISTAS): AGENCIA DE VIAJES - AgenciaViajesDB
   ============================================================================ */
CREATE DATABASE AgenciaViajesDB;
GO
USE AgenciaViajesDB;
GO

CREATE TABLE Bus (
    id_bus    INT IDENTITY(1,1) PRIMARY KEY,
    placa     VARCHAR(10) NOT NULL UNIQUE,
    modelo    VARCHAR(60) NOT NULL,
    capacidad INT NOT NULL,
    CONSTRAINT CK_Bus_Capacidad CHECK (capacidad > 0)
);
GO

CREATE TABLE Conductor (
    id_conductor INT IDENTITY(1,1) PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    dni          CHAR(8) NOT NULL UNIQUE,
    licencia     VARCHAR(20) NOT NULL
);
GO

CREATE TABLE Ruta (
    id_ruta      INT IDENTITY(1,1) PRIMARY KEY,
    origen       VARCHAR(80) NOT NULL,
    destino      VARCHAR(80) NOT NULL,
    id_bus       INT NOT NULL,
    id_conductor INT NOT NULL,
    CONSTRAINT FK_Ruta_Bus
        FOREIGN KEY (id_bus) REFERENCES Bus(id_bus),
    CONSTRAINT FK_Ruta_Conductor
        FOREIGN KEY (id_conductor) REFERENCES Conductor(id_conductor)
);
GO

CREATE TABLE Pasajero (
    id_pasajero INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    dni         CHAR(8) NOT NULL,
    telefono    VARCHAR(15) NULL,
    CONSTRAINT UQ_Pasajero_DNI UNIQUE (dni)
);
GO

CREATE TABLE Boleto (
    id_boleto   INT IDENTITY(1,1) PRIMARY KEY,
    id_pasajero INT NOT NULL,
    id_ruta     INT NOT NULL,
    fecha_viaje DATE NOT NULL,
    asiento     INT NOT NULL,
    precio      DECIMAL(8,2) NOT NULL,
    CONSTRAINT FK_Boleto_Pasajero
        FOREIGN KEY (id_pasajero) REFERENCES Pasajero(id_pasajero),
    CONSTRAINT FK_Boleto_Ruta
        FOREIGN KEY (id_ruta) REFERENCES Ruta(id_ruta),
    CONSTRAINT CK_Boleto_Precio CHECK (precio > 0)
);
GO

-- Actividad 4 (Tablas): Modificar Ruta agregando distancia_km
ALTER TABLE Ruta
ADD distancia_km DECIMAL(6,2) NULL;
GO

-- Datos de prueba
INSERT INTO Bus (placa, modelo, capacidad) VALUES
('ABC-201', 'Marcopolo G7', 48),
('XYZ-302', 'Volvo B11R', 52);
GO

INSERT INTO Conductor (nombre, dni, licencia) VALUES
('Jorge Quispe', '30001122', 'Q-30001122'),
('Luis Mendoza', '30003344', 'Q-30003344');
GO

INSERT INTO Ruta (origen, destino, id_bus, id_conductor, distancia_km) VALUES
('Ayacucho', 'Lima', 1, 1, 560.00),
('Ayacucho', 'Cusco', 2, 2, 595.00);
GO

INSERT INTO Pasajero (nombre, dni, telefono) VALUES
('Rosa Palomino', '71234567', '966121212'),
('Carlos Tineo', '72345678', '966343434');
GO

INSERT INTO Boleto (id_pasajero, id_ruta, fecha_viaje, asiento, precio) VALUES
(1, 1, '2026-12-27', 12, 85.00),
(2, 1, '2026-12-27', 13, 85.00),
(1, 2, '2026-12-30', 5, 95.00);
GO

-- --- VISTAS (EJERCICIO 3, pp. 82-83) ---
CREATE OR ALTER VIEW vw_ViajesRealizados AS
SELECT
    p.nombre AS Pasajero,
    p.dni AS DNI,
    r.origen AS Origen,
    r.destino AS Destino,
    b.fecha_viaje AS FechaViaje,
    b.precio AS Precio
FROM Boleto b
INNER JOIN Pasajero p ON b.id_pasajero = p.id_pasajero
INNER JOIN Ruta r ON b.id_ruta = r.id_ruta;
GO

CREATE OR ALTER VIEW vw_ResumenVentasRuta AS
SELECT
    r.id_ruta,
    r.origen AS Origen,
    r.destino AS Destino,
    COUNT(b.id_boleto) AS BoletosVendidos,
    SUM(b.precio) AS TotalRecaudado
FROM Ruta r
LEFT JOIN Boleto b ON r.id_ruta = b.id_ruta
GROUP BY r.id_ruta, r.origen, r.destino;
GO

-- 3. Modificar una vista agregando distancia_km
CREATE OR ALTER VIEW vw_ViajesRealizados AS
SELECT
    p.nombre AS Pasajero,
    p.dni AS DNI,
    r.origen AS Origen,
    r.destino AS Destino,
    r.distancia_km AS DistanciaKm,
    b.fecha_viaje AS FechaViaje,
    b.precio AS Precio
FROM Boleto b
INNER JOIN Pasajero p ON b.id_pasajero = p.id_pasajero
INNER JOIN Ruta r ON b.id_ruta = r.id_ruta;
GO

SELECT * FROM vw_ViajesRealizados;
SELECT * FROM vw_ResumenVentasRuta;
GO

-- 4. Eliminar una vista (descomentar para probar)
/*
DROP VIEW vw_ResumenVentasRuta;
GO
*/

-- Actividad 5 (Tablas): Eliminar tabla Bus (descomentar para probar)
/*
ALTER TABLE Ruta DROP CONSTRAINT FK_Ruta_Bus;
GO
DROP TABLE Bus;
GO
*/


/* ============================================================================
   EJERCICIO 5 (TABLAS + VISTAS): SERVICIO TURÍSTICO - TurismoAyacuchoDB
   ============================================================================ */
CREATE DATABASE TurismoAyacuchoDB;
GO
USE TurismoAyacuchoDB;
GO

CREATE TABLE Cliente (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre     VARCHAR(100) NOT NULL,
    dni        CHAR(8) NOT NULL UNIQUE,
    telefono   VARCHAR(15) NULL
);
GO

CREATE TABLE Destino (
    id_destino  INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(250) NULL
);
GO

CREATE TABLE Guia (
    id_guia  INT IDENTITY(1,1) PRIMARY KEY,
    nombre   VARCHAR(100) NOT NULL,
    idioma   VARCHAR(50) NOT NULL DEFAULT 'Español',
    telefono VARCHAR(15) NULL
);
GO

CREATE TABLE Paquete (
    id_paquete     INT IDENTITY(1,1) PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    id_destino     INT NOT NULL,
    id_guia        INT NOT NULL,
    precio_paquete DECIMAL(8,2) NOT NULL,
    CONSTRAINT FK_Paquete_Destino
        FOREIGN KEY (id_destino) REFERENCES Destino(id_destino),
    CONSTRAINT FK_Paquete_Guia
        FOREIGN KEY (id_guia) REFERENCES Guia(id_guia),
    CONSTRAINT CK_Paquete_Precio CHECK (precio_paquete > 0)
);
GO

CREATE TABLE Reserva (
    id_reserva    INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente    INT NOT NULL,
    id_paquete    INT NOT NULL,
    fecha_reserva DATE NOT NULL,
    CONSTRAINT FK_Reserva_Cliente
        FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente),
    CONSTRAINT FK_Reserva_Paquete
        FOREIGN KEY (id_paquete) REFERENCES Paquete(id_paquete)
);
GO

-- Actividad 4 (Tablas): Modificar Cliente agregando correo UNIQUE
ALTER TABLE Cliente
ADD correo VARCHAR(100) NULL;
GO

ALTER TABLE Cliente
ADD CONSTRAINT UQ_Cliente_Correo UNIQUE (correo);
GO

-- Datos de prueba
INSERT INTO Cliente (nombre, dni, telefono, correo) VALUES
('Ana Torres', '45001122', '966998877', 'ana.torres@gmail.com'),
('Diego Vargas', '46003344', '966554433', 'diego.vargas@gmail.com');
GO

INSERT INTO Destino (nombre, descripcion) VALUES
('Wari', 'Complejo arqueológico preinca'),
('Pampa de Ayacucho', 'Santuario histórico de Quinua'),
('Vilcashuamán', 'Centro administrativo inca'),
('Cangallo', 'Tierra de morochucos y cataratas');
GO

INSERT INTO Guia (nombre, idioma, telefono) VALUES
('Raúl Huarcaya', 'Español / Inglés', '966221100'),
('Nélida Sulca', 'Español / Quechua', '966332211');
GO

INSERT INTO Paquete (nombre, id_destino, id_guia, precio_paquete) VALUES
('Tour Imperial Wari', 1, 1, 120.00),
('Ruta Quinua y Pampa', 2, 1, 90.00),
('Aventura Vilcashuamán', 3, 2, 160.00);
GO

INSERT INTO Reserva (id_cliente, id_paquete, fecha_reserva) VALUES
(1, 1, GETDATE()),
(2, 2, GETDATE()),
(1, 3, '2026-11-15');
GO

-- --- VISTAS (EJERCICIO 4, pp. 84-85) ---
CREATE OR ALTER VIEW vw_ReservasTuristicas AS
SELECT
    c.nombre AS Cliente,
    d.nombre AS DestinoTuristico,
    g.nombre AS Guia,
    r.fecha_reserva AS FechaReserva,
    p.precio_paquete AS PrecioPaquete
FROM Reserva r
INNER JOIN Cliente c ON r.id_cliente = c.id_cliente
INNER JOIN Paquete p ON r.id_paquete = p.id_paquete
INNER JOIN Destino d ON p.id_destino = d.id_destino
INNER JOIN Guia g ON p.id_guia = g.id_guia;
GO

CREATE OR ALTER VIEW vw_ReservasPorDestino AS
SELECT
    d.nombre AS DestinoTuristico,
    COUNT(r.id_reserva) AS CantidadReservas
FROM Destino d
LEFT JOIN Paquete p ON d.id_destino = p.id_destino
LEFT JOIN Reserva r ON p.id_paquete = r.id_paquete
GROUP BY d.nombre;
GO

CREATE OR ALTER VIEW vw_ReservasMesActual AS
SELECT *
FROM vw_ReservasTuristicas
WHERE MONTH(FechaReserva) = MONTH(GETDATE())
  AND YEAR(FechaReserva) = YEAR(GETDATE());
GO

SELECT * FROM vw_ReservasTuristicas;
SELECT * FROM vw_ReservasPorDestino;
SELECT * FROM vw_ReservasMesActual;
GO

-- 4. Eliminar una vista (descomentar para probar)
/*
DROP VIEW vw_ReservasMesActual;
GO
*/

-- Actividad 5 (Tablas): Eliminar tabla Guia (descomentar para probar)
/*
ALTER TABLE Paquete DROP CONSTRAINT FK_Paquete_Guia;
GO
DROP TABLE Guia;
GO
*/