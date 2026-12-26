
-- ============================================================
-- PROYECTO: S24 - INSPECCION SANITARIA DE ESTABLECIMIENTOS
-- ARCHIVO: 02_datos_sinteticos.sql
-- MOTOR: PostgreSQL 16.15
-- DESCRIPCION: Datos ficticios para pruebas reproducibles.
--
-- IMPORTANTE:
-- Ejecutar solamente despues de 01_esquema.sql,
-- en una base de datos de pruebas vacia.
-- No ejecutar sobre la base original.
-- ============================================================

BEGIN;

-- ------------------------------------------------------------
-- 1. CATALOGOS
-- ------------------------------------------------------------

INSERT INTO parroquia (
    id_parroquia,
    nombre_parroquia
) OVERRIDING SYSTEM VALUE VALUES
(1, 'PARROQUIA SINTETICA DE PRUEBA');

INSERT INTO tipo_establecimiento (
    id_tipo,
    nombre_tipo_establecimiento,
    descripcion_tipo_establecimiento
) OVERRIDING SYSTEM VALUE VALUES
(1, 'RESTAURANTE', 'Tipo de establecimiento para pruebas');

INSERT INTO tipo_permiso (
    id_tipo_permiso,
    nombre_tipo_permiso,
    descripcion_tipo_permiso
) OVERRIDING SYSTEM VALUE VALUES
(1, 'PERMISO DE FUNCIONAMIENTO', 'Permiso sintetico'),
(2, 'PERMISO SANITARIO', 'Permiso sintetico'),
(3, 'RENOVACION', 'Renovacion sintetica'),
(4, 'PERMISO TEMPORAL', 'Permiso sintetico'),
(5, 'PERMISO ESPECIAL', 'Permiso sintetico');

INSERT INTO tipo_sancion (
    id_tipo_sancion,
    nombre_tipo_sancion,
    descripcion_tipo_sancion
) OVERRIDING SYSTEM VALUE VALUES
(1, 'INCUMPLIMIENTO SANITARIO', 'Tipo de sancion sintetica');

INSERT INTO metodo_pago (
    id_metodo_pago,
    nombre_metodo_pago,
    descripcion_metodo_pago
) OVERRIDING SYSTEM VALUE VALUES
(1, 'TRANSFERENCIA', 'Metodo de pago para pruebas');

INSERT INTO rol (
    id_rol,
    nombre_rol,
    descripcion_rol
) OVERRIDING SYSTEM VALUE VALUES
(4, 'ADMINISTRADOR', 'Rol de prueba'),
(5, 'INSPECTOR', 'Rol de prueba'),
(6, 'SUPERVISOR', 'Rol de prueba');

-- ------------------------------------------------------------
-- 2. PROPIETARIOS FICTICIOS
-- ------------------------------------------------------------

INSERT INTO propietario (
    id_propietario,
    cedula_propietario,
    nombres_propietario,
    apellidos_propietario,
    telefono_propietario,
    correo_propietario,
    direccion_propietario
) OVERRIDING SYSTEM VALUE VALUES
(90001, '9000000001', 'ANA', 'PRUEBA UNO',
 '0990000001', 'ana.prueba@example.test', 'DIRECCION SINTETICA 1'),
(90002, '9000000002', 'LUIS', 'PRUEBA DOS',
 '0990000002', 'luis.prueba@example.test', 'DIRECCION SINTETICA 2'),
(90003, '9000000003', 'MARIA', 'PRUEBA TRES',
 '0990000003', 'maria.prueba@example.test', 'DIRECCION SINTETICA 3'),
(90004, '9000000004', 'CARLOS', 'PRUEBA CUATRO',
 '0990000004', 'carlos.prueba@example.test', 'DIRECCION SINTETICA 4'),
(90005, '9000000005', 'ELENA', 'PRUEBA CINCO',
 '0990000005', 'elena.prueba@example.test', 'DIRECCION SINTETICA 5');

-- ------------------------------------------------------------
-- 3. INSPECTORES FICTICIOS
-- ------------------------------------------------------------

INSERT INTO inspector (
    id_inspector,
    cedula_inspector,
    nombres_inspector,
    apellidos_inspector,
    telefono_inspector,
    correo_inspector,
    estado_inspector
) OVERRIDING SYSTEM VALUE VALUES
(91001, '8000000001', 'PEDRO', 'INSPECTOR UNO',
 '0980000001', 'inspector1@example.test', 'ACTIVO'),
(91002, '8000000002', 'SOFIA', 'INSPECTORA DOS',
 '0980000002', 'inspector2@example.test', 'ACTIVO');

-- ------------------------------------------------------------
-- 4. ESTABLECIMIENTOS FICTICIOS
-- ------------------------------------------------------------

INSERT INTO establecimiento (
    id_establecimiento,
    id_tipo,
    id_propietario,
    id_parroquia,
    ruc_establecimiento,
    razon_social_establecimiento,
    nombre_comercial_establecimiento,
    direccion_establecimiento,
    telefono_establecimiento,
    correo_establecimiento,
    estado_establecimiento
) OVERRIDING SYSTEM VALUE VALUES
(92001, 1, 90001, 1, 'TEST-RUC-001',
 'RESTAURANTE SINTETICO UNO', 'LOCAL DE PRUEBA 1',
 'CALLE SINTETICA 1', '0991000001',
 'local1@example.test', 'ACTIVO'),
(92002, 1, 90002, 1, 'TEST-RUC-002',
 'RESTAURANTE SINTETICO DOS', 'LOCAL DE PRUEBA 2',
 'CALLE SINTETICA 2', '0991000002',
 'local2@example.test', 'ACTIVO'),
(92003, 1, 90003, 1, 'TEST-RUC-003',
 'RESTAURANTE SINTETICO TRES', 'LOCAL DE PRUEBA 3',
 'CALLE SINTETICA 3', '0991000003',
 'local3@example.test', 'ACTIVO'),
(92004, 1, 90004, 1, 'TEST-RUC-004',
 'RESTAURANTE SINTETICO CUATRO', 'LOCAL DE PRUEBA 4',
 'CALLE SINTETICA 4', '0991000004',
 'local4@example.test', 'ACTIVO'),
(92005, 1, 90005, 1, 'TEST-RUC-005',
 'RESTAURANTE SINTETICO CINCO', 'LOCAL DE PRUEBA 5',
 'CALLE SINTETICA 5', '0991000005',
 'local5@example.test', 'ACTIVO');

-- ------------------------------------------------------------
-- 5. PERMISOS
-- ------------------------------------------------------------

INSERT INTO permiso (
    id_permiso,
    id_establecimiento,
    id_tipo_permiso,
    numero_permiso,
    fecha_emision_permiso,
    fecha_vencimiento_permiso,
    estado_permiso
) OVERRIDING SYSTEM VALUE VALUES
(93001, 92001, 1, 'TEST-PERM-001',
 DATE '2026-01-01', DATE '2027-01-01', 'VIGENTE'),
(93002, 92002, 2, 'TEST-PERM-002',
 DATE '2026-02-01', DATE '2027-02-01', 'VIGENTE'),
(93003, 92003, 3, 'TEST-PERM-003',
 DATE '2026-03-01', DATE '2027-03-01', 'VIGENTE'),
(93004, 92004, 4, 'TEST-PERM-004',
 DATE '2026-04-01', DATE '2027-04-01', 'VIGENTE'),
(93005, 92005, 5, 'TEST-PERM-005',
 DATE '2026-05-01', DATE '2027-05-01', 'VIGENTE');

-- ------------------------------------------------------------
-- 6. SANCIONES
-- ------------------------------------------------------------

INSERT INTO sancion (
    id_sancion,
    id_establecimiento,
    id_tipo_sancion,
    id_inspeccion,
    motivo_sancion,
    fecha_sancion,
    valor_sancion,
    estado_sancion
) OVERRIDING SYSTEM VALUE VALUES
(94001, 92001, 1, 'TEST-INS-001',
 'INCUMPLIMIENTO DE PRUEBA UNO',
 DATE '2026-06-01', 100.00, 'PENDIENTE'),
(94002, 92002, 1, 'TEST-INS-002',
 'INCUMPLIMIENTO DE PRUEBA DOS',
 DATE '2026-06-02', 50.00, 'PENDIENTE'),
(94003, 92003, 1, 'TEST-INS-003',
 'INCUMPLIMIENTO DE PRUEBA TRES',
 DATE '2026-06-03', 75.00, 'PENDIENTE');

-- ------------------------------------------------------------
-- 7. PAGOS
-- El trigger exige que valor_pagado sea mayor que cero.
-- ------------------------------------------------------------

INSERT INTO pago (
    id_pago,
    id_sancion,
    id_metodo_pago,
    fecha_pago,
    valor_pagado,
    referencia_pago,
    estado_pago
) OVERRIDING SYSTEM VALUE VALUES
(95001, 94001, 1, TIMESTAMP '2026-06-10 10:00:00',
 100.00, 'TEST-PAGO-001', 'PAGADO'),
(95002, 94002, 1, TIMESTAMP '2026-06-11 11:00:00',
 25.00, 'TEST-PAGO-002', 'PARCIAL'),
(95003, 94003, 1, TIMESTAMP '2026-06-12 12:00:00',
 75.00, 'TEST-PAGO-003', 'PAGADO');

-- ------------------------------------------------------------
-- 8. USUARIOS FICTICIOS
-- Las claves son marcadores, no hashes autenticos.
-- Estos usuarios no sirven para iniciar sesion.
-- ------------------------------------------------------------

INSERT INTO usuario (
    id_usuario,
    id_inspector,
    nombre_usuario,
    clave_hash_usuario,
    estado_usuario,
    fecha_creacion_usuario
) OVERRIDING SYSTEM VALUE VALUES
(96001, NULL, 'admin_prueba_s24',
 'HASH_DE_PRUEBA_NO_AUTENTICABLE',
 'ACTIVO', CURRENT_TIMESTAMP),
(96002, 91001, 'inspector_prueba_s24',
 'HASH_DE_PRUEBA_NO_AUTENTICABLE',
 'ACTIVO', CURRENT_TIMESTAMP);

-- ------------------------------------------------------------
-- 9. ASIGNACION DE ROLES
-- ------------------------------------------------------------

INSERT INTO usuario_rol (
    id_usuario,
    id_rol
) OVERRIDING SYSTEM VALUE VALUES
(96001, 4),
(96001, 6),
(96002, 5);

COMMIT;

-- ------------------------------------------------------------
-- 10. RESUMEN DE CARGA
-- ------------------------------------------------------------

SELECT 'propietario' AS tabla, COUNT(*) AS registros
FROM propietario WHERE id_propietario BETWEEN 90001 AND 90005
UNION ALL
SELECT 'inspector', COUNT(*)
FROM inspector WHERE id_inspector BETWEEN 91001 AND 91002
UNION ALL
SELECT 'establecimiento', COUNT(*)
FROM establecimiento WHERE id_establecimiento BETWEEN 92001 AND 92005
UNION ALL
SELECT 'permiso', COUNT(*)
FROM permiso WHERE id_permiso BETWEEN 93001 AND 93005
UNION ALL
SELECT 'sancion', COUNT(*)
FROM sancion WHERE id_sancion BETWEEN 94001 AND 94003
UNION ALL
SELECT 'pago', COUNT(*)
FROM pago WHERE id_pago BETWEEN 95001 AND 95003
UNION ALL
SELECT 'usuario', COUNT(*)
FROM usuario WHERE id_usuario BETWEEN 96001 AND 96002;
