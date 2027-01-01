

\# Matriz de acceso – Tarea 6 ADBM



Base de datos: InspeccionSanitaria  

Motor: PostgreSQL 16



\## 1. Roles y cuentas



| Cuenta | Rol asignado | Función |

|---|---|---|

| s24\_app | rol\_s24\_app | Operaciones de la aplicación |

| s24\_consulta | rol\_s24\_consulta | Consulta de información |

| s24\_respaldo | rol\_s24\_respaldo | Lectura de información para respaldo |



\## 2. Matriz de privilegios



| Operación | s24\_app | s24\_consulta | s24\_respaldo |

|---|---|---|---|

| SELECT | Permitido | Permitido | Permitido |

| INSERT | Permitido en tablas autorizadas | Denegado | Denegado |

| UPDATE | Permitido en tablas autorizadas | Denegado | Denegado |

| DELETE | Denegado | Denegado | Denegado |



\## 3. Pruebas de acceso



Completar con los resultados reales obtenidos al conectarse con cada cuenta.



| Cuenta | Prueba positiva | Resultado | Prueba negativa | Resultado |

|---|---|---|---|---|

| s24\_app | SELECT en establecimiento | \[Completar] | DELETE en establecimiento | \[Completar] |

| s24\_consulta | SELECT en establecimiento | \[Completar] | INSERT en establecimiento | \[Completar] |

| s24\_respaldo | SELECT en establecimiento | \[Completar] | INSERT en establecimiento | \[Completar] |



\## 4. Restricción por host



La configuración de PostgreSQL contempla una regla para la cuenta app\_s24 desde la dirección 10.0.3.3. Las cuentas de esta actividad requieren verificar su configuración de acceso remoto antes de afirmar que tienen restricciones por host.



\## 5. Observaciones



Los privilegios se asignan mediante roles funcionales para aplicar el principio de mínimo privilegio. Las cuentas de aplicación y consulta no deben utilizar permisos de superusuario.



