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

ROLLBACK;
