# Matriz de pruebas
F3: regresión verificada en 5d2646f4c4007a3549823f6d9ab82890a3c5e8eb. Resultado y alcance en EVIDENCIAS_FASE3.md. Los casos parciales no equivalen a una aprobación integral.
| ID | Escenario | Esperado | Estado |
|---|---|---|---|
| T01 | Restore y build Release | Compila | Aprobado F3 |
| T02 | Esquema SQL aislado | Inicializa correctamente | Aprobado F3: esquema fresco aislado; upgrade pendiente |
| T03 | Login válido e inválido | Acceso o rechazo correcto | Aprobado F3: login válido/inválido, sin reflejar clave; reset y tasa pendientes |
| T04 | Acceso anónimo | Política aplicada | Aprobado F3: ruta representativa |
| T05 | Roles por operación | Mínimo privilegio | Parcial F3: importación/exportación restringidas; matriz completa pendiente |
| T06 | Validación de solicitudes | Operaciones inválidas rechazadas | Parcial F3: carrito sin token rechazado; demás rutas/token inválido pendientes |
| T07 | Cierre de sesión | Sesión invalidada | Aprobado F3: POST y acceso posterior rechazado |
| T08 | Libros/editoriales | CRUD y búsqueda coherentes | Parcial F3: lectura aprobada; CRUD pendiente |
| T09 | Excel normal e inválido | Importación controlada | Implementado control; pruebas de archivo y límites pendientes |
| T10 | Exportación | Datos correctos y acceso permitido | Parcial F3: respuesta XLSX y autorización; contenido pendiente |
| T11 | Venta normal | Integridad de venta y stock | Aprobado F3: venta sintética y stock |
| T12 | Datos de venta inválidos | Rechazo sin efectos | Aprobado F3: 0/negativa/exceso y precio cliente ignorado |
| T13 | Concurrencia de ventas | Stock consistente | Aprobado F3 en DAO: dos transacciones, un stock; web concurrente pendiente |
| T14 | Fallo transaccional | Rollback | Aprobado F3: rollback de carrito de dos líneas |
| T15 | Error de BD | Mensaje controlado | Control genérico implementado; fallo BD controlado pendiente |
| T16 | Dependencias y secretos | Revisión saneada | Pendiente: dependencias e historial; no se distribuyen claves fijas nuevas |
| T17 | UI móvil/escritorio | Utilizable | Pendiente |
