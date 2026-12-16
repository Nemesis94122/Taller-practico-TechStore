-- ============================================================================
-- PARTE C (3/3): DQL - Índices y Vistas
-- ============================================================================

-- === Índices ===

-- C14. EXPLAIN en búsqueda de clientes de Bucaramanga.
-- En la columna 'key' del resultado aparece: idxclienteciudad
EXPLAIN SELECT * FROM cliente WHERE ciudad = 'Bucaramanga';

-- C15. EXPLAIN en consulta de pedidos entre el 2026-06-01 y el 2026-07-31.
-- ¿Se usa el índice compuesto? SÍ, en la columna 'key' aparece 'idxpedidofecha_estado'.
-- ¿Por qué? Porque 'fecha' es la primera columna del índice compuesto (fecha, estado) y cumple la regla del prefijo izquierdo.
EXPLAIN SELECT * FROM pedido WHERE fecha BETWEEN '2026-06-01' AND '2026-07-31';

-- C16. Búsqueda con MATCH ... AGAINST en productos cuya descripción contenga "portátil".
SELECT id, nombre, descripcion, precio
FROM producto
WHERE MATCH(descripcion) AGAINST('portátil' IN NATURAL LANGUAGE MODE);

-- === Vistas ===

-- C17. Crea vista_detalle_ventas
CREATE VIEW vista_detalle_ventas AS
SELECT pe.id AS id_pedido,
       pe.fecha,
       pe.estado,
       cl.id AS id_cliente,
       cl.nombre AS cliente,
       cl.ciudad,
       pr.nombre AS producto,
       COALESCE(ca.nombre, 'Sin categoría') AS categoria,
       dp.cantidad,
       (dp.cantidad * dp.precio_unitario) AS subtotal
FROM pedido pe
INNER JOIN cliente cl ON pe.id_cliente = cl.id
INNER JOIN detalle_pedido dp ON pe.id = dp.id_pedido
INNER JOIN producto pr ON dp.id_producto = pr.id
LEFT JOIN categoria ca ON pr.id_categoria = ca.id;

-- C18. Crea vista_clientes_publicos (sin datos de contacto)
-- Ventaja de seguridad: oculta información sensible (email y teléfono), aplicando el principio de mínimo privilegio
-- para que otros usuarios o reportes consulten datos básicos sin exponer datos personales de contacto.
CREATE VIEW vista_clientes_publicos AS
SELECT id, nombre, ciudad
FROM cliente;

-- C19. Crea vista_ventas_por_categoria sobre vista_detalle_ventas (sin pedidos cancelados)
CREATE VIEW vista_ventas_por_categoria AS
SELECT categoria,
       SUM(cantidad) AS unidades,
       SUM(subtotal) AS total_vendido
FROM vista_detalle_ventas
WHERE estado <> 'CANCELADO'
GROUP BY categoria;

-- C20. Consulta las tres vistas y muestra el total vendido a cada cliente (0 si no tiene ventas válidas)
SELECT * FROM vista_detalle_ventas;
SELECT * FROM vista_clientes_publicos;
SELECT * FROM vista_ventas_por_categoria;

SELECT vcp.id,
       vcp.nombre,
       vcp.ciudad,
       COALESCE(SUM(vdv.subtotal), 0) AS total_vendido
FROM vista_clientes_publicos vcp
LEFT JOIN vista_detalle_ventas vdv
       ON vcp.id = vdv.id_cliente AND vdv.estado <> 'CANCELADO'
GROUP BY vcp.id, vcp.nombre, vcp.ciudad;

-- C21. Modifica vista_clientes_publicos con ALTER VIEW, lista las vistas y elimina la vista y el índice
ALTER VIEW vista_clientes_publicos AS
SELECT id,
       nombre,
       ciudad,
       COALESCE(telefono, 'No registra') AS telefono
FROM cliente;

SHOW FULL TABLES WHERE Table_type = 'VIEW';

DROP VIEW IF EXISTS vista_clientes_publicos;
DROP INDEX idxclienteciudad ON cliente;
