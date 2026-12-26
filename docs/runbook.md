# Runbook - Proyecto S24

## 1. Requisitos
- CentOS Stream 9.
- PostgreSQL 16.15.
- Base de datos de pruebas independiente.

## 2. Verificar PostgreSQL

    sudo systemctl status postgresql

## 3. Crear base de pruebas

    sudo -u postgres createdb InspeccionSanitaria_prueba

## 4. Restaurar esquema

    sudo cp sql/01_esquema.sql /tmp/01_esquema.sql

    sudo -u postgres psql -v ON_ERROR_STOP=1 \
    -d InspeccionSanitaria_prueba \
    -f /tmp/01_esquema.sql

## 5. Cargar datos sintéticos

    sudo cp sql/02_datos_sinteticos.sql /tmp/02_datos_sinteticos.sql

    sudo -u postgres psql -v ON_ERROR_STOP=1 \
    -d InspeccionSanitaria_prueba \
    -f /tmp/02_datos_sinteticos.sql

## 6. Verificar registros

    sudo -u postgres psql -P pager=off \
    -d InspeccionSanitaria_prueba -c "
    SELECT COUNT(*) FROM establecimiento;
    SELECT COUNT(*) FROM permiso;
    SELECT COUNT(*) FROM sancion;
    SELECT COUNT(*) FROM pago;"

## 7. Consideraciones
- No ejecutar las pruebas sobre la base original.
- Los datos utilizados son ficticios.
- Los scripts deben ejecutarse en orden.
- Ante un error, revisar el mensaje de PostgreSQL antes de continuar.
