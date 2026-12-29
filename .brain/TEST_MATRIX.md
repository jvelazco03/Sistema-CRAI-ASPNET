# Matriz de pruebas
F3 cierre técnico: run 51643845198, bb906557894d036f73c51e435ebed931faa50525, 4/4 jobs success. Ver EVIDENCIAS_FASE3_CIERRE.md.
| ID | Escenario | Esperado | Estado |
|---|---|---|---|
| T01 | Restore y build Release | Compila | Aprobado F3 |
| T02 | Esquema SQL aislado | Inicializa correctamente | Aprobado: esquema fresco, migración legado y rechazo inválido en Windows/SQL Developer aislado |
| T03 | Login válido e inválido | Acceso o rechazo correcto | Aprobado F3: login válido/inválido, sin reflejar clave; reset legado y recuperación administrativa aprobados; 5 intentos, 429; origen/expiración no ensayados |
| T04 | Acceso anónimo | Política aplicada | Aprobado F3: 12 GET de matriz |
| T05 | Roles por operación | Mínimo privilegio | Aprobado F3: matriz 7 GET admin, 5 GET lectura y 6 POST admin con rol Alumno |
| T06 | Validación de solicitudes | Operaciones inválidas rechazadas | Aprobado F3: 10 POST autenticados y login sin token/con token inválido |
| T07 | Cierre de sesión | Sesión invalidada | Aprobado: logout, revocación tras reset y cambio de rol |
| T08 | Libros/editoriales | CRUD y búsqueda coherentes | Aprobado F3: CRUD libro y crear/editar/consultar editorial (sin endpoint eliminar) |
| T09 | Excel normal e inválido | Importación controlada | Aprobado: controles previos, atomicidad, encabezado, fórmula, fracciones, duplicado, entradas y relación externa |
| T10 | Exportación | Datos correctos y acceso permitido | Aprobado F3: respuesta, autorización, encabezados y fila XLSX con ID editorial |
| T11 | Venta normal | Integridad de venta y stock | Aprobado F3: venta sintética y stock |
| T12 | Datos de venta inválidos | Rechazo sin efectos | Aprobado F3: 0/negativa/exceso y precio cliente ignorado |
| T13 | Concurrencia de ventas | Stock consistente | Aprobado F3 DAO y dos sesiones web concurrentes: una venta, stock cero |
| T14 | Fallo transaccional | Rollback | Aprobado F3: rollback de carrito de dos líneas |
| T15 | Error de BD | Mensaje controlado | Aprobado F3: login con catálogo inexistente, error genérico, recuperación tras restaurar conexión |
| T16 | Dependencias y secretos | Revisión saneada | Aprobado en alcance: 30 NuGet, 34 consultas, cero coincidencias tras actualización. Historial heurístico 24 commits sin indicadores, no garantía |
| T17 | UI móvil/escritorio | Utilizable | Aprobado: Edge headless, 1280x800/390x844, validación JS/navegación, no inspección visual manual | 
| T18 | Respaldo/restauración | Copia verificable, sin alterar origen | Aprobado: backup checksum, verify, restore separado, DBCC e invariantes sintéticos |

Ejecución histórica complementaria: 51414561649 (parcial); reintentos 51415081513 y 51415701761 bloquearon LocalDB. Ver EVIDENCIAS_FASE3_COMPLEMENTARIAS.md.

Revalidación del 24/12: 51626731167, 51627089936, 51627526080. T17, controles de tasa y recuperación formal, restauración y endurecimiento adicional pendientes; F3 verificación técnica prioritaria aprobada, no certificación de producción.

Cierre 24/12: 51643845198; alcance de laboratorio aprobado. Las limitaciones anteriores relativas a T17, control de tasa, recuperación, restauración y Excel se actualizan en EVIDENCIAS_FASE3_CIERRE.md. Requisitos de producción no certificados.

## F4 — PASS en Windows 2022 y 2025 (run 51651973197)
- T18_DOMAIN_RULES: libro, cantidades, fusión de líneas, precio del catálogo, stock y límites; sin SQL.
- T18_THROTTLE_CLOCK_ORIGIN: cuenta normalizada, ventana, éxito, origen compartido y expiración simulada; no multiworker.
- T18_FLASH_DATA: mensaje tipado, contenido literal; T18_FLASH_RENDER: confirmación real HTTP, sin SweetAlert; catálogo con JS local en Edge.
- T18_RULES_HARNESS: ejecutable contra ensamblados compilados. Regresión F3 reejecutada en los cuatro jobs: 44 T PASS por Windows, 5 T PASS en SQL container, revisión OSV sin coincidencias en alcance. Ver EVIDENCIAS_FASE4.md.

## F5 — PASS en Windows 2022/2025, SQL y dependencias (run 51659010519, segundo intento)
T19_LOAD_HTTP: 120 GET autenticados, 6 sesiones independientes, 2000 libros sintéticos, p95 <=3000ms y máximo <=10000ms en CI, cero errores; T19_LOAD_INTEGRITY: inventario intacto. T19_PAGINATION: 400 páginas, 5 por página, máximo 9 enlaces activos, primera/última; T19_KEYBOARD_ACCESSIBILITY: foco y landmarks/etiquetas en Edge móvil; T19_CORRELATION: encabezado generado por servidor y referencia de error 400; T19_THROTTLE_CAPACITY_CONCURRENCY: 64 intentos simultáneos, máximo 5, 4094 claves, expiración; T19_DEPENDENCY_GATE: respuesta OSV completa y cero coincidencias, falla si bloqueada o hallazgos. Regresiones anteriores y backup/restore reejecutados. 50 marcadores T PASS distintos por Windows (51 líneas por duplicado T19_CATALOG_LOAD); p95 46/67 ms, máximo 55/77 ms, cero errores. T02_LOCALDB_READY aprobado al reintento; ver EVIDENCIAS_FASE5.md.

## F6 — Windows 2025 (run 51668293298)
T20_PORTFOLIO: captura real de acceso vacío, catálogo Admin, bandeja sintética y catálogo móvil; cuatro JPEG recuperados, hash y revisión visual PASS. T17_BROWSER agregado correcto. 52 marcadores T PASS distintos; 120 GET, seis clientes, 2.000 libros; p95 44 ms, máximo 48 ms. F5 conserva evidencia multientorno, backup y OSV; no se presupone reejecución de esos otros jobs.

## F7 — pruebas de material
F7_STATIC_PORTFOLIO: validación de estructura, enlaces locales, imágenes/alt y CSS adaptable. PDF 1 página renderizado e inspeccionado; presentación MP4 ~35 s en 1280×720, cinco cuadros revisados; ZIP válido. Navegador desktop/móvil: PENDIENTE (binario Chromium ausente). No nuevo CI de aplicación.

## Validación local — 2026-12-27
SHA 920ffe0264b09356d1c624e80e2681719a8bf34e: compilación correcta (0 errores/advertencias, 3.62 s); RESULT=REGRESSION_PASS visible, Excel atómico/estricto, navegador desktop/móvil, carga, seguridad de sesiones, fallo SQL y migración visibles PASS. Carga: 2.000 libros, 120 solicitudes, 6 clientes, p95 54 ms, máximo 82 ms, total 849 ms. Demo: arranque, 6 tablas/11 procedimientos y catálogo Admin visual PASS. Login/catalogo manual constatado; operaciones manuales de CRUD, Excel, circulación, inventario y salida pendientes; no se contabilizan casos no visibles. Jobs independientes de dependencias y backup/restore no reejecutados localmente; ver evidencia histórica F5. Fuente: capturas/salida del propietario, no run CI; ver EVIDENCIAS_VALIDACION_LOCAL.md.

## F8 — validación Windows 2025 (run 52179556351)
T21_CATALOG_DESKTOP/MOBILE PASS, rol Admin/Alumno, métricas y estado vacío, CSS local, Admin 320 px; T17 y T19 vigentes, total 2000/5 fichas, 120 GET/6 clientes, p95 51 ms, máximo 74 ms. 54 marcadores T PASS distintos y RESULT=REGRESSION_PASS; T20 captura real de cuatro pantallas PASS, hashes verificados. Prueba manual del propietario y jobs independientes de dependencias/backup no reejecutados. Ver EVIDENCIAS_FASE8.md.

## Revisión F8 — 2026-12-28
Run 52318148009 (Windows 2025), 6951097ab711fb72d0c61bcb1173623449e7ad99: RESULT=REGRESSION_PASS, 62 T PASS distintos. T22_ABUSE_PREFLIGHT, T22_CROSS_SESSION_CSRF, T22_ROLE_IDENTITY, T22_BASKET_ISOLATION, T22_RETRY_ADD_BOUNDS, T22_RETRY_CHECKOUT, T22_OWNER_BINDING, T22_RETRY_AFTER_FAILURE y T22_LOGIN_RETRY_SESSIONS PASS. 120 GET/2000 títulos/6 clientes, p95 42 ms, máximo 51 ms. No T20 nuevo ni jobs independientes OSV/backup. Ver EVIDENCIAS_REVISION_FASE8.md.

## T23 — Idempotencia operativa (F9A)
- T23_SCHEMA / T23_MIGRATION / T23_CONTAINER_OPERATIONAL: migración repetible y registros históricos preservados.
- T23_PROCESS_REPLAY / T23_PAYLOAD_CONFLICT / T23_OWNER_SCOPE / T23_STALE_REVISION: concurrencia entre procesos, persistencia, conflicto, propietario y bandeja posterior.
- T18_BACKUP_RESTORE: restauración de clave e índice. Estado de ejecución pendiente.

Run 52329693682: T23_CONTAINER_OPERATIONAL / T18_BACKUP_RESTORE / T19_DEPENDENCY_GATE = PASS. Regresión Windows pendiente de resultado.

Run 52329693682: T23_SCHEMA y T23_MIGRATION PASS; T23_PROCESS_REPLAY FAIL_OR_BLOCKED; 64 PASS previos. Run 52330401553: Windows pendiente; no marcar T23 restantes como aprobados.

F9A verificada: 69 T PASS run 52330401553. T24_AUTH_SCHEMA, T24_AUTH_CONTAINER, T24_ROTATION, T24_STATE_SERVICE, T24_CROSS_WORKER_SESSION, T24_CROSS_WORKER_THROTTLE, T24_CROSS_WORKER_LOGOUT: pendientes de CI.

Cierre F9 run 52349064104: T24_AUTH_SCHEMA / ROTATION / GRANT_REPLAY / STATE_SERVICE / CROSS_WORKER_SESSION / CROSS_WORKER_THROTTLE / CROSS_WORKER_LOGOUT = PASS. T24_AUTH_CONTAINER, T18_BACKUP_RESTORE, T19_DEPENDENCY_GATE = PASS. 76 T PASS Windows, RESULT=REGRESSION_PASS. Consultar evidencia para límites y ensayos no ejecutados.

## T25 — Preparación operativa F10A
T25_CONFIG_REJECT_DEV / CONFIG_STRUCTURAL; T25_LOGOUT_REPLAY; T25_SOAK_HTTP / SOAK_INTEGRITY; T25_WORKER_FAILOVER / WORKER_RESTART; T25_ORIGIN_LIMIT. Pendiente CI.

Run 52402958696: T25_CONFIG_REJECT_DEV / CONFIG_STRUCTURAL, T19_DEPENDENCY_GATE y T18_BACKUP_RESTORE PASS. Regresión Windows pendiente.

F10A: run 52402958696, T25_PREFLIGHT/LOGOUT_REPLAY/SOAK_HTTP/SOAK_INTEGRITY/WORKER_FAILOVER/WORKER_RESTART/ORIGIN_LIMIT PASS; 83 T PASS Windows más 2 controles de estructura separados. T26_HOST_INVENTORY_FORMAT pendiente de CI; entorno real pendiente.

T26_HOST_INVENTORY_FORMAT=PASS (52626289715), no demuestra disponibilidad de herramientas en PC del propietario.
