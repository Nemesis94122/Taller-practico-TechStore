-- ============================================================================
-- PARTE B: DML (Manipulación de datos)
-- ============================================================================

-- B1. Inserta los datos iniciales
INSERT INTO categoria (nombre) VALUES
('Portátiles'), -- id 1
('Celulares'),  -- id 2
('Accesorios'), -- id 3
('Drones');     -- id 4

INSERT INTO cliente (nombre, email, telefono, ciudad, fecha_registro) VALUES
('Ana Gómez',    'ana@mail.com',    '3001112233', 'Bucaramanga', '2026-01-10'), -- id 1
('Luis Pérez',   'luis@mail.com',   '3104445566', 'Bogotá',      '2026-02-05'), -- id 2
('María Rojas',  'maria@mail.com',  NULL,         'Bucaramanga', '2026-03-12'), -- id 3
('Carlos Díaz',  'carlos@mail.com', '3157778899', 'Medellín',    '2026-04-20'), -- id 4
('Sofía Torres', 'sofia@mail.com',  NULL,         'Bogotá',      '2026-05-02'); -- id 5

INSERT INTO producto (nombre, descripcion, precio, stock, id_categoria) VALUES
('Laptop Lenovo IdeaPad', 'Portátil liviano para estudiantes con 16GB RAM', 2800000.00, 10, 1),    -- id 1
('MacBook Air M3',        'Portátil Apple ultradelgado con gran batería',    5900000.00,  5, 1),    -- id 2
('Samsung Galaxy A55',    'Celular gama media con cámara de 50MP',           1600000.00, 20, 2),    -- id 3
('iPhone 15',             'Celular Apple con cámara avanzada',               4200000.00,  8, 2),    -- id 4
('Mouse inalámbrico',     'Mouse ergonómico inalámbrico recargable',           85000.00, 50, 3),    -- id 5
('Teclado mecánico',      'Teclado mecánico RGB para programadores',          320000.00, 15, 3),    -- id 6
('Cable HDMI 2m',         'Cable HDMI de alta velocidad 4K',                   25000.00, 100, NULL); -- id 7

INSERT INTO pedido (id_cliente, fecha, estado) VALUES
(1, '2026-06-01', 'ENTREGADO'), -- id 1
(2, '2026-06-03', 'ENTREGADO'), -- id 2
(1, '2026-07-15', 'ENVIADO'),   -- id 3
(3, '2026-08-20', 'PENDIENTE'), -- id 4
(4, '2026-09-10', 'CANCELADO'), -- id 5
(2, '2026-10-05', 'PENDIENTE'); -- id 6

INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 2800000.00),
(1, 5, 2,   85000.00),
(2, 3, 1, 1600000.00),
(2, 7, 3,   25000.00),
(3, 4, 1, 4200000.00),
(4, 5, 1,   85000.00),
(4, 7, 1,   25000.00),
(5, 2, 1, 5900000.00),
(6, 3, 2, 1600000.00),
(6, 5, 1,   85000.00);

-- B2. UPDATE: cambia el estado del pedido 4 a ENVIADO
UPDATE pedido
SET estado = 'ENVIADO'
WHERE id = 4;

-- B3. UPDATE con subconsulta: descuenta del stock las unidades vendidas en pedidos NO cancelados
UPDATE producto p
SET p.stock = p.stock - COALESCE((
    SELECT SUM(dp.cantidad)
    FROM detalle_pedido dp
    INNER JOIN pedido pe ON dp.id_pedido = pe.id
    WHERE dp.id_producto = p.id
      AND pe.estado <> 'CANCELADO'
), 0)
WHERE p.id > 0;

-- B4. DELETE: inserta un cliente de prueba y elimínalo usando su email
INSERT INTO cliente (nombre, email, ciudad)
VALUES ('Cliente Prueba', 'test@mail.com', 'Cali');

DELETE FROM cliente
WHERE email = 'test@mail.com';
