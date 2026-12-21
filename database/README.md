# Base de datos

Scripts de PostgreSQL 16 del Sistema de Gestión de Tutorías Académicas Docentes. El diseño está explicado en `docs/04-diseno/base-de-datos.md`.

## Cómo crear la base de datos en local

1. Instalar PostgreSQL 16 (incluye `psql`).
2. Crear una base vacía:

   ```
   createdb -U postgres tutorias
   ```

3. Ejecutar los scripts en orden desde la raíz del repositorio:

   ```
   psql -U postgres -d tutorias -f database/01_esquema.sql
   psql -U postgres -d tutorias -f database/02_datos_prueba.sql
   psql -U postgres -d tutorias -f database/03_pruebas_validaciones.sql
   ```

El tercer script no cambia los datos: muestra una línea por prueba y todas deben empezar con `OK`.

## Usuarios de prueba

Todos usan la contraseña `Prueba2026*` (datos ficticios, solo para desarrollo).

| Correo | Rol |
|---|---|
| admin.tutorias@epn.edu.ec | Administrador |
| diego.docente@epn.edu.ec | Docente |
| daniela.docente@epn.edu.ec | Docente |
| esteban.est@epn.edu.ec | Estudiante |
| elena.est@epn.edu.ec | Estudiante |
| emilio.est@epn.edu.ec | Estudiante |
| eva.est@epn.edu.ec | Estudiante |

## Volver a empezar

```
dropdb -U postgres tutorias && createdb -U postgres tutorias
```
