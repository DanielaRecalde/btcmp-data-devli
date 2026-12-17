
-- SEMANA 7 · CLASE 13 · TAREA — SQL avanzado sobre el minimercado
-- Base de datos: minimercado


-- VISTAS

-- Ejercicio 1: Crear la vista vista_detalle_ventas
CREATE OR REPLACE VIEW vista_detalle_ventas AS
SELECT
    v.id AS venta_id,
    v.fecha,
    c.nombre AS cliente,
    mp.nombre AS metodo_pago,
    p.nombre AS producto,
    pr.nombre AS proveedor,
    vp.cantidad,
    vp.precio_unitario,
    (vp.cantidad * vp.precio_unitario) AS subtotal
FROM venta_productos vp
INNER JOIN ventas v ON vp.venta_id = v.id
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
INNER JOIN productos p ON vp.producto_id = p.id
INNER JOIN proveedores pr ON p.proveedor_id = pr.id;

-- Verificación Ejercicio 1
SELECT * FROM vista_detalle_ventas LIMIT 10;


-- Ejercicio 2a: Total gastado por cada cliente, de mayor a menor (usando vista_detalle_ventas)
SELECT
    cliente,
    SUM(subtotal) AS total_gastado
FROM vista_detalle_ventas
GROUP BY cliente
ORDER BY total_gastado DESC;

-- Ejercicio 2b: Productos más vendidos en unidades, de mayor a menor (usando vista_detalle_ventas)
SELECT
    producto,
    SUM(cantidad) AS unidades_vendidas
FROM vista_detalle_ventas
GROUP BY producto
ORDER BY unidades_vendidas DESC;


-- Ejercicio 3: Crear la vista vista_stock_bajo (productos con stock < 10)
CREATE OR REPLACE VIEW vista_stock_bajo AS
SELECT
    p.id,
    p.nombre,
    p.stock,
    pr.nombre AS proveedor,
    pr.telefono AS telefono_proveedor
FROM productos p
INNER JOIN proveedores pr ON p.proveedor_id = pr.id
WHERE p.stock < 10;

-- Verificación Ejercicio 3: Consultarla ordenada por stock
SELECT *
FROM vista_stock_bajo
ORDER BY stock ASC;


-- Ejercicio 4: Vista materializada mv_ventas_por_mes
DROP MATERIALIZED VIEW IF EXISTS mv_ventas_por_mes;

CREATE MATERIALIZED VIEW mv_ventas_por_mes AS
SELECT
    TO_CHAR(v.fecha, 'YYYY-MM') AS mes,
    COUNT(DISTINCT v.id) AS cantidad_ventas,
    COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0) AS total_vendido
FROM ventas v
LEFT JOIN venta_productos vp ON vp.venta_id = v.id
GROUP BY TO_CHAR(v.fecha, 'YYYY-MM')
ORDER BY mes ASC;

-- 1) Consulta inicial de la vista materializada
SELECT * FROM mv_ventas_por_mes;

-- 2) Insertar una venta nueva (con fecha actual) y un detalle
WITH nueva_venta AS (
    INSERT INTO ventas (cliente_id, metodo_pago_id, fecha)
    VALUES (1, 1, CURRENT_DATE)
    RETURNING id
)
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT
    nv.id,
    p.id,
    2,
    p.precio
FROM nueva_venta nv
CROSS JOIN LATERAL (
    SELECT id, precio
    FROM productos
    WHERE stock > 20
    LIMIT 1
) p;

-- 3) Volver a consultar SIN refrescar:
SELECT * FROM mv_ventas_por_mes;
-- ¿Cambió? NO. Una vista materializada almacena físicamente los resultados del momento
-- en que fue creada o refrescada por última vez, por lo que no refleja cambios nuevos
-- en las tablas base hasta ejecutar REFRESH.

-- 4) Refrescar la vista materializada y volver a consultar:
REFRESH MATERIALIZED VIEW mv_ventas_por_mes;

SELECT * FROM mv_ventas_por_mes;
-- Ahora sí aparece el mes actual con la nueva venta sumada.



-- ÍNDICES


-- Ejercicio 5: Listar los índices existentes en pg_indexes
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- ¿Qué columnas ya tienen índice y por qué?
-- Tienen índice automático todas las columnas definidas como PRIMARY KEY (el campo id
-- de cada tabla) y cualquier columna con restricción UNIQUE (como clientes.email).
-- PostgreSQL crea índices B-tree únicos automáticamente sobre PK y UNIQUE para poder
-- verificar de forma rápida que no se inserten valores duplicados. Las Foreign Keys
-- (cliente_id, proveedor_id, metodo_pago_id, venta_id, producto_id) no reciben índice
-- automático.


-- Ejercicio 6: Tabla prueba_indices con 1 millón de filas y comparación con EXPLAIN ANALYZE
DROP TABLE IF EXISTS prueba_indices;

CREATE TABLE prueba_indices AS
SELECT
    g AS id,
    (floor(random() * 10000) + 1)::INT AS cliente_id,
    (DATE '2020-01-01' + (floor(random() * 1800))::INT) AS fecha,
    ROUND((random() * 50000 + 100)::NUMERIC, 2) AS total
FROM generate_series(1, 1000000) AS g;

-- Búsqueda SIN índice:
EXPLAIN ANALYZE
SELECT *
FROM prueba_indices
WHERE cliente_id = 500;

-- Execution Time sin índice: 2808.774 ms

-- Crear índice sobre cliente_id:
CREATE INDEX idx_prueba_cliente_id ON prueba_indices(cliente_id);

-- Búsqueda CON índice:
EXPLAIN ANALYZE
SELECT *
FROM prueba_indices
WHERE cliente_id = 500;
-- Execution Time con índice: 70.519 ms

-- Eliminar la tabla de prueba al terminar:
DROP TABLE prueba_indices;


-- Ejercicio 7: Crear índices en minimercado y verificar en pg_indexes
CREATE INDEX idx_ventas_cliente_id ON ventas(cliente_id);
CREATE INDEX idx_venta_productos_producto_id ON venta_productos(producto_id);
CREATE INDEX idx_ventas_fecha ON ventas(fecha);

-- Verificación Ejercicio 7
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('ventas', 'venta_productos')
ORDER BY tablename, indexname;


-- FUNCIONES Y PROCEDIMIENTOS

-- Ejercicio 8: Función fn_total_gastado(p_cliente_id INT)
CREATE OR REPLACE FUNCTION fn_total_gastado(p_cliente_id INT)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0)
    INTO v_total
    FROM ventas v
    INNER JOIN venta_productos vp ON vp.venta_id = v.id
    WHERE v.cliente_id = p_cliente_id;

    RETURN v_total;
END;
$$;

-- Verificación Ejercicio 8: Listar todos los clientes con su total gastado, de mayor a menor
SELECT
    id,
    nombre,
    fn_total_gastado(id) AS total_gastado
FROM clientes
ORDER BY total_gastado DESC, nombre ASC;


-- Ejercicio 9: Procedimiento sp_aumentar_precios(p_proveedor_id INT, p_porcentaje NUMERIC)
CREATE OR REPLACE PROCEDURE sp_aumentar_precios(p_proveedor_id INT, p_porcentaje NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    v_actualizados INT;
BEGIN
    UPDATE productos
    SET precio = ROUND(precio * (1 + p_porcentaje / 100.0), 2)
    WHERE proveedor_id = p_proveedor_id;

    GET DIAGNOSTICS v_actualizados = ROW_COUNT;

    RAISE NOTICE 'Se actualizaron % productos del proveedor ID %.', v_actualizados, p_proveedor_id;
END;
$$;

-- Verificación Ejercicio 9a: Precios ANTES del aumento ("Lácteos del Valle")
SELECT p.id, p.nombre, p.precio, pr.nombre AS proveedor
FROM productos p
INNER JOIN proveedores pr ON p.proveedor_id = pr.id
WHERE pr.nombre = 'Lácteos del Valle'
ORDER BY p.id;

-- Ejecutar el aumento del 10 % para "Lácteos del Valle"
DO $$
DECLARE
    v_prov_id INT;
BEGIN
    SELECT id INTO v_prov_id
    FROM proveedores
    WHERE nombre = 'Lácteos del Valle';

    CALL sp_aumentar_precios(v_prov_id, 10);
END;
$$;

-- Verificación Ejercicio 9b: Precios DESPUÉS del aumento ("Lácteos del Valle")
SELECT p.id, p.nombre, p.precio, pr.nombre AS proveedor
FROM productos p
INNER JOIN proveedores pr ON p.proveedor_id = pr.id
WHERE pr.nombre = 'Lácteos del Valle'
ORDER BY p.id;



-- TRIGGERS


-- Ejercicio 10: Trigger trg_descontar_stock después de INSERT en venta_productos
CREATE OR REPLACE FUNCTION fn_descontar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.producto_id;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_descontar_stock ON venta_productos;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON venta_productos
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_stock();

-- 1) Stock ANTES de la venta (Leche Entera)
SELECT id, nombre, stock, precio
FROM productos
WHERE nombre = 'Leche Entera';

-- 2) Crear una venta nueva usando RETURNING id
INSERT INTO ventas (cliente_id, metodo_pago_id, fecha)
VALUES (1, 1, CURRENT_DATE)
RETURNING id;

-- 3) Agregar Leche Entera (2 unidades) a esa venta recién creada
INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
SELECT
    (SELECT MAX(id) FROM ventas),
    id,
    2,
    precio
FROM productos
WHERE nombre = 'Leche Entera';

-- 4) Stock DESPUÉS de la venta (Leche Entera: bajó en 2 unidades)
SELECT id, nombre, stock, precio
FROM productos
WHERE nombre = 'Leche Entera';


-- Ejercicio 11: Intentar agregar Jamón Cocido (stock = 0) a la venta
SELECT id, nombre, stock, precio
FROM productos
WHERE nombre = 'Jamón Cocido';


 INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
 SELECT
 (SELECT MAX(id) FROM ventas),
  id,
  1,
  precio
 FROM productos
 WHERE nombre = 'Jamón Cocido';

-- Verificación: comprobar que no se guardó la línea en venta_productos
SELECT vp.*
FROM venta_productos vp
INNER JOIN productos p ON vp.producto_id = p.id
WHERE p.nombre = 'Jamón Cocido'
  AND vp.venta_id = (SELECT MAX(id) FROM ventas);

-- Explicación:
-- ¿Qué pasa? PostgreSQL rechaza la operación con el error:
--   ERROR: new row for relation "productos" violates check constraint "productos_stock_check"
-- porque la columna stock de productos tiene la restricción CHECK (stock >= 0) y el trigger
-- trg_descontar_stock intenta restar 1 al stock 0, dejándolo en -1.
-- ¿Se guardó la línea en venta_productos? NO. En PostgreSQL, un trigger AFTER INSERT
-- corre dentro de la misma transacción atómica que el INSERT que lo dispara; al fallar el
-- UPDATE dentro del trigger, se revierte (ROLLBACK) toda la sentencia completa.