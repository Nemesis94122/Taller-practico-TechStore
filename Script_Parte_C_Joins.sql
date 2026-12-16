-- ============================================================================
-- PARTE C (1/3): DQL - JOINs
-- ============================================================================

-- C1. INNER JOIN: lista cada producto con su categoría y precio.
-- Se usa INNER JOIN porque solo muestra registros que tienen coincidencia en ambas tablas.
-- ¿Por qué no aparece el Cable HDMI? Porque su id_categoria es NULL y no coincide con ninguna categoría.
SELECT p.nombre AS producto, c.nombre AS categoria, p.precio
FROM producto p
INNER JOIN categoria c ON p.id_categoria = c.id;

-- C2. LEFT JOIN: todos los clientes con sus pedidos (id y fecha), incluso quienes nunca han comprado.
-- Se usa LEFT JOIN para mantener todos los registros de la tabla izquierda (cliente).
SELECT cl.id, cl.nombre, pe.id AS id_pedido, pe.fecha
FROM cliente cl
LEFT JOIN pedido pe ON cl.id = pe.id_cliente;

-- C3. LEFT JOIN + IS NULL: clientes que nunca han hecho un pedido.
-- Se filtra donde la clave del lado derecho es NULL para obtener los clientes sin pedidos asociados.
SELECT cl.id, cl.nombre, cl.email
FROM cliente cl
LEFT JOIN pedido pe ON cl.id = pe.id_cliente
WHERE pe.id IS NULL;

-- C4. RIGHT JOIN: todas las categorías con sus productos, incluso las que no tienen productos.
-- Se usa RIGHT JOIN para incluir todas las filas de la tabla derecha (categoria), como 'Drones'.
SELECT c.nombre AS categoria, p.nombre AS producto
FROM producto p
RIGHT JOIN categoria c ON p.id_categoria = c.id;

-- C5. FULL OUTER JOIN (simulado con UNION): productos sin categoría y categorías sin productos.
-- MySQL no tiene FULL OUTER JOIN nativo, así que se combina LEFT JOIN y RIGHT JOIN con UNION.
SELECT p.nombre AS producto, c.nombre AS categoria
FROM producto p
LEFT JOIN categoria c ON p.id_categoria = c.id
UNION
SELECT p.nombre AS producto, c.nombre AS categoria
FROM producto p
RIGHT JOIN categoria c ON p.id_categoria = c.id;

-- C6. JOIN de 4 tablas: detalle de cada pedido con cliente, producto, cantidad, precio unitario y subtotal.
-- Se encadenan INNER JOINs para relacionar pedido, cliente, detalle_pedido y producto.
SELECT pe.id AS id_pedido,
       pe.fecha,
       cl.nombre AS cliente,
       pr.nombre AS producto,
       dp.cantidad,
       dp.precio_unitario,
       (dp.cantidad * dp.precio_unitario) AS subtotal
FROM pedido pe
INNER JOIN cliente cl ON pe.id_cliente = cl.id
INNER JOIN detalle_pedido dp ON pe.id = dp.id_pedido
INNER JOIN producto pr ON dp.id_producto = pr.id
ORDER BY pe.id;
