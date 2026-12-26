# Ficha técnica del sistema S24

## Información general
- Proyecto: Inspección Sanitaria de Establecimientos.
- Asignatura: Administración de Bases de Datos.
- Arquitectura: MVC.
- Sistema operativo: CentOS Stream 9.

## Base de datos PostgreSQL
- Motor: PostgreSQL 16.15.
- Base de datos: InspeccionSanitaria.
- Servidor: 10.0.3.4.
- Puerto: 5432.
- Usuario administrador: postgres.

## Base de datos MongoDB
- Motor: MongoDB 8.0.38.
- Servidor: 10.0.3.3.
- Puerto: 27017.
- Base de datos: InspeccionSanitaria.
- Usuario de aplicación: app_s24.

## Arquitectura
El sistema utiliza dos máquinas virtuales independientes:
- Una para PostgreSQL.
- Otra para MongoDB.

Ambos motores administran sus propios datos.

## Seguridad
- Acceso remoto mediante autenticación.
- Restricción de conexiones por red.
- Uso de usuarios con privilegios limitados.
- Datos sintéticos para pruebas de reproducibilidad.
