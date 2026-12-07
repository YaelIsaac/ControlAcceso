-- Base de datos del Sistema de Control de Acceso - Biblioteca UTNG
-- Sigue el modelo relacional de la documentacion (seccion 8.2).
-- Se puede ejecutar varias veces: no borra datos.
IF DB_ID('DB_ControlAcceso') IS NULL CREATE DATABASE DB_ControlAcceso
GO
USE DB_ControlAcceso
GO
IF OBJECT_ID('Area') IS NULL
CREATE TABLE Area (
    id_area INT PRIMARY KEY,
    nombre NVARCHAR(40) NOT NULL UNIQUE
)
GO
IF OBJECT_ID('Carrera') IS NULL
CREATE TABLE Carrera (
    id_carrera INT PRIMARY KEY,
    nombre NVARCHAR(40) NOT NULL UNIQUE,
    id_area INT NOT NULL REFERENCES Area(id_area)
)
GO
IF OBJECT_ID('TipoUsuario') IS NULL
CREATE TABLE TipoUsuario (
    id_tipo INT PRIMARY KEY,
    nombre NVARCHAR(20) NOT NULL UNIQUE
)
GO
IF OBJECT_ID('Usuario') IS NULL
CREATE TABLE Usuario (
    matricula CHAR(10) PRIMARY KEY CHECK (matricula NOT LIKE '%[^0-9]%' AND LEN(matricula) = 10),
    nombre NVARCHAR(60) NOT NULL,
    id_tipo INT NOT NULL REFERENCES TipoUsuario(id_tipo),
    id_carrera INT NULL REFERENCES Carrera(id_carrera),   -- solo la llevan los estudiantes
    correo NVARCHAR(80) NOT NULL,
    telefono CHAR(10) NOT NULL
)
GO
IF OBJECT_ID('Acceso') IS NULL
CREATE TABLE Acceso (
    id_acceso INT IDENTITY(1,1) PRIMARY KEY,
    matricula CHAR(10) NOT NULL REFERENCES Usuario(matricula),
    fecha DATE NOT NULL,
    hora_entrada TIME(0) NOT NULL,
    hora_salida TIME(0) NULL
)
GO
-- Bases creadas antes: permitir que id_carrera quede vacio (docentes y administrativos)
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('Usuario')
           AND name = 'id_carrera' AND is_nullable = 0)
BEGIN
    DECLARE @fk sysname, @sql NVARCHAR(400)
    SELECT @fk = f.name FROM sys.foreign_keys f
    WHERE f.parent_object_id = OBJECT_ID('Usuario') AND f.referenced_object_id = OBJECT_ID('Carrera')
    SET @sql = N'ALTER TABLE Usuario DROP CONSTRAINT ' + QUOTENAME(@fk)
    IF @fk IS NOT NULL EXEC (@sql)
    ALTER TABLE Usuario ALTER COLUMN id_carrera INT NULL
    ALTER TABLE Usuario ADD CONSTRAINT FK_Usuario_Carrera
        FOREIGN KEY (id_carrera) REFERENCES Carrera(id_carrera)
END
GO
-- No se permiten dos entradas abiertas de la misma persona
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_Acceso_abierto')
CREATE UNIQUE INDEX UX_Acceso_abierto ON Acceso(matricula) WHERE hora_salida IS NULL
GO
IF OBJECT_ID('Administrador') IS NULL
CREATE TABLE Administrador (
    id_admin INT IDENTITY(1,1) PRIMARY KEY,
    usuario NVARCHAR(20) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL    -- se guarda cifrada (hash)
)
GO
