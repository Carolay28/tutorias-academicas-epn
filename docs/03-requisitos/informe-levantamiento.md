# Informe del levantamiento de información (Semana 10)

Proceso ISO/IEC/IEEE 12207:2008: **Definición de Requerimientos de las Partes Interesadas**.

## Método

Entrevistas breves (5 a 10 minutos) con la guía del Anexo A del Aporte 1, respondidas por escrito. Participantes: 2 docentes (D1, D2) y 3 estudiantes (E1, E2, E3). Se usan códigos para proteger su privacidad.

## Docentes

| Pregunta | D1 | D2 |
|---|---|---|
| Medio para agendar | Mensajería (Microsoft Teams) | Correo electrónico |
| Horarios y cómo los comunica | Lunes 11:00-13:00, publicado en el sílabo; otro día u horario con 24 horas de aviso previo y según disponibilidad | Miércoles 11:00-13:00 y jueves 09:00-11:00, comunicados en la primera clase y por correo |
| Cruces o ausencias | No le ha pasado que lleguen varios estudiantes a la vez, salvo tutoría grupal avisada | Sí le ha pasado |
| Cancelaciones y cambios | El estudiante avisa por el mismo medio y se agenda una nueva tutoría según disponibilidad | Avisa por correo que no puede y acuerda con el estudiante una nueva fecha |
| Registro de tutorías | Un registro por semestre en un archivo .txt | Graba las tutorías virtuales; las presenciales no tienen registro |
| Estudiantes por sesión | Hasta 3 o 4 personas | Unos 5 por sesión |
| Qué pide a un sistema | Notificación bidireccional de recordatorio para estudiantes y docentes | Integración con un sistema conocido de la Politécnica, que sea rápido y fácil de usar, y con buen diseño visual |

## Estudiantes

| Pregunta | E1 | E2 | E3 |
|---|---|---|---|
| Cómo pide una tutoría | Aún no ha pedido una tutoría | En persona, hablando directamente con el profesor | Por correo o en persona |
| Cómo conoce los horarios | Sílabo | Preguntando al profesor o en el sílabo | En la primera clase |
| El profesor no estaba | No | No | Sí, muy rara vez (el docente estaba en una reunión) |
| Lo más difícil | Conocer la disponibilidad de cada docente | Conocer la disponibilidad del profesor | Nada en particular |
| Cancela o cambia la hora | No ha cancelado; lo haría por correo | Sí, por correo o Teams | Sí, por correo cuando surge un inconveniente |
| Qué quiere hacer en el sistema | Ver horarios, reservar y cancelar | Consultar los horarios disponibles de los profesores | Ver horarios y reservar |
| Dispositivo preferido | Celular | Celular | Celular |

## Hallazgos e implicaciones

| ID | Hallazgo | Fuente | Implicación para el sistema |
|---|---|---|---|
| H1 | Los horarios de atención se comunican de forma dispersa (sílabo, primera clase, correo) y no hay un lugar único para consultarlos. | D1, D2, E1, E2, E3 | Confirma el problema 1 del Aporte 1. Catálogo público de horarios por docente (RF de consulta). |
| H2 | La mayor dificultad del estudiante es conocer la disponibilidad real del docente. | E1, E2 | Vista de disponibilidad con cupos libres por horario y fecha. |
| H3 | La solicitud, reprogramación y cancelación se hacen por correo, Teams o en persona, sin registro común. | D1, D2, E2, E3 | Confirma el problema 3. Reservar, reprogramar y cancelar dentro del sistema con cambio de estado. |
| H4 | El cupo por sesión varía según el docente (de 3 a 5 estudiantes) y existen tutorías grupales. | D1, D2 | El cupo máximo se configura en cada horario de atención; se valida al reservar. |
| H5 | Un docente pide 24 horas de aviso previo para atender fuera de su horario o reprogramar. | D1 | Regla de negocio propuesta: reprogramar o cancelar con anticipación mínima configurable (24 h por defecto). |
| H6 | El registro de tutorías es informal (.txt, grabaciones) o no existe. | D1, D2 | Confirma el problema 4. Historial de estados y reporte resumen de uso. |
| H7 | Los cruces o ausencias ocurren, pero con poca frecuencia. | D2, E3 | Se mantienen las validaciones de cruces y duplicados del MVP; se registra el motivo al cancelar. |
| H8 | Los tres estudiantes prefieren usar el sistema desde el celular. | E1, E2, E3 | Requisito no funcional: diseño adaptable, pensado primero para celular. |
| H9 | Los docentes piden recordatorios bidireccionales e integración con sistemas de la Politécnica. | D1, D2 | Fuera del alcance del MVP (Aporte 1). Se registran como mejoras futuras; se evaluará un aviso dentro del propio sistema. |
| H10 | Los docentes valoran la facilidad de uso y un buen diseño visual. | D2 | Requisito no funcional de usabilidad; los mockups se validarán con usuarios en S14. |

## Conclusión

El levantamiento confirma el problema y el alcance del Aporte 1. Se agregan como precisiones: cupo configurable por horario, anticipación mínima para reprogramar o cancelar, modalidad presencial o virtual y diseño adaptable para celular. Los recordatorios y la integración con sistemas institucionales quedan fuera del MVP como mejoras futuras.

## Decisiones pendientes para el SRS (S12)

| Pregunta | Responsable | Semana |
|---|---|---|
| ¿El docente aprueba cada solicitud o se aprueba automáticamente si hay cupo? | Christopher (SRS) con Karina | S12 |
| ¿Se incluye la entidad Asignatura o basta con el tema de la tutoría? | Karina (modelo de datos) | S12 |
| ¿Qué anticipación mínima se exige para reprogramar o cancelar (24 h propuestas)? | Christopher | S12 |
| ¿Se muestra un aviso dentro del sistema cuando cambia el estado de una tutoría? | Equipo | S12 |
| Modalidad presencial o virtual: ¿se guarda el lugar o el enlace como texto? | Karina y Letizia | S12 |
