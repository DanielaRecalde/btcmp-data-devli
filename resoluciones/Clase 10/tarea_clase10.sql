
-- SEMANA 5 · CLASE 10 · TAREA — Relaciones con foreign keys


-- 1. RELACIÓN UNO A UNO (1:1): conductores <-> vehiculos
-- Cada conductor tiene un único vehículo asignado y cada vehículo
-- pertenece a un solo conductor. Se garantiza agregando UNIQUE en la FK
-- conductor_id dentro de la tabla vehiculos.


CREATE TABLE conductores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    licencia VARCHAR(30) UNIQUE NOT NULL,
    fecha_ingreso DATE NOT NULL
);

CREATE TABLE vehiculos (
    id SERIAL PRIMARY KEY,
    patente VARCHAR(15) UNIQUE NOT NULL,
    modelo VARCHAR(60) NOT NULL,
    conductor_id INT UNIQUE NOT NULL REFERENCES conductores(id)
);


-- ============================================================================
-- 2. RELACIÓN UNO A MUCHOS (1:N): profesores -> clases
-- Explicación: Un profesor puede dictar múltiples clases, pero cada clase
-- corresponde a un único profesor obligatorio (FK profesor_id NOT NULL).
-- ============================================================================

CREATE TABLE profesores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(60) NOT NULL,
    fecha_contratacion DATE NOT NULL
);

CREATE TABLE clases (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    horario VARCHAR(50) NOT NULL,
    profesor_id INT NOT NULL REFERENCES profesores(id)
);


-- ============================================================================
-- 3. RELACIÓN MUCHOS A MUCHOS (N:N): pacientes <-> enfermedades
-- Explicación: Un paciente puede tener varias enfermedades y una misma
-- enfermedad puede afectar a muchos pacientes. Se resuelve mediante la tabla
-- intermedia pacientes_enfermedades con clave primaria compuesta para impedir
-- diagnósticos duplicados del mismo par paciente-enfermedad.
-- ============================================================================

CREATE TABLE pacientes (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    telefono VARCHAR(30)
);

CREATE TABLE enfermedades (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    descripcion TEXT,
    nivel_gravedad VARCHAR(20) NOT NULL CHECK (nivel_gravedad IN ('leve', 'moderada', 'grave'))
);

CREATE TABLE pacientes_enfermedades (
    paciente_id INT NOT NULL REFERENCES pacientes(id),
    enfermedad_id INT NOT NULL REFERENCES enfermedades(id),
    fecha_diagnostico DATE NOT NULL,
    PRIMARY KEY (paciente_id, enfermedad_id)
);


-- ============================================================================
-- INSERCIÓN DE DATOS DE PRUEBA (2 a 3 filas por tabla)
-- ============================================================================

-- Conductores
INSERT INTO conductores (nombre, licencia, fecha_ingreso) VALUES
('Martín Gómez', 'LIC-10452', '2021-04-12'),
('Laura Fernández', 'LIC-20891', '2022-08-03'),
('Diego Pérez', 'LIC-30914', '2023-01-20');

-- Vehículos (cada uno asignado a un conductor distinto)
INSERT INTO vehiculos (patente, modelo, conductor_id) VALUES
('AE 412 KM', 'Toyota Hilux', 1),
('AF 890 LP', 'Ford Ranger', 2),
('AG 123 QR', 'Volkswagen Amarok', 3);

-- Profesores
INSERT INTO profesores (nombre, especialidad, fecha_contratacion) VALUES
('Carlos Méndez', 'Bases de Datos', '2020-03-01'),
('Sofía Rossi', 'Ingeniería de Software', '2021-07-15');

-- Clases (Carlos dicta 2 clases y Sofía dicta 1)
INSERT INTO clases (nombre, horario, profesor_id) VALUES
('SQL y Modelado Relacional', 'Lunes 18:00 - 20:00', 1),
('Administración de PostgreSQL', 'Miércoles 18:00 - 20:00', 1),
('Arquitectura Cloud', 'Viernes 19:00 - 21:00', 2);

-- Pacientes
INSERT INTO pacientes (nombre, fecha_nacimiento, telefono) VALUES
('Ana Torres', '1992-05-14', '3794-112233'),
('Lucas Benítez', '1985-11-30', '3794-445566'),
('Valentina Silva', '1998-02-09', '3794-778899');

-- Enfermedades
INSERT INTO enfermedades (nombre, descripcion, nivel_gravedad) VALUES
('Gripe estacional', 'Infección viral respiratoria aguda', 'leve'),
('Hipertensión arterial', 'Presión arterial elevada de forma crónica', 'moderada'),
('Neumonía bacteriana', 'Inflamación pulmonar que requiere seguimiento clínico', 'grave');

-- Relación pacientes_enfermedades
INSERT INTO pacientes_enfermedades (paciente_id, enfermedad_id, fecha_diagnostico) VALUES
(1, 1, '2026-07-10'),
(1, 2, '2025-11-18'),
(2, 2, '2024-09-05'),
(3, 3, '2026-08-22');



-- PRUEBA DE CONSTRAINT (1:1): Intentar asignar un segundo vehículo al mismo conductor


-- Al ejecutar la siguiente sentencia sin comentar, PostgreSQL rechaza la inserción
-- porque conductor_id = 1 ya tiene un vehículo asignado y la columna es UNIQUE:

--INSERT INTO vehiculos (patente, modelo, conductor_id)
--VALUES ('AG 999 ZZ', 'Renault Kangoo', 1);

-- Error devuelto por PostgreSQL:
-- ERROR:  duplicate key value violates unique constraint "vehiculos_conductor_id_key"
-- DETAIL:  Key (conductor_id)=(1) already exists.