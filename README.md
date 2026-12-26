# S24 – Inspección Sanitaria de Establecimientos

## 1. Descripción del proyecto

El proyecto S24 consiste en un sistema de información para la gestión y administración de establecimientos sujetos a inspección sanitaria. Su arquitectura utiliza el patrón Modelo-Vista-Controlador (MVC) y emplea dos motores de bases de datos independientes para organizar la información.

## 2. Arquitectura tecnológica

| Componente | Tecnología |
| --- | --- |
| Sistema operativo | CentOS Stream 9 |
| Base de datos relacional | PostgreSQL 16.15 |
| Base de datos documental | MongoDB 8.0.38 |
| Servidor PostgreSQL | 10.0.3.4 |
| Puerto PostgreSQL | 5432 |
| Servidor MongoDB | 10.0.3.3 |
| Puerto MongoDB | 27017 |
| Base de datos | InspeccionSanitaria |

PostgreSQL y MongoDB funcionan en máquinas virtuales independientes y administran sus propios datos.

## 3. Estructura del proyecto

```text
S24-Inspeccion-Sanitaria/
├── sql/
│   ├── 01_esquema.sql
│   └── 02_datos_sinteticos.sql
├── config/
│   └── pg_hba.fragmento.conf
├── docs/
│   ├── ficha.md
│   └── runbook.md
└── README.md
```

## 4. Requisitos

* CentOS Stream 9.
* PostgreSQL 16.15.
* Acceso administrativo para crear bases de datos.
* Cliente `psql`.
* Archivos SQL del proyecto.

## 5. Instalación y ejecución

Crear una base de datos independiente para las pruebas:

```bash
sudo -u postgres createdb InspeccionSanitaria_prueba
```

Ejecutar primero el esquema:

```bash
sudo -u postgres psql -v ON_ERROR_STOP=1 \
-d InspeccionSanitaria_prueba \
-f sql/01_esquema.sql
```

Cargar los datos sintéticos:

```bash
sudo -u postgres psql -v ON_ERROR_STOP=1 \
-d InspeccionSanitaria_prueba \
-f sql/02_datos_sinteticos.sql
```

## 6. Verificación

Comprobar los registros cargados:

```sql
SELECT COUNT(*) FROM propietario;
SELECT COUNT(*) FROM inspector;
SELECT COUNT(*) FROM establecimiento;
SELECT COUNT(*) FROM permiso;
SELECT COUNT(*) FROM sancion;
SELECT COUNT(*) FROM pago;
SELECT COUNT(*) FROM usuario;
```

La carga de prueba genera 25 registros distribuidos en las siete tablas principales.

## 7. Seguridad

* Se recomienda limitar las conexiones remotas mediante reglas específicas en `pg_hba.conf`.
* Utilizar autenticación segura y usuarios con privilegios mínimos.
* No almacenar contraseñas ni credenciales reales en el repositorio.
* El archivo `pg_hba.fragmento.conf` es una referencia de configuración y debe revisarse antes de aplicarse.

## 8. Reproducibilidad

La instalación se realiza mediante dos scripts SQL ejecutados en orden: primero `01_esquema.sql` y posteriormente `02_datos_sinteticos.sql`.

Las pruebas deben realizarse en una base de datos independiente, sin modificar la base original del proyecto.

## 9. Datos de prueba

Los registros incluidos en `02_datos_sinteticos.sql` son ficticios y están destinados exclusivamente a pruebas académicas y validación de la estructura de la base de datos.