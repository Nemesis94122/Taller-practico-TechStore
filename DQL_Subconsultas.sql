-- ============================================================================
-- PARTE C (2/3): DQL - Subconsultas
-- ============================================================================

-- C7. En WHERE: productos cuyo precio es mayor que el precio promedio de todos los productos.
-- Se usa una subconsulta escalar en WHERE para calcular el promedio global y compararlo con cada fila.
SELECT nombre, precio
FROM producto
WHERE precio > (SELECT AVG(precio) FROM producto);

-- C8. Con IN: clientes que han comprado al menos un producto de la categoría Celulares.
-- Se usa IN para verificar si el id del cliente está en la lista de compradores de 'Celulares'.
SELECT id, nombre, email
FROM cliente
WHERE id IN (
    SELECT pe.id_cliente
    FROM pedido pe
    INNER JOIN detalle_pedido dp ON pe.id = dp.id_pedido
    INNER JOIN producto pr ON dp.id_producto = pr.id
    INNER JOIN categoria ca ON pr.id_categoria = ca.id
    WHERE ca.nombre = 'Celulares'
);

-- C9. En FROM (tabla derivada): valor promedio de un pedido.
-- Se usa una tabla derivada en FROM para sumar primero el total de cada pedido y luego calcular el promedio.
SELECT ROUND(AVG(total_pedido), 2) AS valor_promedio_pedido
FROM (
    SELECT id_pedido, SUM(cantidad * precio_unitario) AS total_pedido
    FROM detalle_pedido
    GROUP BY id_pedido
) AS totales_pedido;

-- C10. En SELECT: nombre de cada cliente y su número de pedidos (0 si no tiene).
-- Se usa una subconsulta correlacionada en SELECT para contar los pedidos por cada cliente.
SELECT cl.nombre,
       (SELECT COUNT(*) FROM pedido pe WHERE pe.id_cliente = cl.id) AS numero_pedidos
FROM cliente cl;

-- C11. Correlacionada: productos más caros que el promedio de su propia categoría.
-- La subconsulta depende de p.id_categoria de la consulta externa para calcular el promedio por categoría.
SELECT p.nombre, p.precio, p.id_categoria
FROM producto p
WHERE p.precio > (
    SELECT AVG(p2.precio)
    FROM producto p2
    WHERE p2.id_categoria = p.id_categoria
);

-- C12. En HAVING: clientes cuyo total comprado supera el promedio de compra por cliente.
-- Se usa HAVING para filtrar grupos ya agregados con SUM() frente al promedio de compra por cliente.
SELECT cl.id, cl.nombre, SUM(dp.cantidad * dp.precio_unitario) AS total_comprado
FROM cliente cl
INNER JOIN pedido pe ON cl.id = pe.id_cliente
INNER JOIN detalle_pedido dp ON pe.id = dp.id_pedido
GROUP BY cl.id, cl.nombre
HAVING SUM(dp.cantidad * dp.precio_unitario) > (
    SELECT AVG(total_cliente)
    FROM (
        SELECT pe2.id_cliente, SUM(dp2.cantidad * dp2.precio_unitario) AS total_cliente
        FROM pedido pe2
        INNER JOIN detalle_pedido dp2 ON pe2.id = dp2.id_pedido
        GROUP BY pe2.id_cliente
    ) AS compras_cliente
);

-- C13. JOIN + subconsulta: qué clientes compraron el producto más barato del catálogo.
-- Se unen las tablas hasta producto y se filtra con el precio mínimo obtenido por subconsulta.
SELECT DISTINCT cl.id, cl.nombre, pr.nombre AS producto, pr.precio
FROM cliente cl
INNER JOIN pedido pe ON cl.id = pe.id_cliente
INNER JOIN detalle_pedido dp ON pe.id = dp.id_pedido
INNER JOIN producto pr ON dp.id_producto = pr.id
WHERE pr.precio = (SELECT MIN(precio) FROM producto);
