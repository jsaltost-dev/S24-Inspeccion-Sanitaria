

\# Tarea 6 – Diseño de usuarios, roles y privilegios



\*\*Asignatura:\*\* Administración de Bases de Datos  

\*\*Proyecto:\*\* Inspección Sanitaria de Establecimientos  

\*\*Motor:\*\* PostgreSQL 16  

\*\*Base de datos:\*\* InspeccionSanitaria  



\## Objetivo



Implementar una administración de usuarios, roles y privilegios aplicando el principio de mínimo privilegio para proteger la información de la base de datos.



\## Estructura del repositorio



```text

Tarea6-ADBM/

├── README.md

├── sql/

│   └── 03\_roles\_privilegios.sql

└── docs/

&#x20;   ├── matriz\_acceso.md

&#x20;   └── bitacora\_IA.md

```



\## Roles implementados



\- `rol\_s24\_app`: operaciones autorizadas de la aplicación.

\- `rol\_s24\_consulta`: consulta de información.

\- `rol\_s24\_respaldo`: lectura de información para respaldo.



\## Documentación



\- `sql/03\_roles\_privilegios.sql`: sentencias SQL de configuración.

\- `docs/matriz\_acceso.md`: matriz de permisos y pruebas.

\- `docs/bitacora\_IA.md`: registro del uso de inteligencia artificial.



\## Evidencias pendientes



Completar los resultados reales de las pruebas positivas y negativas de cada cuenta y verificar los privilegios en PostgreSQL.



