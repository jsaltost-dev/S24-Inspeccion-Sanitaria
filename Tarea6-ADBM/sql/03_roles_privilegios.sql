
-- TAREA 6: Diseño de usuarios, roles y privilegios
-- Base de datos: InspeccionSanitaria
-- Motor: PostgreSQL 16

-- 1. Creación de roles funcionales
CREATE ROLE rol_s24_app NOLOGIN;
CREATE ROLE rol_s24_consulta NOLOGIN;
CREATE ROLE rol_s24_respaldo NOLOGIN;

-- 2. Creación de cuentas de usuario
CREATE USER s24_app LOGIN;
CREATE USER s24_consulta LOGIN;
CREATE USER s24_respaldo LOGIN;

-- 3. Asignación de roles
GRANT rol_s24_app TO s24_app;
GRANT rol_s24_consulta TO s24_consulta;
GRANT rol_s24_respaldo TO s24_respaldo;

-- 4. Privilegios mínimos para la aplicación
GRANT SELECT, INSERT, UPDATE
ON establecimiento, permiso, pago, solicitud_actualizacion_establecimiento
TO rol_s24_app;

GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA public
TO rol_s24_app;

-- 5. Privilegios de consulta
GRANT SELECT ON ALL TABLES IN SCHEMA public
TO rol_s24_consulta;

-- 6. Privilegios de respaldo/lectura
GRANT SELECT ON ALL TABLES IN SCHEMA public
TO rol_s24_respaldo;

GRANT SELECT ON ALL SEQUENCES IN SCHEMA public
TO rol_s24_respaldo;

-- 7. Privilegios por defecto para objetos futuros
ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO rol_s24_consulta;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO rol_s24_respaldo;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT, INSERT, UPDATE ON TABLES TO rol_s24_app;

-- 8. Tabla de prueba para comprobar privilegios
CREATE TABLE prueba_privilegios (
    id SERIAL PRIMARY KEY,
    descripcion VARCHAR(100)
);

GRANT SELECT, INSERT, UPDATE ON prueba_privilegios TO rol_s24_app;
GRANT SELECT ON prueba_privilegios TO rol_s24_consulta;
GRANT SELECT ON prueba_privilegios TO rol_s24_respaldo;
