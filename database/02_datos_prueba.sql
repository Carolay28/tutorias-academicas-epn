-- =====================================================================
-- Datos de prueba ficticios (no corresponden a personas reales)
-- Ejecutar después de 01_esquema.sql:  psql -d tutorias -f database/02_datos_prueba.sql
-- Contraseña de todos los usuarios de prueba: Prueba2026*
-- El hash se genera con bcrypt (extensión pgcrypto), el mismo formato que usará el backend.
-- =====================================================================
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO usuario (nombres, apellidos, correo, contrasena_hash, rol) VALUES
 ('Ana',     'Administradora', 'admin.tutorias@epn.edu.ec', crypt('Prueba2026*', gen_salt('bf')), 'ADMINISTRADOR'), -- 1
 ('Diego',   'Docente Uno',    'diego.docente@epn.edu.ec',  crypt('Prueba2026*', gen_salt('bf')), 'DOCENTE'),       -- 2
 ('Daniela', 'Docente Dos',    'daniela.docente@epn.edu.ec',crypt('Prueba2026*', gen_salt('bf')), 'DOCENTE'),       -- 3
 ('Esteban', 'Estudiante Uno', 'esteban.est@epn.edu.ec',    crypt('Prueba2026*', gen_salt('bf')), 'ESTUDIANTE'),    -- 4
 ('Elena',   'Estudiante Dos', 'elena.est@epn.edu.ec',      crypt('Prueba2026*', gen_salt('bf')), 'ESTUDIANTE'),    -- 5
 ('Emilio',  'Estudiante Tres','emilio.est@epn.edu.ec',     crypt('Prueba2026*', gen_salt('bf')), 'ESTUDIANTE'),    -- 6
 ('Eva',     'Estudiante Cuatro','eva.est@epn.edu.ec',      crypt('Prueba2026*', gen_salt('bf')), 'ESTUDIANTE');    -- 7

INSERT INTO asignatura (codigo, nombre) VALUES
 ('ICCD512', 'Ingeniería de Software I'),   -- 1
 ('ICCD412', 'Bases de Datos'),             -- 2
 ('ICCD322', 'Estructuras de Datos');       -- 3

INSERT INTO docente_asignatura VALUES (2, 1), (2, 2), (3, 3);

-- Horarios tomados de los ejemplos de las entrevistas (D1 y D2)
INSERT INTO horario_atencion (docente_id, dia_semana, hora_inicio, hora_fin, modalidad, lugar, cupo_maximo) VALUES
 (2, 1, '11:00', '13:00', 'PRESENCIAL', 'Edificio de Sistemas, oficina 204', 4),          -- 1: lunes
 (3, 3, '11:00', '13:00', 'PRESENCIAL', 'Edificio de Sistemas, oficina 110', 5),          -- 2: miércoles
 (3, 4, '09:00', '11:00', 'VIRTUAL',    'https://teams.microsoft.com/l/meetup-join/ejemplo', 5); -- 3: jueves

