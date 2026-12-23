# Matriz de pruebas
F2: resultados de smoke verificados en SHA 954e1b7f1e8daf28a714aa9962a82456d7c124ed. Detalle en EVIDENCIAS_FASE2.md. Las pruebas parciales no equivalen al caso integral.
| ID | Escenario | Esperado | Estado |
|---|---|---|---|
| T01 | Restore y build Release | Compila | Aprobado F2 |
| T02 | Esquema SQL aislado | Inicializa correctamente | Aprobado F2 (DDL aislado) |
| T03 | Login válido e inválido | Acceso o rechazo correcto | Aprobado smoke F2; seguridad detallada pendiente |
| T04 | Acceso anónimo | Política aplicada | Pendiente |
| T05 | Roles por operación | Mínimo privilegio | Pendiente |
| T06 | Validación de solicitudes | Operaciones inválidas rechazadas | Pendiente |
| T07 | Cierre de sesión | Sesión invalidada | Pendiente |
| T08 | Libros/editoriales | CRUD y búsqueda coherentes | Parcial F2: lectura catálogo aprobada; CRUD pendiente |
| T09 | Excel normal e inválido | Importación controlada | Pendiente |
| T10 | Exportación | Datos correctos y acceso permitido | Pendiente |
| T11 | Venta normal | Integridad de venta y stock | Aprobado F2 (venta interna sintética) |
| T12 | Datos de venta inválidos | Rechazo sin efectos | Pendiente |
| T13 | Concurrencia de ventas | Stock consistente | Pendiente |
| T14 | Fallo transaccional | Rollback | Pendiente |
| T15 | Error de BD | Mensaje controlado | Pendiente |
| T16 | Dependencias y secretos | Revisión saneada | Pendiente |
| T17 | UI móvil/escritorio | Utilizable | Pendiente |
