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

