
-- SEMANA 6 · CLASE 11 · TAREA — Diseñar una base de datos transaccional
-- Caso elegido: 1. Biblioteca
-- Base de datos: biblioteca_db


-- 1. TABLA AUTORES


CREATE TABLE autores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(60) NOT NULL,
    fecha_nacimiento DATE
);


-- 2. TABLA LIBROS
-- Relación 1:N (autores -> libros):
-- Un autor puede escribir muchos libros, pero cada libro pertenece a un solo autor.

CREATE TABLE libros (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    anio_publicacion INT CHECK (anio_publicacion > 0),
    stock INT NOT NULL DEFAULT 1 CHECK (stock >= 0),
    autor_id INT NOT NULL REFERENCES autores(id)
);


-- 3. TABLA SOCIOS

CREATE TABLE socios (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    dni VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    fecha_alta DATE NOT NULL DEFAULT CURRENT_DATE
);



-- 4. TABLA CARNETS
-- Relación 1:1 (socios <-> carnets):
-- Cada socio tiene un solo carnet y cada carnet pertenece a un único socio.
-- La constraint UNIQUE sobre la FK socio_id garantiza la relación 1:1.

CREATE TABLE carnets (
    id SERIAL PRIMARY KEY,
    numero_carnet VARCHAR(20) UNIQUE NOT NULL,
    fecha_emision DATE NOT NULL DEFAULT CURRENT_DATE,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    socio_id INT UNIQUE NOT NULL REFERENCES socios(id)
);



-- 5. TABLA PRESTAMOS
-- Relación 1:N (socios -> prestamos):
-- Un socio puede tener muchos préstamos, pero cada préstamo es de un solo socio.

CREATE TABLE prestamos (
    id SERIAL PRIMARY KEY,
    fecha_prestamo DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_devolucion DATE,
    estado VARCHAR(20) NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'devuelto', 'vencido')),
    socio_id INT NOT NULL REFERENCES socios(id)
);



-- 6. TABLA INTERMEDIA PRESTAMO_LIBROS
-- Relación N:N (prestamos <-> libros mediante prestamo_libros):
-- Un préstamo puede incluir varios libros y un libro puede estar en varios
-- préstamos. La PK compuesta evita repetir el mismo libro dentro de un préstamo.

CREATE TABLE prestamo_libros (
    prestamo_id INT NOT NULL REFERENCES prestamos(id),
    libro_id INT NOT NULL REFERENCES libros(id),
    cantidad INT NOT NULL DEFAULT 1 CHECK (cantidad > 0),
    PRIMARY KEY (prestamo_id, libro_id)
);


-- ============================================================================
-- INSERCIÓN DE DATOS (mínimo 3 filas por tabla)
-- ============================================================================

-- Autores (3 filas)
INSERT INTO autores (nombre, nacionalidad, fecha_nacimiento) VALUES
('Jorge Luis Borges', 'Argentina', '1899-08-24'),
('Julio Cortázar', 'Argentina', '1914-08-26'),
('Gabriel García Márquez', 'Colombia', '1927-03-06');

-- Libros (4 filas)
INSERT INTO libros (titulo, isbn, anio_publicacion, stock, autor_id) VALUES
('Ficciones', '978-9500400848', 1944, 5, 1),
('El Aleph', '978-9500427586', 1949, 3, 1),
('Rayuela', '978-8420431321', 1963, 4, 2),
('Cien años de soledad', '978-0307474728', 1967, 6, 3);

-- Socios (3 filas)
INSERT INTO socios (nombre, dni, email, fecha_alta) VALUES
('Lucía Fernández', '38451209', 'lucia.fernandez@email.com', '2026-01-15'),
('Mateo González', '40129874', 'mateo.gonzalez@email.com', '2026-03-10'),
('Valentina Ruiz', '41987654', 'valentina.ruiz@email.com', '2026-05-22');

-- Carnets (3 filas — 1:1 con socios)
INSERT INTO carnets (numero_carnet, fecha_emision, activo, socio_id) VALUES
('CARNET-001', '2026-01-15', TRUE, 1),
('CARNET-002', '2026-03-10', TRUE, 2),
('CARNET-003', '2026-05-22', FALSE, 3);

-- Préstamos (3 filas — 1:N con socios)
INSERT INTO prestamos (fecha_prestamo, fecha_devolucion, estado, socio_id) VALUES
('2026-11-01', '2026-11-15', 'devuelto', 1),
('2026-11-20', NULL, 'activo', 1),
('2026-11-25', NULL, 'activo', 2);

-- Detalle de libros por préstamo (4 filas — N:N entre prestamos y libros)
INSERT INTO prestamo_libros (prestamo_id, libro_id, cantidad) VALUES
(1, 1, 1),
(1, 3, 1),
(2, 4, 2),
(3, 1, 1);