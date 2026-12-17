
-- SEMANA 6 · CLASE 12 · TAREA — JOINs sobre el minimercado
-- Base de datos: minimercado

-- INNER JOIN
				
-- Ejercicio 1: Mostrar el nombre de cada proveedor y los nombres de sus productos
-- (solo proveedores que tienen productos)
SELECT
    pr.nombre AS proveedor,
    p.nombre AS producto
FROM proveedores pr
INNER JOIN productos p ON p.proveedor_id = pr.id
ORDER BY pr.nombre ASC, p.nombre ASC;



-- LEFT JOIN


-- Ejercicio 2: Mostrar todos los proveedores y cuántos productos tiene cada uno
-- (incluyendo los que tienen 0)
SELECT
    pr.nombre AS proveedor,
    COUNT(p.id) AS cantidad_productos
FROM proveedores pr
LEFT JOIN productos p ON p.proveedor_id = pr.id
GROUP BY pr.id, pr.nombre
ORDER BY cantidad_productos DESC, pr.nombre ASC;

-- Ejercicio 3: Mostrar las ventas que no tienen ningún producto cargado en venta_productos
SELECT
    v.*
FROM ventas v
LEFT JOIN venta_productos vp ON vp.venta_id = v.id
WHERE vp.venta_id IS NULL
ORDER BY v.id ASC;


-- RIGHT JOIN


-- Ejercicio 4: Usando RIGHT JOIN, mostrar todos los métodos de pago y cuántas ventas tiene cada uno
SELECT
    mp.nombre AS metodo_pago,
    COUNT(v.id) AS cantidad_ventas
FROM ventas v
RIGHT JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
GROUP BY mp.id, mp.nombre
ORDER BY cantidad_ventas DESC, mp.nombre ASC;



-- FULL OUTER JOIN


-- Ejercicio 5: Hacer un FULL OUTER JOIN entre productos y venta_productos
-- y mostrar los productos que nunca se vendieron
SELECT
    p.id,
    p.nombre AS producto,
    p.precio
FROM productos p
FULL OUTER JOIN venta_productos vp ON vp.producto_id = p.id
WHERE vp.producto_id IS NULL
ORDER BY p.nombre ASC;


-- CROSS JOIN


-- Ejercicio 6: Generar todas las combinaciones de productos y métodos de pago
-- (producto, precio, método de pago).
-- Respuesta: Devuelve (total de productos × total de métodos de pago) filas,
-- porque CROSS JOIN realiza el producto cartesiano entre ambas tablas,
-- emparejando cada producto con todos los métodos de pago disponibles.
SELECT
    p.nombre AS producto,
    p.precio,
    mp.nombre AS metodo_pago
FROM productos p
CROSS JOIN metodos_pago mp
ORDER BY p.nombre ASC, mp.nombre ASC;



-- JOIN múltiple

-- Ejercicio 7: Mostrar cliente, fecha de venta y cantidad total de unidades de cada venta,
-- combinando ventas, venta_productos y clientes
SELECT
    v.id AS venta_id,
    c.nombre AS cliente,
    v.fecha AS fecha_venta,
    SUM(vp.cantidad) AS total_unidades
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN venta_productos vp ON vp.venta_id = v.id
GROUP BY v.id, c.nombre, v.fecha
ORDER BY v.fecha ASC, v.id ASC;

-- Ejercicio 8: Mostrar el total facturado (cantidad * precio_unitario) por proveedor,
-- de mayor a menor
SELECT
    pr.nombre AS proveedor,
    SUM(vp.cantidad * vp.precio_unitario) AS total_facturado
FROM proveedores pr
INNER JOIN productos p ON p.proveedor_id = pr.id
INNER JOIN venta_productos vp ON vp.producto_id = p.id
GROUP BY pr.id, pr.nombre
ORDER BY total_facturado DESC;


-- JOIN múltiple combinando INNER y LEFT


-- Ejercicio 9: Mostrar todos los productos con el nombre de su proveedor y cuántas
-- unidades se vendieron de cada uno (incluyendo los que nunca se vendieron con 0)
SELECT
    p.nombre AS producto,
    pr.nombre AS proveedor,
    COALESCE(SUM(vp.cantidad), 0) AS unidades_vendidas
FROM productos p
INNER JOIN proveedores pr ON p.proveedor_id = pr.id
LEFT JOIN venta_productos vp ON vp.producto_id = p.id
GROUP BY p.id, p.nombre, pr.nombre
ORDER BY unidades_vendidas DESC, p.nombre ASC;

-- Ejercicio 10: Mostrar todas las ventas con el nombre del cliente, el método de pago
-- y cuántos productos distintos tiene cada una (0 si no tiene productos cargados)
SELECT
    v.id AS venta_id,
    v.fecha AS fecha_venta,
    c.nombre AS cliente,
    mp.nombre AS metodo_pago,
    COUNT(DISTINCT vp.producto_id) AS productos_distintos
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
LEFT JOIN venta_productos vp ON vp.venta_id = v.id
GROUP BY v.id, v.fecha, c.nombre, mp.nombre
ORDER BY v.id ASC;

-- Ejercicio 11: Mostrar todos los proveedores y en cuántas ventas distintas se vendió
-- algún producto suyo (0 si nunca)
SELECT
    pr.nombre AS proveedor,
    COUNT(DISTINCT vp.venta_id) AS ventas_distintas
FROM proveedores pr
LEFT JOIN productos p ON p.proveedor_id = pr.id
LEFT JOIN venta_productos vp ON vp.producto_id = p.id
GROUP BY pr.id, pr.nombre
ORDER BY ventas_distintas DESC, pr.nombre ASC;

-- Prueba cambiando el segundo LEFT JOIN por INNER JOIN:
-- SELECT
--     pr.nombre AS proveedor,
--     COUNT(DISTINCT vp.venta_id) AS ventas_distintas
-- FROM proveedores pr
-- LEFT JOIN productos p ON p.proveedor_id = pr.id
-- INNER JOIN venta_productos vp ON vp.producto_id = p.id
-- GROUP BY pr.id, pr.nombre
-- ORDER BY ventas_distintas DESC, pr.nombre ASC;
--
-- ¿Qué proveedores desaparecen y por qué?
-- Desaparecen todos los proveedores que tienen 0 ventas registradas (tanto los que tienen
-- productos que nunca se vendieron como los que directamente no tienen productos cargados).
-- Esto pasa porque el INNER JOIN con venta_productos exige que exista una coincidencia
-- válida en venta_productos (vp.producto_id = p.id), descartando todas las filas donde
-- vp o p quedaron en NULL.