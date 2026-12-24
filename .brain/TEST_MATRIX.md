# Matriz de pruebas
F3: run final 51627526080, cf9729a19bb1483ce21a91334a59a212ab42a3bc, 4/4 jobs success. Ver EVIDENCIAS_FASE3_REVALIDACION.md para alcance y límites.
| ID | Escenario | Esperado | Estado |
|---|---|---|---|
| T01 | Restore y build Release | Compila | Aprobado F3 |
| T02 | Esquema SQL aislado | Inicializa correctamente | Aprobado: esquema fresco, migración legado y rechazo inválido en Windows/SQL Developer aislado |
| T03 | Login válido e inválido | Acceso o rechazo correcto | Aprobado F3: login válido/inválido, sin reflejar clave; reset aislado aprobado; control de tasa y recuperación formal pendientes |
| T04 | Acceso anónimo | Política aplicada | Aprobado F3: 12 GET de matriz |
| T05 | Roles por operación | Mínimo privilegio | Aprobado F3: matriz 7 GET admin, 5 GET lectura y 6 POST admin con rol Alumno |
| T06 | Validación de solicitudes | Operaciones inválidas rechazadas | Aprobado F3: 10 POST autenticados y login sin token/con token inválido |
| T07 | Cierre de sesión | Sesión invalidada | Aprobado F3: POST y acceso posterior rechazado |
| T08 | Libros/editoriales | CRUD y búsqueda coherentes | Aprobado F3: CRUD libro y crear/editar/consultar editorial (sin endpoint eliminar) |
| T09 | Excel normal e inválido | Importación controlada | Aprobado F3: válido, inválido, extensión, tamaño, filas y expansión |
| T10 | Exportación | Datos correctos y acceso permitido | Aprobado F3: respuesta, autorización, encabezados y fila XLSX con ID editorial |
| T11 | Venta normal | Integridad de venta y stock | Aprobado F3: venta sintética y stock |
| T12 | Datos de venta inválidos | Rechazo sin efectos | Aprobado F3: 0/negativa/exceso y precio cliente ignorado |
| T13 | Concurrencia de ventas | Stock consistente | Aprobado F3 DAO y dos sesiones web concurrentes: una venta, stock cero |
| T14 | Fallo transaccional | Rollback | Aprobado F3: rollback de carrito de dos líneas |
| T15 | Error de BD | Mensaje controlado | Aprobado F3: login con catálogo inexistente, error genérico, recuperación tras restaurar conexión |
| T16 | Dependencias y secretos | Revisión saneada | Aprobado en alcance: 30 NuGet, 34 consultas, cero coincidencias tras actualización. Historial heurístico 22 commits sin indicadores, no garantía |
| T17 | UI móvil/escritorio | Utilizable | Pendiente | 

Ejecución histórica complementaria: 51414561649 (parcial); reintentos 51415081513 y 51415701761 bloquearon LocalDB. Ver EVIDENCIAS_FASE3_COMPLEMENTARIAS.md.

Revalidación del 24/12: 51626731167, 51627089936, 51627526080. T17, controles de tasa y recuperación formal, restauración y endurecimiento adicional pendientes; F3 verificación técnica prioritaria aprobada, no certificación de producción.
