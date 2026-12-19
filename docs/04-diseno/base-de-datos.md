# Diseño lógico y físico de la base de datos

**Sistema de Gestión de Tutorías Académicas Docentes** · Grupo 1 · Versión 1.0 (Semana 12)

Proceso ISO/IEC/IEEE 12207:2008: **Diseño Arquitectónico del Software** (componente de datos). Este documento reemplaza el borrador de la Semana 11.

## 1. Tecnología

- **Motor:** PostgreSQL 16. Es gratuito, el equipo ya lo usó en Bases de Datos y lo ofrecen gratis varios servicios de despliegue (Render, Neon, Supabase).
- **Extensiones:** `btree_gist`, para la restricción que impide el cruce de horarios, y `pgcrypto`, solo para generar las contraseñas de los datos de prueba.
- **Convenciones:** nombres de tablas y columnas en español, en minúsculas y con guion bajo; claves primarias `id` autoincrementales; claves foráneas con el nombre de la tabla referida más `_id`.

## 2. Modelo conceptual (entidad-relación)

![Modelo entidad-relación](diagramas/modelo-er.png)

| Relación | Cardinalidad | Significado |
|---|---|---|
| usuario (docente) – horario_atencion | 1 : N | Un docente publica varios horarios; cada horario es de un solo docente. |
| horario_atencion – tutoria | 1 : N | Un horario recibe muchas tutorías, en distintas fechas. |
| usuario (estudiante) – tutoria | 1 : N | Un estudiante solicita muchas tutorías. |
| asignatura – tutoria | 0..1 : N | Una tutoría puede indicar la asignatura; es opcional. |
| usuario (docente) – asignatura | N : M | Un docente dicta varias asignaturas y una asignatura la dictan varios docentes. Se resuelve con la tabla `docente_asignatura`. |
| tutoria – historial_estado | 1 : N | Cada cambio de una tutoría queda registrado. |
| usuario – historial_estado | 1 : N | Se guarda quién hizo cada cambio. |

## 3. Modelo lógico (esquema relacional)

Se marca la clave primaria con **PK** y las claves foráneas con **FK**.

- **usuario** (**PK** id, nombres, apellidos, correo, contrasena_hash, rol, activo, ultimo_acceso, fecha_creacion)
- **asignatura** (**PK** id, codigo, nombre, activo)
- **docente_asignatura** (**PK, FK** docente_id → usuario, **PK, FK** asignatura_id → asignatura)
- **horario_atencion** (**PK** id, **FK** docente_id → usuario, dia_semana, hora_inicio, hora_fin, modalidad, lugar, cupo_maximo, activo, fecha_creacion)
- **tutoria** (**PK** id, **FK** horario_id → horario_atencion, **FK** estudiante_id → usuario, **FK** asignatura_id → asignatura, fecha, tema, estado, motivo_cancelacion, fecha_creacion, fecha_actualizacion)
- **historial_estado** (**PK** id, **FK** tutoria_id → tutoria, **FK** usuario_id → usuario, accion, estado_anterior, estado_nuevo, observacion, fecha_cambio)

### 3.1 Normalización

- **1FN:** todos los atributos son atómicos. Los horarios no se guardan como texto («lunes 11-13»), sino separados en día, hora de inicio y hora de fin.
- **2FN:** las tablas con clave simple cumplen 2FN directamente. En `docente_asignatura`, la única tabla con clave compuesta, no hay atributos que dependan de una sola parte de la clave.
- **3FN:** no hay dependencias transitivas. Los datos del docente, el día y el lugar no se copian en `tutoria`: se obtienen por `horario_id`. El nombre de la asignatura no se repite: se obtiene por `asignatura_id`.
- **Decisión de diseño:** se usa una sola tabla `usuario` con la columna `rol`, porque los tres roles comparten los mismos datos. Si más adelante el docente necesita datos propios (departamento, oficina), se agregará una tabla `docente` 1:1.

## 4. Modelo físico (diccionario de datos)

Tipos enumerados: `rol_usuario` (ADMINISTRADOR, DOCENTE, ESTUDIANTE), `modalidad_tutoria` (PRESENCIAL, VIRTUAL), `estado_tutoria` (PENDIENTE, APROBADA, FINALIZADA, CANCELADA), `accion_historial` (CREACION, APROBACION, RECHAZO, REPROGRAMACION, CANCELACION, FINALIZACION).

### 4.1 usuario

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| id | SERIAL | No | PK | Identificador. |
| nombres | VARCHAR(80) | No | | Nombres. |
| apellidos | VARCHAR(80) | No | | Apellidos. |
| correo | VARCHAR(120) | No | UNIQUE; CHECK dominio @epn.edu.ec | Correo institucional, en minúsculas. |
| contrasena_hash | VARCHAR(255) | No | | Contraseña cifrada con bcrypt. |
| rol | rol_usuario | No | | Rol del usuario. |
| activo | BOOLEAN | No | DEFAULT TRUE | FALSE impide iniciar sesión. |
| ultimo_acceso | TIMESTAMP | Sí | | Último inicio de sesión; sirve para resaltar cambios (RF-19). |
| fecha_creacion | TIMESTAMP | No | DEFAULT now() | Fecha de registro. |

### 4.2 asignatura

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| id | SERIAL | No | PK | Identificador. |
| codigo | VARCHAR(10) | No | UNIQUE | Código de la asignatura, por ejemplo ICCD512. |
| nombre | VARCHAR(120) | No | | Nombre de la asignatura. |
| activo | BOOLEAN | No | DEFAULT TRUE | Desactivación lógica. |

### 4.3 docente_asignatura

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| docente_id | INTEGER | No | PK; FK → usuario(id) ON DELETE CASCADE | Docente. |
| asignatura_id | INTEGER | No | PK; FK → asignatura(id) ON DELETE CASCADE | Asignatura que dicta. |

### 4.4 horario_atencion

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| id | SERIAL | No | PK | Identificador. |
| docente_id | INTEGER | No | FK → usuario(id); el usuario debe tener rol DOCENTE (disparador) | Dueño del horario. |
| dia_semana | SMALLINT | No | CHECK entre 1 y 7 | 1 = lunes … 7 = domingo (norma ISO). |
| hora_inicio | TIME | No | | Inicio de la franja. |
| hora_fin | TIME | No | CHECK hora_fin > hora_inicio | Fin de la franja. |
| modalidad | modalidad_tutoria | No | DEFAULT PRESENCIAL | Presencial o virtual. |
| lugar | VARCHAR(200) | No | | Oficina o aula si es presencial; enlace de Teams si es virtual. |
| cupo_maximo | SMALLINT | No | CHECK entre 1 y 10; DEFAULT 4 | Estudiantes por fecha (H4: de 3 a 5). |
| activo | BOOLEAN | No | DEFAULT TRUE | Solo los activos admiten reservas. |
| fecha_creacion | TIMESTAMP | No | DEFAULT now() | Fecha de creación. |

Restricción adicional: `ex_horario_cruce` (EXCLUDE USING gist) impide que dos horarios activos del mismo docente y el mismo día tengan rangos de horas que se superpongan (RN-01).

### 4.5 tutoria

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| id | SERIAL | No | PK | Identificador. |
| horario_id | INTEGER | No | FK → horario_atencion(id) | Horario reservado. |
| estudiante_id | INTEGER | No | FK → usuario(id); rol ESTUDIANTE (disparador) | Quien solicita. |
| asignatura_id | INTEGER | Sí | FK → asignatura(id) | Asignatura relacionada (opcional). |
| fecha | DATE | No | Debe caer en el día del horario (disparador) | Fecha de la tutoría. |
| tema | VARCHAR(300) | No | | Tema o motivo de la consulta. |
| estado | estado_tutoria | No | DEFAULT PENDIENTE; transiciones válidas (disparador) | Estado actual. |
| motivo_cancelacion | VARCHAR(300) | Sí | CHECK obligatorio si estado = CANCELADA | Motivo de cancelación o rechazo. |
| fecha_creacion | TIMESTAMP | No | DEFAULT now() | Fecha de la solicitud. |
| fecha_actualizacion | TIMESTAMP | No | Se actualiza en cada cambio (disparador) | Último cambio. |

Índice único parcial `uq_tutoria_activa_estudiante` sobre (horario_id, fecha, estudiante_id) solo para estados PENDIENTE y APROBADA (RN-02). Índices de consulta: (horario_id, fecha) y (estudiante_id).

### 4.6 historial_estado

| Columna | Tipo | Nulo | Restricciones | Descripción |
|---|---|---|---|---|
| id | SERIAL | No | PK | Identificador. |
| tutoria_id | INTEGER | No | FK → tutoria(id) ON DELETE CASCADE | Tutoría afectada. |
| usuario_id | INTEGER | No | FK → usuario(id) | Quién hizo el cambio. |
| accion | accion_historial | No | | Qué se hizo. |
| estado_anterior | estado_tutoria | Sí | | Nulo en la creación. |
| estado_nuevo | estado_tutoria | No | | Estado después del cambio. |
| observacion | VARCHAR(300) | Sí | | Motivo, o fecha anterior y nueva al reprogramar. |
| fecha_cambio | TIMESTAMP | No | DEFAULT now() | Momento del cambio. |

El servidor inserta el registro del historial en la misma transacción que cambia la tutoría, para que nunca haya un cambio sin registro.

## 5. Cómo garantiza la base de datos las validaciones del MVP

| Regla | Mecanismo en PostgreSQL | Prueba |
|---|---|---|
| RN-01 Cruce de horarios del docente | Restricción de exclusión `ex_horario_cruce` con el tipo de rango `rango_hora` | PB-01 |
| RN-02 Reserva duplicada | Índice único parcial `uq_tutoria_activa_estudiante` | PB-04 |
| RN-03 Exceso de cupo | Disparador `trg_validar_tutoria`: cuenta las tutorías activas del horario y la fecha. Bloquea la fila del horario (`FOR UPDATE`) para que dos reservas simultáneas no superen el cupo. | PB-06, PB-12 |
| RN-04 Fecha y día del horario | Disparador `trg_validar_tutoria` | PB-05 |
| RN-05 Cruce de tutorías del estudiante | Disparador `trg_validar_tutoria` | PB-07 |
| RN-06 Transiciones de estado | Disparador `trg_validar_tutoria` | PB-08, PB-13 |
| RN-08 Motivo al cancelar | CHECK `ck_tutoria_motivo` | PB-09 |
| RN-09 Correo institucional único | UNIQUE `uq_usuario_correo` y CHECK `ck_usuario_correo` | PB-10, PB-11 |
| Roles correctos en horarios y tutorías | Disparadores `trg_validar_horario` y `trg_validar_tutoria` | PB-03 |

El servidor también valida estas reglas antes de guardar, para mostrar mensajes claros (RF-17). La base de datos es la segunda barrera.

## 6. Reporte resumen

La vista `v_reporte_resumen` agrupa las tutorías por docente y por mes, con el total de solicitudes, la cantidad por estado y los estudiantes distintos atendidos. El servidor la filtra por rango de fechas y por docente (RF-20).

## 7. Scripts

| Archivo | Contenido |
|---|---|
| `database/01_esquema.sql` | Tipos, tablas, restricciones, índices, disparadores y la vista del reporte. |
| `database/02_datos_prueba.sql` | Datos ficticios: 1 administrador, 2 docentes, 4 estudiantes, 3 asignaturas, 3 horarios (los de las entrevistas) y 4 tutorías en distintos estados. |
| `database/03_pruebas_validaciones.sql` | 13 pruebas de las reglas. Cada intento inválido debe mostrar «OK» y todo se deshace al final. |

Las instrucciones para ejecutarlos están en `database/README.md`. Los tres scripts se probaron en PostgreSQL 16 y las 13 pruebas resultaron «OK».
