# Reglas de trabajo del equipo

Este documento aplica los procesos de **Gestión de la Configuración** y **Gestión de la Información** de ISO/IEC/IEEE 12207:2008 al repositorio del proyecto.

## 1. Ramas

| Rama | Uso | Ejemplo |
|---|---|---|
| `main` | Versión estable. Nadie trabaja directamente aquí. | — |
| `feature/<tema>` | Nueva funcionalidad | `feature/reservar-tutoria` |
| `fix/<tema>` | Corrección de un error | `fix/validacion-cupos` |
| `docs/<tema>` | Documentación | `docs/srs` |
| `test/<tema>` | Pruebas | `test/cruces-horario` |

Pasos para cada tarea:

1. Tomar la tarea en el tablero y moverla a **En curso**.
2. Actualizar `main`: `git checkout main` y `git pull`.
3. Crear la rama: `git checkout -b feature/nombre-corto`.
4. Hacer commits pequeños y frecuentes.
5. Subir la rama: `git push -u origin feature/nombre-corto`.
6. Abrir un pull request hacia `main` usando la plantilla y pedir revisión.
7. Cuando otro integrante lo aprueba, se fusiona y se borra la rama.

## 2. Mensajes de commit

- En español, en presente y empezando con un verbo: `Agrega`, `Corrige`, `Actualiza`, `Elimina`, `Documenta`.
- Una idea por commit. Máximo unos 70 caracteres en la primera línea.
- Ejemplos:
  - `Agrega validación de cruce de horarios del docente`
  - `Corrige cálculo de cupos disponibles`
  - `Documenta requisitos funcionales del módulo de reservas`

Cada integrante hace sus propios commits con su propia cuenta de GitHub. El historial de commits se evalúa en la rúbrica (trabajo equitativo de los cuatro).

## 3. Pull requests

- Todo cambio a `main` entra por pull request.
- Al menos **un revisor** distinto del autor.
- El revisor comprueba que el código funciona, que se entiende y que cumple el requisito de la tarea.
- Si se usó IA como apoyo, se declara en la plantilla del pull request.
- Los documentos se actualizan en el mismo pull request que el código, si el cambio los afecta.

## 4. Tablero (GitHub Projects)

Columnas: **Pendiente → En curso → En revisión → Hecho**.

Cada tarjeta tiene responsable, semana y etiqueta.

Etiquetas sugeridas: `documentacion`, `backend`, `frontend`, `base-de-datos`, `pruebas`, `error`, `riesgo`.

## 5. Reunión semanal

Una reunión corta por semana. Se registra con la plantilla `docs/actas/plantilla-acta-seguimiento.md`, guardando el acta como `docs/actas/AAAA-MM-DD-semana-NN.md`. En ella se revisan el tablero, los commits de cada integrante y la matriz de riesgos.

## 6. Qué no se sube

- Contraseñas, claves o archivos `.env` (usar `.env.example` con valores ficticios).
- Carpetas generadas (`node_modules/`, `venv/`, `dist/`, etc.).
- Datos personales reales de docentes o estudiantes: los datos de prueba son ficticios.
