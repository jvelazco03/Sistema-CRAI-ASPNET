# Matriz de pruebas
F3: regresión verificada en 5d2646f4c4007a3549823f6d9ab82890a3c5e8eb. Resultado y alcance en EVIDENCIAS_FASE3.md. Los casos parciales no equivalen a una aprobación integral.
| ID | Escenario | Esperado | Estado |
|---|---|---|---|
| T01 | Restore y build Release | Compila | Aprobado F3 |
| T02 | Esquema SQL aislado | Inicializa correctamente | Aprobado esquema fresco; arnés upgrade legado implementado, no alcanzado |
| T03 | Login válido e inválido | Acceso o rechazo correcto | Aprobado F3: login válido/inválido, sin reflejar clave; reset aislado implementado/no alcanzado; tasa pendiente |
| T04 | Acceso anónimo | Política aplicada | Aprobado F3: ruta representativa |
| T05 | Roles por operación | Mínimo privilegio | Parcial F3: importación/exportación restringidas; matriz completa pendiente |
| T06 | Validación de solicitudes | Operaciones inválidas rechazadas | Parcial F3: carrito sin token rechazado; demás rutas/token inválido pendientes |
| T07 | Cierre de sesión | Sesión invalidada | Aprobado F3: POST y acceso posterior rechazado |
| T08 | Libros/editoriales | CRUD y búsqueda coherentes | Aprobado F3: CRUD libro y crear/editar/consultar editorial (sin endpoint eliminar) |
| T09 | Excel normal e inválido | Importación controlada | Aprobado F3: válido, inválido, extensión, tamaño, filas y expansión |
| T10 | Exportación | Datos correctos y acceso permitido | Parcial F3: respuesta/autorización aprobadas; contenido falló por código editorial, corregido y compilado, revalidación pendiente |
| T11 | Venta normal | Integridad de venta y stock | Aprobado F3: venta sintética y stock |
| T12 | Datos de venta inválidos | Rechazo sin efectos | Aprobado F3: 0/negativa/exceso y precio cliente ignorado |
| T13 | Concurrencia de ventas | Stock consistente | Aprobado F3 en DAO: dos transacciones, un stock; web concurrente pendiente |
| T14 | Fallo transaccional | Rollback | Aprobado F3: rollback de carrito de dos líneas |
| T15 | Error de BD | Mensaje controlado | Arnés de BD indisponible y recuperación implementado; no alcanzado |
| T16 | Dependencias y secretos | Revisión saneada | Revisión ejecutada: 30 NuGet, 34 consultas, un aviso; remediación pendiente. Historial heurístico 18 commits sin indicadores, no garantía |
| T17 | UI móvil/escritorio | Utilizable | Pendiente |

Ejecución complementaria: 51414561649 (parcial); reintentos 51415081513 y 51415701761 bloquearon LocalDB. Ver EVIDENCIAS_FASE3_COMPLEMENTARIAS.md.
