-- ========================================
-- CREAR Y USAR BASE DE DATOS
-- ========================================
CREATE DATABASE IF NOT EXISTS fiesta_db;
USE fiesta_db;

-- ========================================
-- ELIMINAR TABLAS SI YA EXISTEN	
-- ========================================
DROP TABLE IF EXISTS Asistentes;
DROP TABLE IF EXISTS Confirmaciones;
DROP TABLE IF EXISTS Invitados;
DROP TABLE IF EXISTS Personas;

-- ========================================
-- CREACIÓN DE TABLAS
-- ========================================
CREATE TABLE Personas (
    id_persona INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50),
    apellido VARCHAR(50)
);

CREATE TABLE Invitados (
    id_invitado INT AUTO_INCREMENT PRIMARY KEY,
    id_persona INT,
    fecha_invitacion DATETIME,
    metodo_invitacion VARCHAR(50),
    FOREIGN KEY (id_persona) REFERENCES Personas(id_persona)
);

CREATE TABLE Confirmaciones (
    id_confirmacion INT AUTO_INCREMENT PRIMARY KEY,
    id_invitado INT,
    fecha_confirmacion DATETIME,
    confirmado BOOLEAN,
    FOREIGN KEY (id_invitado) REFERENCES Invitados(id_invitado)
);

CREATE TABLE Asistentes (
    id_asistente INT AUTO_INCREMENT PRIMARY KEY,
    id_persona INT,
    fecha_asistencia DATE,
    hora_asistencia TIME,
    FOREIGN KEY (id_persona) REFERENCES Personas(id_persona)
);

-- ========================================
-- INSERTANDO DATOS DE EJEMPLO COMPLETOS
-- ========================================

-- Personas
INSERT INTO Personas (nombre, apellido) VALUES
('Luis', 'Ramirez'),
('Ana', 'Perez'),
('Carlos', 'Gomez'),
('Maria', 'Lopez'),
('Jorge', 'Hernandez'),
('Lucia', 'Torres'),
('Pedro', 'Martinez'),
('Sofia', 'Gutierrez'),
('Raul', 'Castro'),
('Valeria', 'Diaz');

-- Invitados (todas las personas invitadas)
INSERT INTO Invitados (id_persona, fecha_invitacion, metodo_invitacion) VALUES
(1, '2025-08-01 18:30:00', 'Correo electronico'),
(2, '2025-08-01 19:00:00', 'WhatsApp'),
(3, '2025-08-02 12:00:00', 'Llamada telefonica'),
(4, '2025-08-02 12:00:00', 'Correo electronico'),
(5, '2025-08-03 14:30:00', 'SMS'),
(6, '2025-08-03 15:00:00', 'WhatsApp'),
(7, '2025-08-04 17:00:00', 'Correo electronico'),
(8, '2025-08-04 17:15:00', 'Llamada telefonica'),
(9, '2025-08-05 10:00:00', 'Correo electronico'),
(10, '2025-08-05 10:30:00', 'WhatsApp');

-- Confirmaciones (completando para todos los invitados)
INSERT INTO Confirmaciones (id_invitado, fecha_confirmacion, confirmado) VALUES
(1, '2025-08-02 09:00:00', TRUE),
(2, '2025-08-02 10:00:00', FALSE),
(3, '2025-08-03 15:00:00', TRUE),
(4, '2025-08-03 15:05:00', TRUE),
(5, '2025-08-04 09:10:00', FALSE),
(6, '2025-08-04 12:20:00', TRUE),
(7, '2025-08-05 08:30:00', TRUE),
(8, '2025-08-05 09:00:00', FALSE),
(9, '2025-08-06 10:00:00', TRUE),
(10, '2025-08-06 10:15:00', TRUE);

-- Asistentes (quienes realmente asistieron)
INSERT INTO Asistentes (id_persona, fecha_asistencia, hora_asistencia) VALUES
(1, '2025-08-05', '20:10:00'),
(3, '2025-08-05', '20:30:00'),
(4, '2025-08-05', '20:45:00'),
(6, '2025-08-05', '21:00:00'),
(7, '2025-08-05', '21:10:00'),
(10, '2025-08-05', '21:30:00'),
(9, '2025-08-05', '21:15:00'); -- agregamos a Raul que también asistió

-- ========================================
-- CONSULTAS
-- ========================================

-- 1. Invitados confirmados y asistentes
SELECT p.id_persona, p.nombre, p.apellido, c.confirmado, a.fecha_asistencia
FROM Personas p
INNER JOIN Invitados i ON p.id_persona = i.id_persona
INNER JOIN Confirmaciones c ON i.id_invitado = c.id_invitado
INNER JOIN Asistentes a ON p.id_persona = a.id_persona
WHERE c.confirmado = 1;

-- 2. Todas las personas invitadas (asistan o no)
SELECT p.id_persona, p.nombre, p.apellido, i.fecha_invitacion, i.metodo_invitacion
FROM Personas p
INNER JOIN Invitados i ON p.id_persona = i.id_persona;

-- 3. Personas que asistieron a la fiesta
SELECT p.id_persona, p.nombre, p.apellido, a.fecha_asistencia, TIME(a.hora_asistencia) AS hora
FROM Personas p
INNER JOIN Asistentes a ON p.id_persona = a.id_persona;

-- 4. Personas que están en invitados o asistentes (o en ambas)
SELECT p.id_persona, p.nombre, p.apellido, i.id_invitado, a.id_asistente
FROM Personas p
LEFT JOIN Invitados i ON p.id_persona = i.id_persona
LEFT JOIN Asistentes a ON p.id_persona = a.id_persona;

-- 5. CROSS JOIN: todas las combinaciones con métodos de invitación
SELECT p.id_persona, p.nombre, p.apellido, m.metodo
FROM Personas p
CROSS JOIN (
   SELECT DISTINCT metodo_invitacion AS metodo FROM Invitados
) m;

-- 6. Invitados que no asistieron
SELECT p.id_persona, p.nombre, p.apellido, i.fecha_invitacion
FROM Personas p
LEFT JOIN Invitados i ON p.id_persona = i.id_persona
LEFT JOIN Asistentes a ON p.id_persona = a.id_persona
WHERE a.id_asistente IS NULL;

-- 7. SELF JOIN: invitados que recibieron invitación el mismo día
SELECT i1.id_invitado AS invitado1, i2.id_invitado AS invitado2, DATE(i1.fecha_invitacion) AS fecha
FROM Invitados i1
INNER JOIN Invitados i2 
  ON DATE(i1.fecha_invitacion) = DATE(i2.fecha_invitacion)
 AND i1.id_invitado < i2.id_invitado;

-- 8. LEFT JOIN (Personas + Invitados + Asistentes)
SELECT p.id_persona, p.nombre, i.fecha_invitacion, a.fecha_asistencia
FROM Personas p
LEFT JOIN Invitados i ON p.id_persona = i.id_persona
LEFT JOIN Asistentes a ON p.id_persona = a.id_persona;

-- 9. RIGHT JOIN (Invitados + Asistentes + Personas)
SELECT p.id_persona, p.nombre, i.fecha_invitacion, a.fecha_asistencia
FROM Invitados i
RIGHT JOIN Personas p ON p.id_persona = i.id_persona
RIGHT JOIN Asistentes a ON p.id_persona = a.id_persona;

-- 10. FULL OUTER JOIN simulado con UNION
SELECT p.id_persona, p.nombre, i.id_invitado AS registro, i.fecha_invitacion AS fecha
FROM Personas p
LEFT JOIN Invitados i ON p.id_persona = i.id_persona
UNION
SELECT p.id_persona, p.nombre, a.id_asistente AS registro, a.fecha_asistencia AS fecha
FROM Personas p
LEFT JOIN Asistentes a ON p.id_persona = a.id_persona;

-- 11. LEFT JOIN EXCLUSIVO: invitados que no asistieron
SELECT p.id_persona, p.nombre, i.fecha_invitacion
FROM Personas p
LEFT JOIN Invitados i ON p.id_persona = i.id_persona
LEFT JOIN Asistentes a ON p.id_persona = a.id_persona
WHERE a.id_asistente IS NULL;

-- 12. Funciones de fecha y hora
-- Fecha de confirmación
SELECT id_confirmacion, DATE(fecha_confirmacion) AS solo_fecha
FROM Confirmaciones;

-- Hora de asistencia
SELECT id_asistente, TIME(hora_asistencia) AS solo_hora
FROM Asistentes;

-- Año de la invitación
SELECT id_invitado, YEAR(fecha_invitacion) AS anio
FROM Invitados;

-- Fecha y hora completa (ya es DATETIME)
SELECT id_confirmacion, fecha_confirmacion AS fecha_y_hora
FROM Confirmaciones;
