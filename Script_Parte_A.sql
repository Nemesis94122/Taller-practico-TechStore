-- ============================================================================
-- TALLER PRÁCTICO: TECHSTORE
-- PARTE A: DDL (Definición de la estructura)
-- ============================================================================

-- A1. Crea la base de datos techstore con juego de caracteres utf8mb4 (re-ejecutable)
DROP DATABASE IF EXISTS techstore;
CREATE DATABASE techstore CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE techstore;

-- A2. Crea las cinco tablas con sus reglas y restricciones
CREATE TABLE categoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE cliente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    ciudad VARCHAR(80) NOT NULL,
    fecha_registro DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE producto (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10, 2) NOT NULL CHECK (precio > 0),
    stock INT NOT NULL DEFAULT 0,
    id_categoria INT NULL,
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria) REFERENCES categoria(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE pedido (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha DATE NOT NULL,
    estado ENUM('PENDIENTE', 'ENVIADO', 'ENTREGADO', 'CANCELADO') NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente) REFERENCES cliente(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE detalle_pedido (
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10, 2) NOT NULL CHECK (precio_unitario > 0),
    PRIMARY KEY (id_pedido, id_producto),
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedido(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto) REFERENCES producto(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- A3. Agrega a cliente la columna telefono VARCHAR(20), opcional, después de email
ALTER TABLE cliente
ADD COLUMN telefono VARCHAR(20) NULL AFTER email;

-- A4. Crea los índices y explica por qué cada uno es útil

-- Simple: acelera las búsquedas y filtros de clientes por ciudad sin recorrer toda la tabla.
CREATE INDEX idxclienteciudad ON cliente(ciudad);

-- Único: impide que se registren correos duplicados y agiliza las búsquedas exactas por email.
CREATE UNIQUE INDEX idxclienteemail ON cliente(email);

-- Compuesto: optimiza consultas que filtran por rango de fechas y estado simultáneamente.
CREATE INDEX idxpedidofecha_estado ON pedido(fecha, estado);

-- Texto completo: permite búsquedas rápidas de palabras clave dentro de descripciones largas.
CREATE FULLTEXT INDEX idxproductodescripcion ON producto(descripcion);

-- A5. ¿Por qué NO conviene crear un índice solo sobre pedido.estado?
-- R/: Porque la columna 'estado' tiene baja cardinalidad (solo 4 valores posibles: PENDIENTE, ENVIADO,
-- ENTREGADO y CANCELADO). Un índice sobre pocos valores repetidos tiene baja selectividad, por lo que
-- MySQL suele ignorarlo y hacer un escaneo completo de la tabla, además de penalizar el rendimiento de INSERT/UPDATE.
