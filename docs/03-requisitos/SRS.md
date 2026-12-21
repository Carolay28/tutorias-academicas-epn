# Especificación de Requerimientos de Software (SRS)

**Sistema de Gestión de Tutorías Académicas Docentes** · Grupo 1 · Ingeniería de Software I (ICCD512) · Versión 1.0 (Semana 12)

Proceso ISO/IEC/IEEE 12207:2008: **Análisis de Requerimientos del Sistema** y **Análisis de Requerimientos del Software**. La estructura sigue la plantilla de SRS de IEEE 830 / ISO/IEC/IEEE 29148, adaptada al tamaño del proyecto.

## 1. Introducción

### 1.1 Propósito

Este documento especifica qué debe hacer el Sistema de Gestión de Tutorías Académicas Docentes y con qué características de calidad. Es la base para el diseño (S13 y S14), la construcción del MVP (S15) y las pruebas de verificación y validación (S16). Está dirigido al equipo de desarrollo y al docente de la asignatura.

### 1.2 Alcance

El sistema es una aplicación web que permite a los docentes publicar sus horarios de atención y a los estudiantes consultar la disponibilidad, reservar, reprogramar y cancelar tutorías. Cada solicitud pasa por los estados Pendiente, Aprobada, Finalizada o Cancelada y queda registrada en un historial. El administrador gestiona usuarios, roles y asignaturas, y obtiene un reporte resumen de uso.

**Fuera del alcance** (Aporte 1 y levantamiento de la S10): videollamadas, chat, integración con sistemas institucionales (SAEW), notificaciones por correo o al celular, recordatorios automáticos, evaluación docente y pagos.

### 1.3 Definiciones y abreviaturas

| Término | Definición |
|---|---|
| Horario de atención | Franja semanal fija en la que un docente atiende (por ejemplo, lunes de 11:00 a 13:00). |
| Tutoría | Solicitud de un estudiante para un horario de atención en una fecha concreta. |
| Tutoría activa | Tutoría en estado Pendiente o Aprobada. Ocupa un cupo. |
| Cupo máximo | Número máximo de tutorías activas que admite un horario en una misma fecha. |
| Reprogramar | Cambiar la fecha o el horario de una tutoría ya solicitada. |
| MVP | Mínimo Producto Viable exigido por la guía del curso. |
| RF, RNF, RN, CU, CA | Requisito funcional, requisito no funcional, regla de negocio, caso de uso, criterio de aceptación. |

### 1.4 Referencias

- Guía de proyecto de curso y rúbrica de evaluación, ICCD512, periodo 2026-B.
- Aporte 1 del Grupo 1 (definición del problema y alcance), `docs/01-definicion/`.
- Informe del levantamiento de información de la Semana 10, `docs/03-requisitos/informe-levantamiento.md` (hallazgos H1 a H10).
- ISO/IEC/IEEE 12207:2008, procesos del ciclo de vida del software.
- IEEE 830-1998 e ISO/IEC/IEEE 29148, especificación de requisitos.

## 2. Descripción general

### 2.1 Perspectiva del producto

Es un sistema nuevo e independiente que reemplaza la coordinación dispersa por correo, Teams y en persona descrita en el levantamiento (H1, H3). Tiene tres partes: una interfaz web adaptable al celular, un servidor con la lógica de negocio y una base de datos relacional PostgreSQL.

### 2.2 Funciones principales

1. Registro, inicio de sesión y control de acceso por rol.
2. Catálogo de asignaturas y de horarios de atención por docente (CRUD).
3. Consulta de horarios con cupos libres por fecha.
4. Reserva, aprobación, reprogramación, cancelación y finalización de tutorías.
5. Validaciones automáticas de cruces, duplicados y cupos.
6. Historial de estados de cada tutoría y reporte resumen de uso.

### 2.3 Usuarios y roles

| Rol | Quién es | Qué puede hacer | Frecuencia de uso |
|---|---|---|---|
| Estudiante | Estudiante de la Facultad con correo @epn.edu.ec | Registrarse, consultar horarios, reservar, reprogramar y cancelar sus tutorías, ver su historial. | Varias veces por semana, sobre todo desde el celular (H8). |
| Docente | Profesor que atiende tutorías | Gestionar sus horarios, aprobar o rechazar solicitudes, cancelar y finalizar tutorías, ver su reporte. | Semanal. |
| Administrador (gestor) | Personal de la Facultad o coordinador | Gestionar usuarios, roles y asignaturas, ver todos los horarios y el reporte general. | Ocasional. |

La guía del curso exige al menos dos perfiles (Administrador/Gestor y Usuario). El sistema tiene tres porque el Docente y el Estudiante usan funciones distintas.

### 2.4 Restricciones

- Duración de 8 semanas (S9 a S16) y equipo de 4 integrantes.
- Aplicación web; todo el software debe ser gratuito, incluido el servicio de despliegue.
- Base de datos PostgreSQL 16. Tecnologías propuestas para el servidor y la interfaz: Node.js con Express y React; se confirman con el documento de arquitectura en la S14.
- Documentación alineada a ISO/IEC/IEEE 12207:2008 y versionada en el repositorio Git del grupo.

### 2.5 Supuestos y dependencias

- Todos los usuarios tienen correo institucional @epn.edu.ec.
- Los docentes y administradores son creados por el administrador; los estudiantes se registran solos.
- Los horarios de atención se repiten cada semana durante el periodo académico.
- Se trabaja en la zona horaria de Ecuador (America/Guayaquil).

## 3. Requisitos funcionales

Prioridad: **Alta** = obligatorio para el MVP de la S15; **Media** = se construye si el cronograma lo permite.

### 3.1 Usuarios y roles

| ID | Requisito | Rol | Prioridad | Fuente |
|---|---|---|---|---|
| RF-01 | El sistema debe permitir que un estudiante se registre con nombres, apellidos, correo institucional y contraseña. | Estudiante | Alta | Pilar 1 del MVP |
| RF-02 | El sistema debe permitir iniciar y cerrar sesión con correo y contraseña, y llevar a cada usuario a la pantalla de inicio de su rol. | Todos | Alta | Pilar 1 |
| RF-03 | El sistema debe restringir cada función al rol que la tiene permitida, tanto en la interfaz como en el servidor. | Todos | Alta | Pilar 1 |
| RF-04 | El administrador debe poder crear, consultar, editar, activar y desactivar usuarios de cualquier rol. | Administrador | Alta | Pilar 1 |

### 3.2 Catálogos y disponibilidad

| ID | Requisito | Rol | Prioridad | Fuente |
|---|---|---|---|---|
| RF-05 | El administrador debe poder crear, consultar, editar y desactivar asignaturas, y asignar a cada docente las asignaturas que dicta. | Administrador | Media | Decisión S12 |
| RF-06 | El docente debe poder crear, consultar, editar y desactivar sus horarios de atención indicando día, hora de inicio, hora de fin, modalidad (presencial o virtual), lugar o enlace y cupo máximo. El administrador puede hacerlo con cualquier docente. | Docente, Administrador | Alta | Pilar 2; H4 |
| RF-07 | Al desactivar un horario con tutorías activas en fechas futuras, el sistema debe pedir confirmación y cancelarlas con el motivo «Horario desactivado por el docente». | Docente | Media | H7 |
| RF-08 | El estudiante debe poder buscar docentes por nombre o por asignatura y ver sus horarios activos con los cupos libres de cada fecha de las próximas cuatro semanas. | Estudiante | Alta | Pilar 2; H1, H2 |

### 3.3 Gestión de tutorías

| ID | Requisito | Rol | Prioridad | Fuente |
|---|---|---|---|---|
| RF-09 | El estudiante debe poder reservar una tutoría eligiendo horario y fecha, e indicando el tema y, si quiere, la asignatura. La tutoría se crea en estado Pendiente. | Estudiante | Alta | Pilar 3; H3 |
| RF-10 | El docente debe poder aprobar o rechazar cada solicitud Pendiente de sus horarios. Al rechazar, debe escribir un motivo y la tutoría pasa a Cancelada. | Docente | Alta | Pilar 4; decisión S12 |
| RF-11 | El estudiante debe poder reprogramar una tutoría Pendiente o Aprobada a otra fecha u otro horario del mismo docente. La tutoría vuelve a Pendiente. | Estudiante | Alta | Enunciado del Grupo 1; H3, H5 |
| RF-12 | El estudiante y el docente deben poder cancelar una tutoría Pendiente o Aprobada escribiendo un motivo. | Estudiante, Docente | Alta | Enunciado; H3, H7 |
| RF-13 | El docente debe poder marcar como Finalizada una tutoría Aprobada cuya fecha ya llegó. | Docente | Alta | Pilar 4; H6 |

### 3.4 Validaciones de negocio

| ID | Requisito | Prioridad | Fuente |
|---|---|---|---|
| RF-14 | El sistema debe impedir que un docente tenga dos horarios activos que se crucen el mismo día (RN-01). | Alta | Pilar 3 |
| RF-15 | El sistema debe impedir que un estudiante tenga dos tutorías activas en el mismo horario y fecha, o en horarios de distintos docentes que se crucen (RN-02, RN-05). | Alta | Pilar 3 |
| RF-16 | El sistema debe impedir reservar o reprogramar a un horario y fecha sin cupo libre (RN-03). | Alta | Pilar 3; H4 |
| RF-17 | Cuando una operación se rechaza por una regla, el sistema debe mostrar un mensaje en español que diga qué regla no se cumple y qué puede hacer el usuario. | Alta | H10 |

### 3.5 Historial y reportes

| ID | Requisito | Rol | Prioridad | Fuente |
|---|---|---|---|---|
| RF-18 | El sistema debe registrar cada cambio de una tutoría (creación, aprobación, rechazo, reprogramación, cancelación y finalización) con fecha y hora, usuario que lo hizo, estado anterior, estado nuevo y observación. | Sistema | Alta | Pilar 4; H6 |
| RF-19 | El estudiante y el docente deben poder listar sus tutorías, filtrarlas por estado y fecha, y ver el historial de cada una. Al iniciar sesión, el sistema debe resaltar las tutorías que cambiaron de estado desde su último acceso. | Estudiante, Docente | Alta (lista) / Media (aviso) | Pilar 4; H9 |
| RF-20 | El sistema debe generar un reporte resumen por rango de fechas con, por docente: total de solicitudes, cantidad por estado, estudiantes distintos atendidos y porcentaje de cancelación. El administrador ve todos los docentes y el docente solo los suyos. El reporte se puede imprimir o guardar como PDF desde el navegador. | Administrador, Docente | Alta | Pilar 4; H6 |

## 4. Reglas de negocio

| ID | Regla | Dónde se valida |
|---|---|---|
| RN-01 | Un docente no puede tener dos horarios de atención activos que se crucen en el mismo día de la semana. | Base de datos (restricción de exclusión) y servidor |
| RN-02 | Un estudiante no puede tener dos tutorías activas para el mismo horario y la misma fecha. | Base de datos (índice único parcial) y servidor |
| RN-03 | Las tutorías activas de un horario en una fecha no pueden superar su cupo máximo. Las Pendientes también ocupan cupo, para no aceptar más solicitudes de las que el docente puede atender. | Base de datos (disparador) y servidor |
| RN-04 | La fecha de una tutoría debe coincidir con el día de la semana del horario, no puede ser una franja que ya empezó y no puede estar a más de 28 días. | Base de datos (día) y servidor (fechas) |
| RN-05 | Un estudiante no puede tener dos tutorías activas que se crucen en hora el mismo día, aunque sean con docentes distintos. | Base de datos (disparador) y servidor |
| RN-06 | Solo se permiten estas transiciones: Pendiente → Aprobada o Cancelada; Aprobada → Pendiente (al reprogramar), Finalizada o Cancelada. Finalizada y Cancelada son estados finales. | Base de datos (disparador) y servidor |
| RN-07 | El estudiante solo puede reprogramar o cancelar hasta 24 horas antes del inicio de la tutoría. El valor se configura en el servidor. El docente puede cancelar en cualquier momento. | Servidor |
| RN-08 | Cancelar o rechazar una tutoría exige escribir un motivo. | Base de datos (restricción CHECK) y servidor |
| RN-09 | El correo de cada usuario es único, pertenece al dominio @epn.edu.ec y se guarda en minúsculas. | Base de datos y servidor |
| RN-10 | Los usuarios, asignaturas y horarios no se eliminan físicamente si tienen tutorías; se desactivan. Un usuario desactivado no puede iniciar sesión. | Servidor |
| RN-11 | Si un horario tiene tutorías activas en fechas futuras, no se pueden cambiar su día ni sus horas, y su cupo no puede bajar de la mayor cantidad de reservas activas en una de esas fechas. Para cambiar la franja, se desactiva el horario y se crea otro. | Servidor |
| RN-12 | Solo el docente dueño del horario, o el administrador, puede aprobar, rechazar o finalizar sus tutorías. | Servidor |
| RN-13 | Una tutoría solo se puede marcar como Finalizada desde el día de su fecha. | Servidor |
| RN-14 | La contraseña debe tener al menos 8 caracteres, con al menos una letra y un número. | Servidor e interfaz |

## 5. Casos de uso

### 5.1 Diagrama de casos de uso

![Diagrama de casos de uso](diagramas/casos-de-uso.png)

### 5.2 Lista de casos de uso

| ID | Caso de uso | Actor principal | Requisitos |
|---|---|---|---|
| CU-01 | Iniciar y cerrar sesión | Todos | RF-02, RF-03 |
| CU-02 | Registrarse como estudiante | Estudiante | RF-01 |
| CU-03 | Consultar horarios y disponibilidad | Estudiante | RF-08 |
| CU-04 | Reservar tutoría | Estudiante | RF-09, RF-15, RF-16, RF-17 |
| CU-05 | Reprogramar tutoría | Estudiante | RF-11, RF-15, RF-16 |
| CU-06 | Cancelar tutoría | Estudiante, Docente | RF-12 |
| CU-07 | Consultar mis tutorías e historial | Estudiante, Docente | RF-18, RF-19 |
| CU-08 | Gestionar horarios de atención | Docente, Administrador | RF-06, RF-07, RF-14 |
| CU-09 | Aprobar o rechazar solicitud | Docente | RF-10 |
| CU-10 | Marcar tutoría como finalizada | Docente | RF-13 |
| CU-11 | Gestionar usuarios y roles | Administrador | RF-04 |
| CU-12 | Gestionar asignaturas | Administrador | RF-05 |
| CU-13 | Generar reporte resumen de uso | Administrador, Docente | RF-20 |

### 5.3 Especificación de los casos de uso principales

#### CU-04 Reservar tutoría

| Campo | Descripción |
|---|---|
| Actor | Estudiante |
| Precondiciones | El estudiante inició sesión. Existe al menos un horario activo. |
| Flujo principal | 1. El estudiante busca un docente por nombre o asignatura (CU-03). 2. El sistema muestra los horarios activos del docente y, para cada fecha de las próximas cuatro semanas, los cupos libres. 3. El estudiante elige un horario y una fecha con cupo. 4. El sistema muestra el formulario con el docente, día, hora, modalidad y lugar o enlace. 5. El estudiante escribe el tema, elige la asignatura (opcional) y confirma. 6. El sistema valida RN-02 a RN-05, guarda la tutoría en estado Pendiente, registra la creación en el historial y muestra un mensaje de confirmación. |
| Flujos alternativos | 6a. No hay cupo (RN-03): el sistema avisa «Este horario ya no tiene cupos para esa fecha» y vuelve al paso 2 con los cupos actualizados. 6b. El estudiante ya tiene una solicitud activa en ese horario y fecha (RN-02) o una tutoría que se cruza (RN-05): el sistema lo avisa y no guarda. 6c. La franja ya empezó o está a más de 28 días (RN-04): el sistema no permite elegir esa fecha. |
| Postcondiciones | La tutoría existe en estado Pendiente y ocupa un cupo. El docente la ve en sus solicitudes recibidas. |

#### CU-05 Reprogramar tutoría

| Campo | Descripción |
|---|---|
| Actor | Estudiante |
| Precondiciones | La tutoría es del estudiante, está Pendiente o Aprobada y faltan más de 24 horas para su inicio (RN-07). |
| Flujo principal | 1. El estudiante abre el detalle de la tutoría y elige «Reprogramar». 2. El sistema muestra los horarios del mismo docente con cupos libres. 3. El estudiante elige el nuevo horario y fecha y confirma. 4. El sistema valida RN-02 a RN-05, actualiza la tutoría, la deja en estado Pendiente y registra la reprogramación en el historial con la fecha anterior y la nueva. |
| Flujos alternativos | 1a. Faltan menos de 24 horas: el sistema no muestra la opción y explica la regla. 4a. El nuevo horario no tiene cupo o hay cruce: el sistema avisa y mantiene la tutoría como estaba. |
| Postcondiciones | La tutoría queda en la nueva fecha, en estado Pendiente, y el docente debe aprobarla de nuevo. |

#### CU-06 Cancelar tutoría

| Campo | Descripción |
|---|---|
| Actores | Estudiante o Docente |
| Precondiciones | La tutoría está Pendiente o Aprobada. Si cancela el estudiante, faltan más de 24 horas (RN-07). |
| Flujo principal | 1. El usuario abre el detalle de la tutoría y elige «Cancelar». 2. El sistema pide el motivo. 3. El usuario escribe el motivo y confirma. 4. El sistema cambia el estado a Cancelada, guarda el motivo, libera el cupo y registra el cambio en el historial. |
| Flujos alternativos | 3a. El motivo está vacío: el sistema no permite confirmar (RN-08). |
| Postcondiciones | La tutoría queda Cancelada y el cupo queda libre para otro estudiante. |

#### CU-08 Gestionar horarios de atención

| Campo | Descripción |
|---|---|
| Actor | Docente (o Administrador para cualquier docente) |
| Precondiciones | El usuario inició sesión con rol Docente o Administrador. |
| Flujo principal (crear) | 1. El docente abre «Mis horarios» y elige «Nuevo horario». 2. Ingresa día, hora de inicio, hora de fin, modalidad, lugar o enlace y cupo máximo (1 a 10). 3. El sistema valida que la hora de fin sea mayor que la de inicio y que no se cruce con otro horario activo del docente (RN-01). 4. El sistema guarda el horario y lo muestra en la lista. |
| Flujos de edición y baja | Editar: el docente cambia los datos; si hay tutorías activas futuras, se aplica RN-11. Desactivar: el sistema pide confirmación y, si hay tutorías activas futuras, las cancela con motivo (RF-07). |
| Flujos alternativos | 3a. El horario se cruza con otro: el sistema muestra «Este horario se cruza con el del [día] de [hora] a [hora]» y no guarda. |
| Postcondiciones | El horario está disponible (o deja de estarlo) para reservas. |

#### CU-09 Aprobar o rechazar solicitud

| Campo | Descripción |
|---|---|
| Actor | Docente |
| Precondiciones | Existe una tutoría Pendiente en un horario del docente. |
| Flujo principal | 1. El docente abre «Solicitudes recibidas», ordenadas por fecha. 2. Abre una solicitud y ve el estudiante, la fecha, la hora y el tema. 3. Elige «Aprobar». 4. El sistema cambia el estado a Aprobada y lo registra en el historial. |
| Flujos alternativos | 3a. Elige «Rechazar»: el sistema pide el motivo, cambia el estado a Cancelada y lo registra como rechazo. |
| Postcondiciones | El estudiante ve el nuevo estado resaltado la próxima vez que inicia sesión (RF-19). |

#### CU-13 Generar reporte resumen de uso

| Campo | Descripción |
|---|---|
| Actores | Administrador o Docente |
| Precondiciones | El usuario inició sesión. |
| Flujo principal | 1. El usuario abre «Reporte». 2. Elige el rango de fechas (por defecto, el mes actual). 3. El sistema muestra una tabla por docente con el total de solicitudes, la cantidad por estado, los estudiantes atendidos y el porcentaje de cancelación, más una fila de totales. 4. El usuario puede imprimir o guardar el reporte como PDF. |
| Flujos alternativos | 3a. No hay tutorías en el rango: el sistema lo indica con un mensaje. |
| Postcondiciones | Ninguna; el reporte no modifica datos. |

### 5.4 Estados de una tutoría

![Diagrama de estados de la tutoría](diagramas/estados-tutoria.png)

## 6. Requisitos no funcionales

| ID | Tipo | Requisito | Cómo se verifica |
|---|---|---|---|
| RNF-01 | Usabilidad | La interfaz debe ser adaptable y pensada primero para celular; debe funcionar desde 360 px de ancho sin desplazamiento horizontal (H8). | Revisión en el modo de dispositivo del navegador y en un celular real. |
| RNF-02 | Usabilidad | Un estudiante debe poder reservar una tutoría en no más de 4 pasos desde su pantalla de inicio (H10). | Prueba de usabilidad con un estudiante en la S14 y S16. |
| RNF-03 | Usabilidad | Todos los textos, mensajes de error y fechas deben estar en español; fechas en formato dd/mm/aaaa y horas en formato de 24 horas. | Revisión de las vistas. |
| RNF-04 | Seguridad | Las contraseñas se guardan con bcrypt; nunca en texto plano. | Revisión de la tabla usuario y del código. |
| RNF-05 | Seguridad | La sesión usa un token firmado (JWT) que caduca a las 8 horas. El servidor verifica el rol en cada petición, no solo la interfaz. | Prueba de acceso a una ruta de otro rol. |
| RNF-06 | Seguridad | Todas las consultas a la base de datos son parametrizadas y el servidor valida cada dato de entrada. | Revisión de código; prueba con entradas maliciosas. |
| RNF-07 | Privacidad | Un estudiante solo ve sus propias tutorías y un docente solo las de sus horarios. Los datos de prueba son ficticios. | Prueba con dos cuentas del mismo rol. |
| RNF-08 | Integridad | Las reglas RN-01 a RN-06 y RN-08 también se validan en la base de datos, de modo que se cumplen aunque falle el servidor o haya reservas simultáneas. | Script `database/03_pruebas_validaciones.sql`. |
| RNF-09 | Rendimiento | Las consultas habituales (horarios, mis tutorías, reporte) deben responder en menos de 2 segundos con el volumen de un semestre (unos 50 docentes y 2000 tutorías). | Medición con datos de prueba en la S16. |
| RNF-10 | Disponibilidad | El sistema debe estar desplegado en un servicio gratuito y accesible por una URL pública durante la evaluación de la S16. | Acceso desde la red de la Facultad y desde datos móviles. |
| RNF-11 | Compatibilidad | Debe funcionar en las versiones actuales de Chrome, Firefox, Edge y Safari para celular. | Prueba en cada navegador. |
| RNF-12 | Mantenibilidad | El código y los documentos se versionan en Git con ramas y pull requests; el README explica cómo instalar y ejecutar; los scripts SQL están en `database/`. | Revisión del repositorio. |

## 7. Criterios de aceptación de los requisitos del MVP

Formato: Dado (situación inicial), Cuando (acción), Entonces (resultado esperado). Estos criterios son la base de la matriz de casos de prueba de la S16.

| ID | Requisito | Dado | Cuando | Entonces |
|---|---|---|---|---|
| CA-01 | RF-01 | un visitante sin cuenta | se registra con un correo @gmail.com | el sistema rechaza el registro y pide un correo @epn.edu.ec. |
| CA-02 | RF-02 | un docente con cuenta activa | inicia sesión con su correo y contraseña | entra a la pantalla de inicio del docente. |
| CA-03 | RF-03 | un estudiante con sesión iniciada | intenta abrir la ruta de gestión de usuarios | el servidor responde «Acceso no autorizado» y no muestra datos. |
| CA-04 | RF-04 | un administrador | desactiva a un docente | ese docente ya no puede iniciar sesión y sus datos se conservan. |
| CA-05 | RF-06, RF-14 | un docente con horario los lunes de 11:00 a 13:00 | crea otro horario los lunes de 12:00 a 14:00 | el sistema no lo guarda y explica que se cruza con el horario existente. |
| CA-06 | RF-08 | un horario con cupo 4 y 3 reservas activas el 11/01/2027 | un estudiante consulta los horarios del docente | ve «1 cupo libre» para esa fecha. |
| CA-07 | RF-09 | un horario con cupo libre | un estudiante reserva con un tema | la tutoría queda Pendiente y aparece en las solicitudes del docente. |
| CA-08 | RF-15 | un estudiante con una tutoría Pendiente el lunes 11/01/2027 de 11:00 a 13:00 | reserva otra el mismo día en un horario de 11:30 a 12:30 | el sistema no la guarda y explica que se cruza. |
| CA-09 | RF-16 | un horario con el cupo lleno en una fecha | un estudiante intenta reservar en esa fecha | el sistema no la guarda y avisa que no hay cupos. |
| CA-10 | RF-10 | una tutoría Pendiente | el docente la rechaza sin escribir motivo | el sistema no permite confirmar hasta que escriba un motivo. |
| CA-11 | RF-11 | una tutoría Aprobada a más de 24 horas | el estudiante la reprograma a otra fecha con cupo | la tutoría queda Pendiente en la nueva fecha y el historial muestra la reprogramación. |
| CA-12 | RF-12 | una tutoría Aprobada que empieza en 10 horas | el estudiante intenta cancelarla | el sistema no lo permite y explica la regla de 24 horas. |
| CA-13 | RF-13 | una tutoría Aprobada de una fecha futura | el docente intenta marcarla como Finalizada | el sistema no lo permite. |
| CA-14 | RF-18 | una tutoría que fue creada, aprobada y finalizada | el estudiante abre su historial | ve tres registros con fecha, hora, usuario y estados. |
| CA-15 | RF-20 | tutorías de enero de 2027 en distintos estados | el administrador genera el reporte de enero | ve por docente los totales por estado y la suma coincide con el total de solicitudes. |

## 8. Matriz de trazabilidad inicial

| Requisito | Pilar del MVP | Hallazgo del levantamiento | Caso de uso | Criterio de aceptación | Prueba de base de datos |
|---|---|---|---|---|---|
| RF-01 a RF-04 | 1. Usuarios y roles | — | CU-01, CU-02, CU-11 | CA-01 a CA-04 | PB-10, PB-11 |
| RF-05 | 2. Catálogos | — | CU-12 | — | — |
| RF-06, RF-07 | 2. Catálogos | H4, H7 | CU-08 | CA-05 | PB-02, PB-03 |
| RF-08 | 2. Disponibilidad | H1, H2 | CU-03 | CA-06 | — |
| RF-09 | 3. Lógica de negocio | H3 | CU-04 | CA-07 | PB-05 |
| RF-10, RF-13 | 4. Historial | H6 | CU-09, CU-10 | CA-10, CA-13 | PB-08, PB-09 |
| RF-11, RF-12 | 3. Lógica de negocio | H3, H5, H7 | CU-05, CU-06 | CA-11, CA-12 | PB-12, PB-13 |
| RF-14 | 3. Validaciones | H7 | CU-08 | CA-05 | PB-01 |
| RF-15 | 3. Validaciones | H7 | CU-04, CU-05 | CA-08 | PB-04, PB-07 |
| RF-16 | 3. Validaciones | H4 | CU-04, CU-05 | CA-09 | PB-06 |
| RF-18, RF-19 | 4. Historial | H6, H9 | CU-07 | CA-14 | — |
| RF-20 | 4. Reportes | H6 | CU-13 | CA-15 | Vista `v_reporte_resumen` |
| RNF-01, RNF-02 | — | H8, H10 | Todos | — | — |

La matriz completa (requisito, vista y caso de prueba) se termina en la S13, cuando existan los wireframes.

