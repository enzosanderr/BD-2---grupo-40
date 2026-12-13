CREATE DATABASE Servicio_Tecnico_BD2;
GO

USE Servicio_Tecnico_BD2;
GO

CREATE TABLE tipo (
    tipoEquipo INT NOT NULL IDENTITY(1,1) PRIMARY KEY,
    nombreTipo VARCHAR(50) NOT NULL UNIQUE
)
GO

CREATE TABLE Cliente (
    idCliente INT NOT NULL IDENTITY(1,1) PRIMARY KEY,
    cuit VARCHAR(15) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    telefono VARCHAR(20) NULL,
    email VARCHAR(100) NULL,
    direccion VARCHAR(50) NULL,
    tipoCliente INT NULL,
    eliminado BIT NOT NULL DEFAULT 0
)
GO

CREATE TABLE Roles (
    IdRol int NOT NULL PRIMARY KEY,
    Nombre VARCHAR(30) NOT NULL
)
GO

CREATE TABLE Empleado (
    legajo VARCHAR(10) NOT NULL PRIMARY KEY,
    IdRol int FOREIGN KEY REFERENCES Roles(IdRol),
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    eliminado BIT NOT NULL DEFAULT 0
)
GO

CREATE TABLE Auditoria (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,
    tabla VARCHAR(50) NOT NULL,
    accion VARCHAR(10) NOT NULL,
    detalle VARCHAR(255) NULL,
    fecha DATETIME NOT NULL CONSTRAINT DF_Auditoria_Fecha DEFAULT GETDATE()
)
GO

CREATE TABLE Equipo (
    nroEquipo INT NOT NULL IDENTITY(1,1) PRIMARY KEY,
    idCliente INT NOT NULL FOREIGN KEY REFERENCES Cliente(idcliente),
    tipoEquipo INT NOT NULL FOREIGN KEY REFERENCES tipo (tipoEquipo),
    marca VARCHAR(50) NOT NULL,
    descripcion VARCHAR(100) NOT NULL,
    fechaAlta DATE NOT NULL CONSTRAINT DF_Equipo_FechaAlta DEFAULT GETDATE(),
    eliminado BIT NOT NULL DEFAULT 0,
    CONSTRAINT CK_Equipo_FechaAlta CHECK (fechaAlta <= GETDATE())
)
GO

CREATE TABLE Reparacion (
    nroReparacion INT NOT NULL IDENTITY(100,1) PRIMARY KEY,
    nroEquipo INT NOT NULL FOREIGN KEY REFERENCES Equipo(nroEquipo),
    legajo VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Empleado(legajo),
    fechaIngreso DATE NOT NULL CONSTRAINT DF_Reparacion_FechaIngreso DEFAULT GETDATE(),
    fechaEntrega DATE NULL,
    estado INT NOT NULL CONSTRAINT DF_Reparacion_Estado DEFAULT 1,
    eliminado BIT NOT NULL DEFAULT 0,
    CONSTRAINT CK_Reparacion_Estado CHECK (estado IN (1, 2, 3, 4)),
    CONSTRAINT CK_Reparacion_Fechas CHECK (fechaEntrega IS NULL OR fechaEntrega >= fechaIngreso)
)
GO

CREATE TABLE Detalle_Reparacion (
    idDetalle INT NOT NULL IDENTITY(1,1) PRIMARY KEY,
    nroReparacion INT NOT NULL FOREIGN KEY REFERENCES Reparacion(nroReparacion),
    importe DECIMAL(10, 2) NOT NULL,
    detalleFalla VARCHAR(100) NOT NULL,
    eliminado BIT NOT NULL DEFAULT 0,
    CONSTRAINT CK_Detalle_Reparacion_Importe CHECK (importe >= 0)
)
GO

CREATE TABLE Usuarios (
    IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
    Legajo VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Empleado(Legajo), 
    Usuario VARCHAR(50) NOT NULL UNIQUE,
    ContrasenaHash VARBINARY(64) NOT NULL, 
    Salt VARBINARY(16) NOT NULL, 
    FechaCreacion DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    Activo BIT NOT NULL DEFAULT 1
)