# Borrador del modelo de datos

**Estado:** borrador inicial, sujeto a cambios después del levantamiento de requisitos. El diseño lógico y físico definitivo se entrega en la Semana 12.

## Entidades

### Usuario
| Campo | Descripción |
|---|---|
| id | Identificador único |
| nombre | Nombre completo |
| correo | Correo institucional (único) |
| contrasena | Contraseña guardada con hash, nunca en texto plano |
| rol | Administrador, Docente o Estudiante |

### HorarioAtencion
| Campo | Descripción |
|---|---|
| id | Identificador único |
| docente_id | Referencia al Usuario con rol Docente |
| dia_semana | Día de la semana |
| hora_inicio | Hora de inicio |
| hora_fin | Hora de fin |
| lugar | Oficina, aula o modalidad |
| cupo_maximo | Número máximo de estudiantes por horario |

### Tutoria (solicitud)
| Campo | Descripción |
|---|---|
| id | Identificador único |
| horario_id | Referencia al HorarioAtencion |
| estudiante_id | Referencia al Usuario con rol Estudiante |
| fecha | Fecha de la tutoría |
| tema | Tema o motivo (opcional) |
| estado | Pendiente, Aprobada, Finalizada o Cancelada |
| fecha_creacion | Cuándo se hizo la solicitud |

## Relaciones

- Un docente tiene muchos horarios de atención.
- Un horario de atención recibe muchas tutorías.
- Un estudiante hace muchas tutorías.

## Reglas de negocio que el modelo debe permitir validar

- Un docente no puede tener dos horarios de atención que se crucen.
- Un estudiante no puede tener dos solicitudes activas para el mismo horario y fecha.
- Las tutorías de un horario y fecha no pueden superar el cupo máximo.

## Preguntas abiertas

- ¿Se necesita una entidad de asignatura o materia?
- ¿El docente aprueba cada solicitud, o se aprueba automáticamente si hay cupo?
