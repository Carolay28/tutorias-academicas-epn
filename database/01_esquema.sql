-- =====================================================================
-- Sistema de Gestión de Tutorías Académicas Docentes (Grupo 1, ICCD512)
-- Modelo físico de la base de datos
-- Motor: PostgreSQL 16
-- Ejecutar sobre una base vacía:  psql -d tutorias -f database/01_esquema.sql
-- =====================================================================

-- Extensión necesaria para la restricción de exclusión (cruce de horarios)
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- ---------------------------------------------------------------------
-- Tipos enumerados
-- ---------------------------------------------------------------------
CREATE TYPE rol_usuario      AS ENUM ('ADMINISTRADOR', 'DOCENTE', 'ESTUDIANTE');
CREATE TYPE modalidad_tutoria AS ENUM ('PRESENCIAL', 'VIRTUAL');
CREATE TYPE estado_tutoria   AS ENUM ('PENDIENTE', 'APROBADA', 'FINALIZADA', 'CANCELADA');
CREATE TYPE accion_historial AS ENUM ('CREACION', 'APROBACION', 'RECHAZO', 'REPROGRAMACION',
                                      'CANCELACION', 'FINALIZACION');

-- Rango de horas del día (PostgreSQL no trae un rango de tipo TIME)
CREATE TYPE rango_hora AS RANGE (subtype = time);

-- ---------------------------------------------------------------------
-- Tabla: usuario
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id               SERIAL        PRIMARY KEY,
    nombres          VARCHAR(80)   NOT NULL,
    apellidos        VARCHAR(80)   NOT NULL,
    correo           VARCHAR(120)  NOT NULL,
    contrasena_hash  VARCHAR(255)  NOT NULL,
    rol              rol_usuario   NOT NULL,
    activo           BOOLEAN       NOT NULL DEFAULT TRUE,
    ultimo_acceso    TIMESTAMP,                       -- para el aviso de cambios (RF-19)
    fecha_creacion   TIMESTAMP     NOT NULL DEFAULT now(),
    CONSTRAINT uq_usuario_correo  UNIQUE (correo),
    CONSTRAINT ck_usuario_correo  CHECK (correo ~* '^[A-Za-z0-9._%+-]+@epn\.edu\.ec$')
);

-- ---------------------------------------------------------------------
-- Tabla: asignatura (catálogo administrado por el Administrador)
-- ---------------------------------------------------------------------
CREATE TABLE asignatura (
    id      SERIAL        PRIMARY KEY,
    codigo  VARCHAR(10)   NOT NULL,
    nombre  VARCHAR(120)  NOT NULL,
    activo  BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_asignatura_codigo UNIQUE (codigo)
);

-- ---------------------------------------------------------------------
-- Tabla: docente_asignatura (relación N:M entre docentes y asignaturas)
-- ---------------------------------------------------------------------
CREATE TABLE docente_asignatura (
    docente_id     INTEGER NOT NULL REFERENCES usuario(id)    ON DELETE CASCADE,
    asignatura_id  INTEGER NOT NULL REFERENCES asignatura(id) ON DELETE CASCADE,
    PRIMARY KEY (docente_id, asignatura_id)
);

-- ---------------------------------------------------------------------
-- Tabla: horario_atencion (franja semanal en la que atiende un docente)
-- ---------------------------------------------------------------------
CREATE TABLE horario_atencion (
    id              SERIAL             PRIMARY KEY,
    docente_id      INTEGER            NOT NULL REFERENCES usuario(id),
    dia_semana      SMALLINT           NOT NULL,           -- 1 = lunes ... 7 = domingo (ISO)
    hora_inicio     TIME               NOT NULL,
    hora_fin        TIME               NOT NULL,
    modalidad       modalidad_tutoria  NOT NULL DEFAULT 'PRESENCIAL',
    lugar           VARCHAR(200)       NOT NULL,           -- oficina/aula o enlace de la reunión
    cupo_maximo     SMALLINT           NOT NULL DEFAULT 4,
    activo          BOOLEAN            NOT NULL DEFAULT TRUE,
    fecha_creacion  TIMESTAMP          NOT NULL DEFAULT now(),
    CONSTRAINT ck_horario_dia    CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT ck_horario_horas  CHECK (hora_fin > hora_inicio),
    CONSTRAINT ck_horario_cupo   CHECK (cupo_maximo BETWEEN 1 AND 10),
    -- RN-01: un docente no puede tener dos horarios activos que se crucen el mismo día
    CONSTRAINT ex_horario_cruce EXCLUDE USING gist (
        docente_id WITH =,
        dia_semana WITH =,
        rango_hora(hora_inicio, hora_fin) WITH &&
    ) WHERE (activo)
);

-- ---------------------------------------------------------------------
-- Tabla: tutoria (solicitud de un estudiante para un horario y una fecha)
-- ---------------------------------------------------------------------
CREATE TABLE tutoria (
    id                   SERIAL          PRIMARY KEY,
    horario_id           INTEGER         NOT NULL REFERENCES horario_atencion(id),
    estudiante_id        INTEGER         NOT NULL REFERENCES usuario(id),
    asignatura_id        INTEGER         REFERENCES asignatura(id),
    fecha                DATE            NOT NULL,
    tema                 VARCHAR(300)    NOT NULL,
    estado               estado_tutoria  NOT NULL DEFAULT 'PENDIENTE',
    motivo_cancelacion   VARCHAR(300),
    fecha_creacion       TIMESTAMP       NOT NULL DEFAULT now(),
    fecha_actualizacion  TIMESTAMP       NOT NULL DEFAULT now(),
    CONSTRAINT ck_tutoria_motivo CHECK (estado <> 'CANCELADA' OR motivo_cancelacion IS NOT NULL)
);

-- RN-02: un estudiante no puede tener dos solicitudes activas en el mismo horario y fecha
CREATE UNIQUE INDEX uq_tutoria_activa_estudiante
    ON tutoria (horario_id, fecha, estudiante_id)
    WHERE estado IN ('PENDIENTE', 'APROBADA');

CREATE INDEX ix_tutoria_horario_fecha ON tutoria (horario_id, fecha);
CREATE INDEX ix_tutoria_estudiante    ON tutoria (estudiante_id);

-- ---------------------------------------------------------------------
-- Tabla: historial_estado (bitácora de cada cambio de una tutoría)
-- ---------------------------------------------------------------------
CREATE TABLE historial_estado (
    id               SERIAL            PRIMARY KEY,
    tutoria_id       INTEGER           NOT NULL REFERENCES tutoria(id) ON DELETE CASCADE,
    usuario_id       INTEGER           NOT NULL REFERENCES usuario(id),
    accion           accion_historial  NOT NULL,
    estado_anterior  estado_tutoria,
    estado_nuevo     estado_tutoria    NOT NULL,
    observacion      VARCHAR(300),
    fecha_cambio     TIMESTAMP         NOT NULL DEFAULT now()
);

CREATE INDEX ix_historial_tutoria ON historial_estado (tutoria_id, fecha_cambio);

-- =====================================================================
-- Funciones y disparadores (validaciones que la base de datos garantiza)
-- =====================================================================

-- Valida que el dueño de un horario de atención tenga rol DOCENTE
CREATE FUNCTION fn_validar_horario() RETURNS trigger AS $$
BEGIN
    IF (SELECT rol FROM usuario WHERE id = NEW.docente_id) <> 'DOCENTE' THEN
        RAISE EXCEPTION 'El usuario % no tiene rol DOCENTE', NEW.docente_id
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_horario
    BEFORE INSERT OR UPDATE OF docente_id ON horario_atencion
    FOR EACH ROW EXECUTE FUNCTION fn_validar_horario();

-- Valida una tutoría al crearla o al cambiar su horario, fecha o estado
CREATE FUNCTION fn_validar_tutoria() RETURNS trigger AS $$
DECLARE
    h          horario_atencion%ROWTYPE;
    ocupados   INTEGER;
BEGIN
    -- Bloquea la fila del horario para que dos reservas simultáneas no superen el cupo
    SELECT * INTO h FROM horario_atencion WHERE id = NEW.horario_id FOR UPDATE;

    IF (SELECT rol FROM usuario WHERE id = NEW.estudiante_id) <> 'ESTUDIANTE' THEN
        RAISE EXCEPTION 'El usuario % no tiene rol ESTUDIANTE', NEW.estudiante_id
            USING ERRCODE = 'check_violation';
    END IF;

    -- Transiciones de estado permitidas (RN-06)
    IF TG_OP = 'UPDATE' AND NEW.estado IS DISTINCT FROM OLD.estado THEN
        IF NOT (
            (OLD.estado = 'PENDIENTE' AND NEW.estado IN ('APROBADA', 'CANCELADA')) OR
            (OLD.estado = 'APROBADA'  AND NEW.estado IN ('PENDIENTE', 'FINALIZADA', 'CANCELADA'))
        ) THEN
            RAISE EXCEPTION 'Transición de estado no permitida: % -> %', OLD.estado, NEW.estado
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    -- Solo se validan cupo y cruces cuando la tutoría queda activa y cambia algo relevante
    IF NEW.estado IN ('PENDIENTE', 'APROBADA') AND (
           TG_OP = 'INSERT'
           OR NEW.horario_id IS DISTINCT FROM OLD.horario_id
           OR NEW.fecha      IS DISTINCT FROM OLD.fecha
           OR OLD.estado NOT IN ('PENDIENTE', 'APROBADA')) THEN

        IF NOT h.activo THEN
            RAISE EXCEPTION 'El horario % no está activo', h.id USING ERRCODE = 'check_violation';
        END IF;

        -- RN-04: la fecha debe caer en el día de la semana del horario
        IF EXTRACT(ISODOW FROM NEW.fecha) <> h.dia_semana THEN
            RAISE EXCEPTION 'La fecha % no corresponde al día % del horario', NEW.fecha, h.dia_semana
                USING ERRCODE = 'check_violation';
        END IF;

        -- RN-03: no superar el cupo máximo del horario en esa fecha
        SELECT count(*) INTO ocupados
          FROM tutoria
         WHERE horario_id = NEW.horario_id
           AND fecha = NEW.fecha
           AND estado IN ('PENDIENTE', 'APROBADA')
           AND id <> COALESCE(NEW.id, -1);
        IF ocupados >= h.cupo_maximo THEN
            RAISE EXCEPTION 'Cupo lleno: el horario % ya tiene % de % cupos el %',
                h.id, ocupados, h.cupo_maximo, NEW.fecha USING ERRCODE = 'check_violation';
        END IF;

        -- RN-05: el estudiante no puede tener otra tutoría activa que se cruce en hora ese día
        IF EXISTS (
            SELECT 1
              FROM tutoria t
              JOIN horario_atencion o ON o.id = t.horario_id
             WHERE t.estudiante_id = NEW.estudiante_id
               AND t.fecha = NEW.fecha
               AND t.estado IN ('PENDIENTE', 'APROBADA')
               AND t.id <> COALESCE(NEW.id, -1)
               AND t.horario_id <> NEW.horario_id
               AND rango_hora(o.hora_inicio, o.hora_fin) && rango_hora(h.hora_inicio, h.hora_fin)
        ) THEN
            RAISE EXCEPTION 'El estudiante % ya tiene otra tutoría que se cruza el %',
                NEW.estudiante_id, NEW.fecha USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    NEW.fecha_actualizacion := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_tutoria
    BEFORE INSERT OR UPDATE ON tutoria
    FOR EACH ROW EXECUTE FUNCTION fn_validar_tutoria();

-- =====================================================================
-- Vista para el reporte resumen de uso (RF-18)
-- =====================================================================
CREATE VIEW v_reporte_resumen AS
SELECT u.id                                   AS docente_id,
       u.nombres || ' ' || u.apellidos        AS docente,
       date_trunc('month', t.fecha)::date     AS mes,
       count(*)                                           AS total_solicitudes,
       count(*) FILTER (WHERE t.estado = 'PENDIENTE')     AS pendientes,
       count(*) FILTER (WHERE t.estado = 'APROBADA')      AS aprobadas,
       count(*) FILTER (WHERE t.estado = 'FINALIZADA')    AS finalizadas,
       count(*) FILTER (WHERE t.estado = 'CANCELADA')     AS canceladas,
       count(DISTINCT t.estudiante_id)                    AS estudiantes_atendidos
  FROM tutoria t
  JOIN horario_atencion h ON h.id = t.horario_id
  JOIN usuario u          ON u.id = h.docente_id
 GROUP BY u.id, u.nombres, u.apellidos, date_trunc('month', t.fecha);
