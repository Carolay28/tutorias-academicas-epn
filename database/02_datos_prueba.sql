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

