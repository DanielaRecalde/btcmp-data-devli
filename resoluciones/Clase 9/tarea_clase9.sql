
-- SEMANA 5 · CLASE 9 · TAREA — Crear tablas y consultar ventas
-- PARTE 1: Tabla de departamentos en venta/alquiler

CREATE TABLE apartments (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    address VARCHAR(100),
    city VARCHAR(50),
    postal_code VARCHAR(10),
    bedrooms INT,
    area_m2 NUMERIC(6,2),
    price NUMERIC(10,2),
    available BOOLEAN,
    published_date DATE
);

INSERT INTO apartments (name, address, city, postal_code, bedrooms, area_m2, price, available, published_date) VALUES
('Depto A', 'Av. Siempre Viva 123', 'Buenos Aires', 'C1000', 2, 55.50, 120000.00, TRUE, '2023-08-01'),
('Depto B', 'Calle Corrientes 1450', 'Buenos Aires', 'C1042', 1, 38.00, 85000.00, TRUE, '2023-08-03'),
('Depto C', 'Av. Santa Fe 2890', 'Buenos Aires', 'C1425', 3, 92.40, 210000.00, FALSE, '2023-08-05'),
('Depto D', 'Belgrano 412', 'Buenos Aires', 'C1092', 2, 58.00, 115000.00, TRUE, '2023-08-07'),
('Depto E', 'Av. Cabildo 1920', 'Buenos Aires', 'C1428', 4, 130.00, 290000.00, TRUE, '2023-08-09'),
('Depto F', 'Defensa 780', 'Buenos Aires', 'C1065', 1, 35.20, 78000.00, FALSE, '2023-08-11'),
('Depto G', 'Av. Colón 540', 'Córdoba', 'X5000', 2, 54.00, 95000.00, TRUE, '2023-08-02'),
('Depto H', 'Bv. Chacabuco 890', 'Córdoba', 'X5000', 3, 84.50, 145000.00, TRUE, '2023-08-04'),
('Depto I', 'Hipólito Yrigoyen 320', 'Córdoba', 'X5000', 1, 40.00, 68000.00, TRUE, '2023-08-06'),
('Depto J', 'Av. Vélez Sarsfield 1120', 'Córdoba', 'X5000', 2, 65.00, 110000.00, FALSE, '2023-08-08'),
('Depto K', 'San Jerónimo 215', 'Córdoba', 'X5000', 3, 95.00, 160000.00, TRUE, '2023-08-10'),
('Depto L', 'Rondeau 450', 'Córdoba', 'X5000', 2, 52.30, 89000.00, TRUE, '2023-08-12'),
('Depto M', 'Bv. Oroño 610', 'Rosario', 'S2000', 3, 98.00, 175000.00, TRUE, '2023-08-01'),
('Depto N', 'Calle Córdoba 1340', 'Rosario', 'S2000', 1, 36.50, 64000.00, TRUE, '2023-08-03'),
('Depto O', 'Av. Pellegrini 1850', 'Rosario', 'S2000', 2, 57.80, 102000.00, TRUE, '2023-08-05'),
('Depto P', 'San Martín 920', 'Rosario', 'S2000', 2, 68.00, 118000.00, FALSE, '2023-08-07'),
('Depto Q', 'Mendoza 1510', 'Rosario', 'S2000', 4, 125.00, 230000.00, TRUE, '2023-08-09'),
('Depto R', 'Urquiza 1105', 'Rosario', 'S2000', 1, 41.00, 71000.00, FALSE, '2023-08-11'),
('Depto S', 'Av. San Martín 1120', 'Mendoza', 'M5500', 2, 62.00, 105000.00, TRUE, '2023-08-02'),
('Depto T', 'Arístides Villanueva 340', 'Mendoza', 'M5500', 3, 88.00, 155000.00, TRUE, '2023-08-04'),
('Depto U', 'Calle Las Heras 510', 'Mendoza', 'M5500', 1, 39.50, 67000.00, FALSE, '2023-08-06'),
('Depto V', 'Av. Colón 430', 'Mendoza', 'M5500', 2, 56.20, 94000.00, TRUE, '2023-08-08'),
('Depto W', 'Sarmiento 680', 'Mendoza', 'M5500', 3, 91.00, 162000.00, TRUE, '2023-08-10'),
('Depto X', 'Av. Costanera 950', 'Corrientes', 'W3400', 3, 105.00, 180000.00, TRUE, '2023-08-01'),
('Depto Y', 'Junín 1240', 'Corrientes', 'W3400', 2, 53.00, 88000.00, TRUE, '2023-08-03'),
('Depto Z', 'Av. 3 de Abril 1620', 'Corrientes', 'W3400', 1, 37.00, 59000.00, TRUE, '2023-08-05'),
('Depto AA', 'Salta 740', 'Corrientes', 'W3400', 2, 64.50, 99000.00, FALSE, '2023-08-07'),
('Depto AB', 'San Juan 880', 'Corrientes', 'W3400', 3, 86.00, 140000.00, TRUE, '2023-08-09'),
('Depto AC', 'Av. Independencia 3450', 'Mar del Plata', 'B7600', 2, 59.00, 97000.00, TRUE, '2023-08-11'),
('Depto AD', 'Güemes 2610', 'Mar del Plata', 'B7600', 3, 89.50, 152000.00, FALSE, '2023-08-12'),
('Depto AE', 'Av. Colón 1890', 'Mar del Plata', 'B7600', 1, 34.80, 61000.00, TRUE, '2023-08-13'),
('Depto AF', 'Rivadavia 2310', 'Mar del Plata', 'B7600', 2, 61.00, 104000.00, TRUE, '2023-08-14');

-- Parte 1 · Ejercicio 1: Mostrar los departamentos disponibles, ordenados del más barato al más caro
SELECT *
FROM apartments
WHERE available = TRUE
ORDER BY price ASC;

-- Parte 1 · Ejercicio 2: Mostrar el precio promedio por ciudad
SELECT city, ROUND(AVG(price), 2) AS avg_price
FROM apartments
GROUP BY city;

-- Parte 1 · Ejercicio 3: Mostrar los departamentos con 2 o más habitaciones y menos de 60 m²
SELECT *
FROM apartments
WHERE bedrooms >= 2
  AND area_m2 < 60;


-- ============================================================================
-- PARTE 2: Ventas
-- ============================================================================

CREATE TABLE sales (
    id SERIAL PRIMARY KEY,
    product VARCHAR(50),
    category VARCHAR(30),
    price NUMERIC,
    quantity INT,
    sale_date DATE
);

INSERT INTO sales (product, category, price, quantity, sale_date) VALUES
('Mouse', 'Electronics', 15, 4, '2023-07-10'),
('Keyboard', 'Electronics', 30, 2, '2023-07-11'),
('Notebook', 'Stationery', 8, 10, '2023-07-12'),
('Pen', 'Stationery', 2, 25, '2023-07-13'),
('Headphones', 'Electronics', 40, 3, '2023-07-14'),
('Monitor', 'Electronics', 120, 1, '2023-07-15'),
('Desk Chair', 'Furniture', 85, 2, '2023-07-16'),
('Notebook Case', 'Accessories', 25, 3, '2023-07-17'),
('Printer Paper', 'Stationery', 6, 15, '2023-07-18'),
('USB Drive', 'Electronics', 12, 5, '2023-07-19'),
('Desk Lamp', 'Furniture', 35, 4, '2023-07-20'),
('Stapler', 'Stationery', 7, 6, '2023-07-21'),
('Calculator', 'Electronics', 20, 3, '2023-07-22'),
('Water Bottle', 'Accessories', 10, 8, '2023-07-23'),
('Laptop Stand', 'Accessories', 45, 2, '2023-07-24'),
('Office Desk', 'Furniture', 150, 1, '2023-07-25'),
('Whiteboard', 'Furniture', 60, 1, '2023-07-26'),
('Marker Set', 'Stationery', 5, 12, '2023-07-27'),
('Mouse Pad', 'Accessories', 8, 7, '2023-07-28'),
('Webcam', 'Electronics', 50, 2, '2023-07-29'),
('Smartphone', 'Electronics', 300, 1, '2023-07-30'),
('Notebook Pro', 'Electronics', 900, 1, '2023-07-31'),
('File Cabinet', 'Furniture', 120, 1, '2023-08-01'),
('Backpack', 'Accessories', 40, 3, '2023-08-02'),
('Binder', 'Stationery', 4, 20, '2023-08-03'),
('Headset Stand', 'Accessories', 15, 5, '2023-08-04'),
('Desk Organizer', 'Accessories', 12, 6, '2023-08-05'),
('Laptop Sleeve', 'Accessories', 30, 2, '2023-08-06'),
('Paper Clips', 'Stationery', 1, 50, '2023-08-07'),
('Surge Protector', 'Electronics', 25, 3, '2023-08-08'),
('Pen Holder', 'Accessories', 5, 10, '2023-08-09');

-- Parte 2 · Ejercicio 1: Mostrar todas las ventas de la categoría 'Electronics'
SELECT *
FROM sales
WHERE category = 'Electronics';

-- Parte 2 · Ejercicio 2: Calcular el total de ingresos por categoría (price * quantity)
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category;

-- Parte 2 · Ejercicio 3: Obtener la categoría con mayor ingreso total
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 1;

-- Parte 2 · Ejercicio 4: Mostrar todas las ventas donde el precio del producto sea mayor a 20
SELECT *
FROM sales
WHERE price > 20;

-- Parte 2 · Ejercicio 5: Calcular el total de unidades vendidas (SUM(quantity)) por cada producto
SELECT product, SUM(quantity) AS total_units
FROM sales
GROUP BY product;

-- Parte 2 · Ejercicio 6: Calcular el ingreso promedio por venta (AVG(price * quantity)) para cada producto
SELECT product, ROUND(AVG(price * quantity), 2) AS avg_revenue_per_sale
FROM sales
GROUP BY product;

-- Parte 2 · Ejercicio 7: Mostrar los 3 productos con mayor cantidad total vendida usando ORDER BY y LIMIT
SELECT product, SUM(quantity) AS total_units
FROM sales
GROUP BY product
ORDER BY total_units DESC
LIMIT 3;

-- Parte 2 · Ejercicio 8: Mostrar todas las ventas realizadas después del 12 de julio de 2023
SELECT *
FROM sales
WHERE sale_date > '2023-07-12';

-- Parte 2 · Ejercicio 9: Mostrar la categoría y el ingreso total para categorías con ingreso mayor a 50
SELECT category, SUM(price * quantity) AS total_revenue
FROM sales
GROUP BY category
HAVING SUM(price * quantity) > 50;

-- Parte 2 · Ejercicio 10: Mostrar todas las ventas donde el nombre del producto comience con la letra H
SELECT *
FROM sales
WHERE product LIKE 'H%';

-- Parte 2 · Ejercicio 11: Calcular la cantidad promedio de productos vendidos (AVG(quantity)) por categoría
SELECT category, ROUND(AVG(quantity), 2) AS avg_quantity
FROM sales
GROUP BY category;

-- Parte 2 · Ejercicio 12: Mostrar todas las ventas y calcular el ingreso por fila, ordenadas de mayor a menor
SELECT *, (price * quantity) AS row_revenue
FROM sales
ORDER BY row_revenue DESC;

-- Parte 2 · Ejercicio 13: Ventas de 'Electronics' donde la cantidad sea mayor a 2 y el precio menor a 40
SELECT *
FROM sales
WHERE category = 'Electronics'
  AND quantity > 2
  AND price < 40;