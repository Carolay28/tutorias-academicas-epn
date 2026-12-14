# Sistema de Gestión de Tutorías Académicas Docentes

Prototipo web para agendar, reprogramar y cancelar los horarios de atención (tutorías) de los profesores de la Facultad de Ingeniería de Sistemas.

Proyecto de curso de **Ingeniería de Software I (ICCD512)**, Escuela Politécnica Nacional, periodo 2026-B. Grupo 1. Estándar base: **ISO/IEC/IEEE 12207:2008**.

## Equipo

| Integrante | Rol | Módulo de código a cargo |
|---|---|---|
| Carolay Pillajo | Líder de Proyecto y QA | Historial de estados, reporte resumen y pruebas |
| Christopher Pulupa | Analista de Requerimientos y Documentación | Gestión de horarios de atención (CRUD) |
| Karina Cárdenas | Arquitecta y Desarrolladora Backend | Autenticación, roles y validaciones de negocio |
| Letizia Montenegro | Diseñadora UI/UX y Desarrolladora Frontend | Vistas del estudiante (consulta, reserva, cancelación) |

**Docente:** Ing. Marcos Raúl Córdova Bayas

## Objetivo

Permitir que estudiantes y docentes gestionen las tutorías de forma ordenada, evitando cruces de horario, reservas duplicadas y exceso de cupos, y dejando un historial consultable.

## Alcance del prototipo (MVP)

- Registro e inicio de sesión con perfiles diferenciados (administrador/gestor y usuario: docente y estudiante).
- Mantenimiento (CRUD) de docentes y horarios de atención, con lugar o modalidad y cupo máximo.
- Validaciones: sin cruces de horario, sin reservas duplicadas y control de cupos.
- Historial de solicitudes (Pendiente, Aprobada, Finalizada, Cancelada) y reporte resumen de uso.
- Diseño adaptable (responsive), pensado primero para el celular.

**Fuera de alcance:** videollamadas o chat, integración con sistemas institucionales (SAEW, correo), notificaciones móviles, evaluación docente y pagos.

## Tecnologías

Por definir en la Semana 12, junto con el diseño de la base de datos. Se usará un motor de base de datos relacional.

## Estructura del repositorio

```
tutorias-academicas-epn/
├── README.md               Descripción general del proyecto
├── CONTRIBUTING.md         Reglas de trabajo: ramas, commits y pull requests
├── .gitignore              Archivos que no se suben al repositorio
├── .github/                Plantillas de pull request y de issues
├── docs/                   Documentación del proyecto (ISO/IEC/IEEE 12207)
│   ├── 01-definicion/      Aporte 1: acta, problema, alcance y roles (S9)
│   ├── 02-planificacion/   Cronograma y matriz de riesgos (S11)
│   ├── 03-requisitos/      Informe de levantamiento (S10) y SRS (S12)
│   ├── 04-diseno/          Modelo de datos (S12) y arquitectura (S14)
│   ├── 05-pruebas/         Plan y matriz de casos de prueba (S16)
│   ├── 06-manual/          Manual de usuario (S16)
│   └── actas/              Actas de las reuniones semanales
├── design/                 Mockups y recursos de diseño de la interfaz (S14)
├── database/               Scripts SQL: esquema y datos de prueba (S12-S15)
├── src/
│   ├── backend/            Lógica de negocio, validaciones y acceso a datos
│   └── frontend/           Interfaz de usuario
└── tests/                  Pruebas automatizadas
```

## Hitos del proyecto

| Semana | Entregable | Estado |
|---|---|---|
| S9 | Acta de constitución, problema, alcance y roles | Entregado |
| S10 | Levantamiento de información (entrevistas) | Completado |
| S11 | Cronograma, matriz de riesgos y estructura del repositorio | En curso |
| S12 | SRS y diseño lógico/físico de la base de datos | Pendiente |
| S14 | Mockups navegables y arquitectura del sistema | Pendiente |
| S15 | MVP funcional con base de datos y validaciones | Pendiente |
| S16 | Sistema desplegado, informe de pruebas, manual y defensa | Pendiente |

## Cómo trabajamos

Las reglas completas están en [CONTRIBUTING.md](CONTRIBUTING.md). En resumen:

- La rama `main` siempre debe estar estable.
- Cada tarea se hace en su propia rama (por ejemplo `feature/login` o `docs/srs`).
- Los cambios entran a `main` mediante pull request, revisado por al menos otro integrante.
- Las tareas se organizan en el tablero del proyecto (pestaña **Projects**).
- Mensajes de commit claros y en español, por ejemplo: `Agrega formulario de horarios`.

## Uso de inteligencia artificial

Según la normativa del sílabo, el equipo puede usar herramientas de IA como apoyo (datos de prueba, redacción de casos de uso, depuración). Todo uso se declara en el pull request correspondiente y cada integrante debe poder explicar el código en la defensa.

## Estado del proyecto

Semana 11: planificación, gestión de riesgos y estructura inicial del repositorio.
