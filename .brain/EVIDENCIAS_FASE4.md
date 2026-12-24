# Evidencias de fase 4
Fecha: 2026-12-24 (Lima).
Base F3: c038f910f9704725dc1e0fa13742e29116c7c036.
SHA de código probado: 60c767f3ff13015db7a939ef27a8bf8421ed46d6.
Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51651973197 (completed/success; cuatro jobs verificados).
## Resultados
- Windows 2022, job 159659970224: 44 marcadores T PASS, RESULT=REGRESSION_PASS.
- Windows 2025, job 159659970219: 44 marcadores T PASS, RESULT=REGRESSION_PASS.
- SQL Server Developer en Ubuntu, job 159659970139: 5 marcadores T PASS (legacy, rechazo inválido, migración, exportación SQL, backup/restore), CONTAINER_RESULT=PASS.
- Dependencias, job 159659969764: 30 paquetes NuGet, 34 consultas OSV incluyendo equivalencias npm, 0 coincidencias; 26 commits inspeccionados por heurística, 0 con indicadores. Esto no es garantía de ausencia de vulnerabilidades/secretos.
## Marcadores Windows (ambos)
- T01_BUILD=PASS
- T01_RESTORE=PASS
- T02_LOCALDB_READY=PASS
- T02_MIGRATION_LEGACY=PASS
- T02_MIGRATION_REJECT_INVALID=PASS
- T02_SCHEMA=PASS
- T03_ACCOUNT_RECOVERY=PASS
- T03_INVALID_LOGIN=PASS
- T03_LOGIN_THROTTLE=PASS
- T03_MIGRATION_RESET=PASS
- T03_VALID_LOGIN=PASS
- T04_ANONYMOUS=PASS
- T04_ANONYMOUS_MATRIX=PASS
- T05_ROLE=PASS
- T05_ROLE_MATRIX=PASS
- T06_CSRF=PASS
- T06_CSRF_MATRIX=PASS
- T07_LOGOUT=PASS
- T07_RESET_REVOKES_SESSION=PASS
- T07_ROLE_CHANGE_REVOKES_SESSION=PASS
- T08_BOOK_CRUD=PASS
- T08_CATALOG_READ=PASS
- T08_EDITORIAL_CREATE_UPDATE_READ=PASS
- T09_EXCEL_ATOMIC=PASS
- T09_EXCEL_INVALID=PASS
- T09_EXCEL_LIMITS=PASS
- T09_EXCEL_STRICT=PASS
- T09_EXCEL_VALID=PASS
- T10_EXCEL_CONTENT=PASS
- T10_EXPORT=PASS
- T11_SYNTHETIC_SALE=PASS
- T12_VALIDATION=PASS
- T13_CONCURRENCY_DAO=PASS
- T13_CONCURRENCY_WEB=PASS
- T14_ROLLBACK=PASS
- T15_DB_FAILURE=PASS
- T17_BROWSER=PASS
- T17_BROWSER_DESKTOP=PASS
- T17_BROWSER_MOBILE=PASS
- T18_DOMAIN_RULES=PASS
- T18_FLASH_DATA=PASS
- T18_FLASH_RENDER=PASS
- T18_RULES_HARNESS=PASS
- T18_THROTTLE_CLOCK_ORIGIN=PASS
## Alcance
Prueba real en laboratorio sintético CI, no producción. El harness usa ensamblados compilados y reloj inyectado; no es prueba de distribución, carga ni dirección IP real detrás de proxy. La regresión HTTP valida la alerta de venta y scripts locales; no representa revisión manual completa de UX, accesibilidad ni inyección de entradas no autorizadas. El parser XLSX conserva límites y validaciones, y los DAO conservan transacciones y esquema. Otros CDN CSS/iconos/fuentes permanecen. Sin cambio de configuración, despliegue, pago ni uso de datos reales.
Cierre técnico incremental de F4 con pendientes trasladados formalmente a F5/adopción. No se afirma reescritura completa, rendimiento medido ni escalado horizontal implementado. La documentación posterior es un commit sin cambio de código.
