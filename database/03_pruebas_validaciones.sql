-- =====================================================================
-- Pruebas de las validaciones del modelo físico
-- Ejecutar después de 01_esquema.sql y 02_datos_prueba.sql:
--   psql -d tutorias -f database/03_pruebas_validaciones.sql
-- Cada prueba intenta una operación inválida y debe terminar con "OK".
-- Todo se ejecuta dentro de una transacción que se deshace al final.
-- =====================================================================
BEGIN;

CREATE FUNCTION pg_temp.esperar_error(prueba TEXT, sentencia TEXT) RETURNS TEXT AS $$
BEGIN
    EXECUTE sentencia;
    RETURN 'FALLA  ' || prueba || ' (la base de datos aceptó la operación)';
EXCEPTION WHEN OTHERS THEN
    RETURN 'OK     ' || prueba || ' -> ' || SQLERRM;
END;
$$ LANGUAGE plpgsql;

SELECT pg_temp.esperar_error('PB-01 Cruce de horarios del mismo docente',
  $q$INSERT INTO horario_atencion (docente_id, dia_semana, hora_inicio, hora_fin, lugar)
     VALUES (2, 1, '12:00', '14:00', 'Oficina 204')$q$);

SELECT pg_temp.esperar_error('PB-02 Hora de fin anterior a la de inicio',
  $q$INSERT INTO horario_atencion (docente_id, dia_semana, hora_inicio, hora_fin, lugar)
     VALUES (2, 2, '10:00', '09:00', 'Oficina 204')$q$);

SELECT pg_temp.esperar_error('PB-03 Horario asignado a un estudiante',
  $q$INSERT INTO horario_atencion (docente_id, dia_semana, hora_inicio, hora_fin, lugar)
     VALUES (4, 2, '10:00', '11:00', 'Oficina 204')$q$);

SELECT pg_temp.esperar_error('PB-04 Reserva duplicada del mismo estudiante',
  $q$INSERT INTO tutoria (horario_id, estudiante_id, fecha, tema)
     VALUES (1, 4, '2027-01-11', 'Otra duda')$q$);

SELECT pg_temp.esperar_error('PB-05 Fecha que no coincide con el día del horario',
  $q$INSERT INTO tutoria (horario_id, estudiante_id, fecha, tema)
     VALUES (1, 6, '2027-01-12', 'Duda')$q$);

-- Se llena el cupo del lunes 11 (cupo 4: ya hay 2 activas, se agregan 2)
INSERT INTO tutoria (horario_id, estudiante_id, fecha, tema) VALUES
 (1, 6, '2027-01-11', 'Duda A'), (1, 7, '2027-01-11', 'Duda B');
INSERT INTO usuario (nombres, apellidos, correo, contrasena_hash, rol)
VALUES ('Extra', 'Estudiante', 'extra.est@epn.edu.ec', 'x', 'ESTUDIANTE');
SELECT pg_temp.esperar_error('PB-06 Exceso de cupo',
  $q$INSERT INTO tutoria (horario_id, estudiante_id, fecha, tema)
     VALUES (1, (SELECT id FROM usuario WHERE correo = 'extra.est@epn.edu.ec'), '2027-01-11', 'Duda')$q$);

-- Cruce del estudiante: horario nuevo del docente 3 el lunes 11:30-12:30 y el estudiante 4 ya tiene el de 11:00-13:00
INSERT INTO horario_atencion (docente_id, dia_semana, hora_inicio, hora_fin, lugar)
VALUES (3, 1, '11:30', '12:30', 'Oficina 110');
SELECT pg_temp.esperar_error('PB-07 Estudiante con dos tutorías que se cruzan',
  $q$INSERT INTO tutoria (horario_id, estudiante_id, fecha, tema)
     VALUES ((SELECT max(id) FROM horario_atencion), 4, '2027-01-11', 'Duda')$q$);

ROLLBACK;
